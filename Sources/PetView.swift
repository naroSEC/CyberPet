import AppKit

final class PetPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    init(size: CGSize) {
        super.init(contentRect: CGRect(origin: .zero, size: size),
                   styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        animationBehavior = .none
    }
}

final class PetView: NSView {
    var pose = PetPose()
    var character: PetCharacter = .chiikawa { didSet { needsDisplay = true } }
    var theme: DeskTheme = .apricot { didSet { needsDisplay = true } }
    var onMove: ((CGPoint, Bool) -> Void)?
    var onPat: ((Int) -> Void)?
    var onScroll: (() -> Void)?
    var onMenu: ((NSEvent) -> Void)?
    private var dragStart: CGPoint?
    private var initialOrigin = CGPoint.zero
    private(set) var dragging = false

    override var isFlipped: Bool { true }
    override var isOpaque: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    private var sprites: SpriteCache?
    override var wantsUpdateLayer: Bool { true }

    override func updateLayer() {
        guard let layer, bounds.width > 0 else { return }
        let scale = convertToBacking(bounds).width / character.canvasSize.width
        if sprites?.scale != scale || sprites?.theme != theme || sprites?.character != character {
            sprites = SpriteCache(scale: scale, theme: theme, character: character)
        }
        layer.contents = sprites?.render(pose)
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        needsDisplay = true
    }

    override func mouseDown(with event: NSEvent) {
        if event.modifierFlags.contains(.control) { rightMouseDown(with: event); return }
        dragStart = NSEvent.mouseLocation
        initialOrigin = window?.frame.origin ?? .zero
        dragging = false
    }
    override func mouseDragged(with event: NSEvent) {
        guard let dragStart else { return }
        let pointer = NSEvent.mouseLocation
        let dx = pointer.x - dragStart.x, dy = pointer.y - dragStart.y
        guard dragging || hypot(dx, dy) > 3 else { return }
        dragging = true
        onMove?(CGPoint(x: initialOrigin.x + dx, y: initialOrigin.y + dy), false)
    }
    override func mouseUp(with event: NSEvent) {
        guard dragStart != nil else { return }
        if dragging { onMove?(window?.frame.origin ?? initialOrigin, true) }
        else { onPat?(event.clickCount) }
        dragging = false
        dragStart = nil
    }
    override func scrollWheel(with event: NSEvent) {
        if event.scrollingDeltaY != 0 || event.scrollingDeltaX != 0 { onScroll?() }
    }
    override func rightMouseDown(with event: NSEvent) { onMenu?(event) }
    override func resetCursorRects() { addCursorRect(bounds, cursor: .openHand) }
}
