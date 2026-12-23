import AppKit

#if !RENDER_TOOL
@main
enum CyberPet {
    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let delegate = PetController()
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
}
#endif

private extension PetCharacter {
    var themePreference: String {
        switch self {
        case .chiikawa: return "theme.chiikawa"
        case .hachiware: return "theme.hachiware"
        case .usagi: return "theme.usagi"
        case .puppy: return "theme" // Preserve the original desk color from v1.0.
        }
    }
}

final class PetController: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let input = InputActivity()
    private let defaults = UserDefaults.standard
    private let view = PetView()
    private var panel: PetPanel!
    private var status: NSStatusItem!
    private var timer: Timer?
    private var lastTick: TimeInterval = 0
    private var lastDraw: TimeInterval = 0
    private var lastRate = 0
    private var motion = PetMotion()
    private var demoFrame: Int?
    private var previousTarget: CGPoint?
    private var targetScreen: CGRect?
    private var paused = false
    private var hidden = false
    private var suspended = false
    private var following = false
    private var passThrough = false
    private var showKeyPosition = false
    private var parked: CGPoint?
    private let widths: [CGFloat] = [168, 210, 264, 336, 420]
    private var sizeIndex = 2
    private var size: CGSize {
        let w = widths[sizeIndex]
        let canvas = view.character.canvasSize
        return CGSize(width: w, height: (w * canvas.height / canvas.width).rounded())
    }
    private var running: Bool { !paused && !hidden && !suspended }

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let id = Bundle.main.bundleIdentifier,
           let other = NSRunningApplication.runningApplications(withBundleIdentifier: id)
            .first(where: { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier && !$0.isTerminated }) {
            other.activate(options: [])
            NSApp.terminate(nil)
            return
        }
        defaults.register(defaults: ["size": 2, "character": PetCharacter.chiikawa.rawValue])
        let savedSize = defaults.integer(forKey: "size")
        sizeIndex = widths.indices.contains(savedSize) ? savedSize : 2
        passThrough = defaults.bool(forKey: "passThrough")
        following = defaults.bool(forKey: "following")
        showKeyPosition = defaults.bool(forKey: "keyPosition")
        if defaults.object(forKey: "parkX") != nil, defaults.object(forKey: "parkY") != nil {
            parked = CGPoint(x: defaults.double(forKey: "parkX"), y: defaults.double(forKey: "parkY"))
        }
        view.character = PetCharacter(rawValue: defaults.integer(forKey: "character")) ?? .chiikawa
        panel = PetPanel(size: size)
        view.frame = CGRect(origin: .zero, size: size)
        view.setAccessibilityHelp("클릭하면 쓰다듬고, 드래그하면 옮길 수 있어요. 우클릭하면 메뉴가 열려요.")
        view.wantsLayer = true
        view.layerContentsRedrawPolicy = .onSetNeedsDisplay
        panel.contentView = view
        view.onPat = { [weak self] count in
            guard let self else { return }
            self.motion.pat(sunglasses: count == 2 && self.view.character == .usagi)
        }
        view.onScroll = { [weak self] in
            guard let self, self.running, self.demoFrame == nil else { return }
            self.motion.scroll()
        }
        view.onMove = { [weak self] origin, final in self?.move(origin, final: final) }
        view.onMenu = { [weak self] event in
            guard let self else { return }
            let menu = NSMenu()
            self.fillMenu(menu)
            NSMenu.popUpContextMenu(menu, with: event, for: self.view)
        }

        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        applyCharacter(view.character)
        let menu = NSMenu()
        fillMenu(menu)
        menu.delegate = self
        status.menu = menu
        let workspace = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.screensDidSleepNotification, NSWorkspace.sessionDidResignActiveNotification] {
            workspace.addObserver(self, selector: #selector(sleep), name: name, object: nil)
        }
        for name in [NSWorkspace.screensDidWakeNotification, NSWorkspace.sessionDidBecomeActiveNotification] {
            workspace.addObserver(self, selector: #selector(wake), name: name, object: nil)
        }
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        restorePlacement()
        panel.orderFrontRegardless()
        motion.pat()
        updatePlayback()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if hidden { toggleHidden() }
        panel?.orderFrontRegardless()
        return true
    }

    private func applyCharacter(_ character: PetCharacter) {
        let theme = defaults.object(forKey: character.themePreference) as? Int
        view.character = character
        view.theme = theme.flatMap(DeskTheme.init(rawValue:)) ?? .apricot
        panel.title = character.name
        view.setAccessibilityLabel(character.name)
        status.button?.image = NSImage(systemSymbolName: "pawprint.fill", accessibilityDescription: "\(character.name) 메뉴")
        status.button?.toolTip = character.name
        status.button?.setAccessibilityLabel("\(character.name) 메뉴")
    }

    private func screen(at point: CGPoint) -> NSScreen? {
        NSScreen.screens.first { $0.frame.contains(point) } ?? NSScreen.main ?? NSScreen.screens.first
    }

    private func restorePlacement() {
        previousTarget = nil
        guard let main = screen(at: NSEvent.mouseLocation) else { return }
        let frame = main.visibleFrame
        var origin = Placement.home(size: size, in: frame)
        if let parked, let display = NSScreen.screens.first(where: { $0.frame.intersects(CGRect(origin: parked, size: size)) }) {
            origin = Placement.clamped(parked, size: size, in: display.visibleFrame)
        }
        if following {
            origin = Placement.follow(pointer: NSEvent.mouseLocation, size: size, in: frame, previous: nil)
            previousTarget = origin
        }
        panel.setFrame(CGRect(origin: origin, size: size), display: true)
        panel.ignoresMouseEvents = passThrough || following
    }

    private func move(_ origin: CGPoint, final: Bool) {
        guard !following, let screen = screen(at: NSEvent.mouseLocation) else { return }
        let next = final ? Placement.clamped(origin, size: size, in: screen.visibleFrame) : origin
        panel.setFrameOrigin(next)
        if final { saveParkingSpot(next) }
    }

    private func saveParkingSpot(_ point: CGPoint) {
        parked = point
        defaults.set(point.x, forKey: "parkX")
        defaults.set(point.y, forKey: "parkY")
    }

    private func follow(_ mouse: CGPoint, on display: NSScreen, dt: CGFloat) {
        let frame = display.visibleFrame
        let changed = targetScreen != frame
        let next = Placement.follow(pointer: mouse, size: size, in: frame, previous: changed ? nil : previousTarget)
        let origin = panel.frame.origin
        let speed = changed ? 1 : 1 - exp(-12 * dt)
        func tween(_ current: CGFloat, _ goal: CGFloat) -> CGFloat {
            abs(current - goal) < 3 ? goal : current + speed * (goal - current)
        }
        let pos = CGPoint(x: tween(origin.x,next.x).rounded(), y: tween(origin.y,next.y).rounded())
        if pos != origin { panel.setFrameOrigin(pos) }
        targetScreen = frame
        previousTarget = next
    }

    @objc private func screensChanged() { restorePlacement() }
    @objc private func sleep() { suspended = true; updatePlayback() }
    @objc private func wake() { suspended = false; restorePlacement(); updatePlayback() }

    private func updatePlayback() {
        timer?.invalidate()
        timer = nil
        lastRate = 0
        input.reset()
        if running {
            lastTick = ProcessInfo.processInfo.systemUptime
            setRate(60)
        }
    }

    private func setRate(_ rate: Int) {
        guard lastRate != rate else { return }
        timer?.invalidate()
        lastRate = rate
        let clock = Timer(timeInterval: 1 / Double(rate), repeats: true) { [weak self] _ in self?.tick() }
        clock.tolerance = 0.08 / Double(rate)
        RunLoop.main.add(clock, forMode: .common)
        timer = clock
    }

    private func tick() {
        guard running else { return }
        let now = ProcessInfo.processInfo.systemUptime
        let dt = min(0.1, now - lastTick)
        lastTick = now
        var sample = input.sample()
        guard let display = screen(at: sample.pointer) else { return }
        if following { follow(sample.pointer, on: display, dt: dt) }
        var exact: Int?
        var face: CGPoint? = view.character.eyePosition(in: panel.frame)
        if let i = demoFrame {
            sample = PreviewSequence.input(frame: i, in: display.frame, character: view.character)
            face = nil
            PreviewSequence.gestures(frame: i, character: view.character, motion: &motion)
            demoFrame = i < 359 ? i + 1 : nil
        } else if showKeyPosition && sample.keyPresses > 0 {
            exact = KeyPosition.currentIndex()
        }
        let lastBlink = motion.pose.blink
        motion.advance(dt: dt, input: sample, screen: display.frame, face: face,
                       faceScreen: panel.screen?.frame, exactKey: exact)
        let reacting = (view.character == .usagi && motion.pose.shades > 0) ||
            ((view.character == .usagi || view.character == .hachiware) && motion.pose.scrollReaction > 0)
        let active = motion.quietTime < 0.65 || demoFrame != nil || motion.pose.delight > 0 || reacting
        let strumming = view.character == .hachiware && motion.pose.strumming
        let fastMotion = demoFrame != nil || motion.pose.keyIndex != nil || motion.quietTime < 0.2 ||
            strumming || (following && active)
        setRate(fastMotion ? 60 : 30)
        // Stay responsive to very short taps, while idle breathing needs fewer redraws.
        if active || motion.pose.blink > 0 || lastBlink > 0 || now - lastDraw >= (motion.pose.sleep > 0.95 ? 0.18 : 0.11) {
            view.pose = motion.pose
            view.needsDisplay = true
            lastDraw = now
        }
    }
}

extension PetController {
    func menuNeedsUpdate(_ menu: NSMenu) { fillMenu(menu) }

    private func fillMenu(_ menu: NSMenu) {
        menu.removeAllItems()
        menu.autoenablesItems = false
        @discardableResult
        func add(_ title: String, _ action: Selector? = nil, symbol: String? = nil, checked: Bool = false,
                 in parent: NSMenu? = nil, tag: Int = 0) -> NSMenuItem {
            let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
            item.target = self
            item.tag = tag
            if checked { item.state = .on }
            if let symbol { item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil) }
            (parent ?? menu).addItem(item)
            return item
        }
        add(view.character.name, symbol: "pawprint.fill").isEnabled = false
        menu.addItem(.separator())
        let characters = NSMenu()
        add("캐릭터", symbol: "face.smiling").submenu = characters
        for character in PetCharacter.allCases {
            add(character.name, #selector(changeCharacter(_:)), checked: character == view.character,
                in: characters, tag: character.rawValue)
        }
        add(hidden ? "다시 보이기" : "숨기기", #selector(toggleHidden), symbol: hidden ? "eye" : "eye.slash")
        add(paused ? "다시 움직이기" : "잠시 멈추기", #selector(togglePause), symbol: paused ? "play" : "pause")
        add("동작 미리보기", #selector(preview), symbol: "sparkles")
        menu.addItem(.separator())
        add("커서 옆으로 따라가기", #selector(toggleFollow), checked: following)
        let pass = add("클릭 통과", #selector(togglePass), checked: passThrough || following)
        pass.isEnabled = !following
        pass.toolTip = "뒤에 있는 창을 바로 클릭할 수 있어요. 커서를 따라갈 때는 자동으로 켜집니다."
        add("오른쪽 아래로 옮기기", #selector(home), symbol: "arrow.down.right")
        menu.addItem(.separator())
        let sizes = NSMenu()
        add("크기", symbol: "arrow.up.left.and.arrow.down.right").submenu = sizes
        for (i, label) in ["아주 작게","작게","기본","크게","아주 크게"].enumerated() {
            add(label, #selector(changeSize(_:)), checked: i == sizeIndex, in: sizes, tag: i)
        }
        let colors = NSMenu()
        add("책상 색상", symbol: "paintpalette").submenu = colors
        for theme in DeskTheme.allCases {
            add(view.character.themeName(theme), #selector(changeTheme(_:)), checked: theme == view.theme,
                in: colors, tag: theme.rawValue)
        }
        let pending = showKeyPosition && !CGPreflightListenEventAccess()
        add(pending ? "실제 키 위치 표시 · 권한 필요" : "실제 키 위치 표시", #selector(toggleKeys),
            checked: showKeyPosition && !pending)
        menu.addItem(.separator())
        add("\(view.character.name) 사용법", #selector(help), symbol: "questionmark.circle")
        add("\(view.character.name) 종료", #selector(quit), symbol: "power").keyEquivalent = "q"
    }

    @objc private func toggleHidden() {
        hidden.toggle()
        if hidden { panel.orderOut(nil) }
        else { panel.orderFrontRegardless() }
        updatePlayback()
    }

    @objc private func togglePause() { paused.toggle(); updatePlayback() }

    @objc private func preview() {
        hidden = false
        paused = false
        motion = PetMotion()
        demoFrame = 0
        panel.orderFrontRegardless()
        updatePlayback()
    }

    @objc private func toggleFollow() {
        if !following { saveParkingSpot(panel.frame.origin) }
        following.toggle()
        defaults.set(following, forKey: "following")
        restorePlacement()
        if hidden { toggleHidden() }
        if paused { togglePause() }
    }

    @objc private func togglePass() {
        passThrough.toggle()
        defaults.set(passThrough, forKey: "passThrough")
        panel.ignoresMouseEvents = passThrough || following
    }

    @objc private func home() {
        following = false
        defaults.set(false, forKey: "following")
        parked = nil
        defaults.removeObject(forKey: "parkX")
        defaults.removeObject(forKey: "parkY")
        restorePlacement()
        if hidden { toggleHidden() }
    }

    @objc private func changeSize(_ item: NSMenuItem) {
        let old = panel.frame
        sizeIndex = item.tag
        defaults.set(sizeIndex, forKey: "size")
        if !following, let display = panel.screen {
            let point = CGPoint(x: old.midX - size.width/2, y: old.minY)
            saveParkingSpot(Placement.clamped(point, size: size, in: display.visibleFrame))
        }
        restorePlacement()
    }

    @objc private func changeCharacter(_ item: NSMenuItem) {
        guard let character = PetCharacter(rawValue: item.tag), character != view.character else { return }
        defaults.set(character.rawValue, forKey: "character")
        let oldSize = size
        applyCharacter(character)
        if oldSize != size {
            if following { restorePlacement() }
            else if let display = panel.screen ?? NSScreen.main {
                let origin = Placement.clamped(panel.frame.origin, size: size, in: display.visibleFrame)
                panel.setFrame(CGRect(origin: origin, size: size), display: true)
            }
        }
    }

    @objc private func changeTheme(_ item: NSMenuItem) {
        view.theme = DeskTheme(rawValue: item.tag) ?? .apricot
        defaults.set(view.theme.rawValue, forKey: view.character.themePreference)
    }

    @objc private func toggleKeys() {
        if showKeyPosition {
            showKeyPosition = false
        } else {
            let alert = NSAlert()
            alert.messageText = "누른 키의 위치를 표시할까요?"
            alert.informativeText = "기본 모드는 키 입력 횟수에 맞춰 움직여요. 이 옵션을 켜면 macOS의 입력 모니터링 권한을 이용해 미니 키보드에서 누른 위치를 표시해요. 글자와 입력 내역을 저장하거나 전송하지 않아요. 화면을 공유할 때는 꺼 두는 게 좋아요."
            alert.addButton(withTitle: "켜기")
            alert.addButton(withTitle: "취소")
            NSApp.activate(ignoringOtherApps: true)
            guard alert.runModal() == .alertFirstButtonReturn else { return }
            showKeyPosition = true
            if !CGPreflightListenEventAccess() { _ = CGRequestListenEventAccess() }
        }
        defaults.set(showKeyPosition, forKey: "keyPosition")
    }

    @objc private func help() {
        let alert = NSAlert()
        alert.messageText = "\(view.character.name)와 함께하기"
        alert.informativeText = """
        마우스를 움직이면 커서 쪽으로 눈을 옮긴 뒤 고개를 돌려요. 다른 앱에서 타이핑하면 그 속도에 맞춰 앞발로 키보드를 두드려요.

        한 번 클릭하면 쓰다듬고, 드래그하면 자리를 옮겨요. 우클릭하거나 메뉴 막대의 발바닥을 누르면 설정이 열려요. 클릭 통과나 커서 따라가기를 켠 동안에는 메뉴 막대를 이용해 주세요.

        ‘캐릭터’에서 함께할 친구를 고르세요. 스크롤하면 하치와레는 기타 줄을 튕기고 음표가 떠올라요. 우사기는 스크롤하면 분홍 안경을 쓰고 더블 클릭하면 선글라스를 써요. ‘책상 색상’은 캐릭터마다 따로 기억해요.

        기본 모드에서는 키 입력 횟수만 확인해요. 누른 키 위치까지 보려면 ‘실제 키 위치 표시’를 켜고 시스템 설정의 개인정보 보호 및 보안 → 입력 모니터링에서 허용해 주세요.
        """
        alert.addButton(withTitle: "확인")
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
