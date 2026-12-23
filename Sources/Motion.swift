import Foundation

enum DeskTheme: Int, CaseIterable {
    case apricot, mint, lilac
    var name: String { ["살구 크림", "민트 소다", "라일락 우유"][rawValue] }
}

enum PetCharacter: Int, CaseIterable {
    // The saved IDs are independent of menu order.
    case chiikawa = 0, hachiware = 3, usagi = 2, puppy = 1

    var name: String {
        switch self {
        case .chiikawa: return "치이카와"
        case .hachiware: return "하치와레"
        case .usagi: return "우사기"
        case .puppy: return "귤멍이"
        }
    }

    // Leave the keyboard at the same height when switching characters.
    var headroom: CGFloat {
        switch self {
        case .chiikawa, .puppy: return 0
        case .hachiware: return 24
        case .usagi: return 57
        }
    }

    var canvasSize: CGSize { CGSize(width: 420, height: 345 + headroom) }

    // Neutral eye midpoint in the artwork, converted to AppKit screen coordinates.
    func eyePosition(in frame: CGRect) -> CGPoint {
        let eyes: CGPoint
        switch self {
        case .chiikawa: eyes = CGPoint(x: 219, y: 113)
        case .hachiware: eyes = CGPoint(x: 221, y: 107 + headroom)
        case .usagi: eyes = CGPoint(x: 204, y: 115 + headroom)
        case .puppy: eyes = CGPoint(x: 210, y: 144)
        }
        return CGPoint(x: frame.minX + eyes.x * frame.width / canvasSize.width,
                       y: frame.maxY - eyes.y * frame.height / canvasSize.height)
    }

    func themeName(_ theme: DeskTheme) -> String {
        guard theme == .apricot else { return theme.name }
        switch self {
        case .chiikawa: return "딸기 우유"
        case .hachiware: return "하늘 소다"
        case .usagi: return "오렌지 셔벗"
        case .puppy: return theme.name
        }
    }
}

struct KeyCap {
    let rect: CGRect
    let code: UInt16
    let row: Int
    let column: Int

    // For keyboards facing the character, reverse both axes and widen
    // the front edge in perspective, preserving each physical key.
    var facingRect: CGRect {
        let depth = CGFloat(4 - row)
        let scale = (188 + depth * 10.6) / (198 + CGFloat(row) * 4.5)
        let width = (rect.width + 2) * scale - 1
        let x = 244 - (rect.midX - 231) * scale
        return CGRect(x: x - width/2, y: 210 + depth * 13.8, width: width, height: 12.8)
    }

    static let all: [KeyCap] = {
        // Physical positions on a compact Mac keyboard. No text input is needed.
        let rows: [[UInt16]] = [
            [50,18,19,20,21,23,22,26,28,25,29,27,24,51],
            [48,12,13,14,15,17,16,32,34,31,35,33,30,42],
            [57,0,1,2,3,5,4,38,40,37,41,39,36],
            [56,6,7,8,9,11,45,46,43,47,44,60],
            [63,59,58,55,49,54,61,123,126,125,124]
        ]
        let widths: [[CGFloat]] = [
            [1] + Array(repeating: 1, count: 12) + [2],
            [1.5] + Array(repeating: 1, count: 12) + [1.5],
            [1.8] + Array(repeating: 1, count: 11) + [2.2],
            [2.3] + Array(repeating: 1, count: 10) + [2.7],
            [1,1,1,1.35,5.3,1.35,1,0.75,0.75,0.75,0.75]
        ]
        var caps: [KeyCap] = []
        for (row, codes) in rows.enumerated() {
            let unit = (198 + CGFloat(row) * 4.5) / 15
            var x = 231 - unit * 7.5
            for (i, code) in codes.enumerated() {
                let width = widths[row][i] * unit
                let rect = CGRect(x: x + 1, y: 241 + CGFloat(row) * 11.6, width: width - 2, height: 9.1)
                caps.append(KeyCap(rect: rect, code: code, row: row, column: i))
                x += width
            }
        }
        return caps
    }()
}

struct PetPose {
    var time: CGFloat = 0
    var gaze = CGPoint.zero
    var eyes = CGPoint.zero
    var mouse = CGPoint.zero
    var key = CGPoint(x: 290, y: 219)
    var facingKey = CGPoint(x: 301, y: 179)
    var keyIndex: Int?
    var tap: CGFloat = 0
    var left: CGFloat = 0
    var right: CGFloat = 0
    var roll: CGFloat = 0
    var energy: CGFloat = 0
    var effort: CGFloat = 0
    var blink: CGFloat = 0
    var delight: CGFloat = 0
    var sleep: CGFloat = 0
    var surprise: CGFloat = 0
    var shades: CGFloat = 0
    var scrollReaction: CGFloat = 0
    var scrollAge: CGFloat = 0
    static let strumDuration: CGFloat = 1.05
    var strumming: Bool { scrollReaction > 0 && scrollAge < Self.strumDuration }
    var click: CGFloat { max(left, right) }
    var breath: CGFloat { sin(time * 2.45) * (1.8 + 1.3 * sleep) }
}

func ease(_ value: CGFloat) -> CGFloat {
    let t = min(1, max(0, value))
    return t * t * (3 - 2 * t)
}

struct PetMotion {
    private(set) var pose = PetPose()
    private(set) var quietTime: CGFloat = 0
    private var previousPointer: CGPoint?
    private var typingAge: CGFloat = 2
    private var keyNumber = 0
    private var fromKey = CGPoint.zero
    private var targetKey = CGPoint.zero
    private var facingFrom = CGPoint.zero
    private var facingTarget = CGPoint.zero
    private var lastBlink: CGFloat = -1
    private var nextBlink: CGFloat = 2.8
    private var blinkIndex = 0
    private var leftTime: CGFloat = 0
    private var rightTime: CGFloat = 0
    private var rollTime: CGFloat = 0
    private var smileTime: CGFloat = 0
    private var surpriseTime: CGFloat = 0
    private var shadesTime: CGFloat = 0
    private var scrollTime: CGFloat = 0

    // Keep the expression visible after the much briefer movement of the paw.
    mutating func scroll() {
        // Trackpad events arrive in bursts. Finish a stroke before starting another.
        if scrollTime == 0 || pose.scrollAge >= PetPose.strumDuration { pose.scrollAge = 0 }
        scrollTime = 1.15
        rollTime = 0.25
        quietTime = 0
    }

    mutating func pat(sunglasses: Bool = false) {
        scrollTime = 0
        shadesTime = sunglasses ? 2.8 : 0
        smileTime = sunglasses ? 0 : 1.45
        quietTime = 0
    }

    // A pet parked near a corner has much farther to look in one direction.
    // Use that side's full travel, with a minimum span to avoid jitter at an edge.
    private static func direction(_ pointer: CGFloat, from eye: CGFloat,
                                  minEdge: CGFloat, maxEdge: CGFloat) -> CGFloat {
        let distance = pointer - eye
        let span = distance < 0 ? eye - minEdge : maxEdge - eye
        let u = max(-1, min(1, distance / max(1, span, (maxEdge - minEdge) * 0.1)))
        return u * (1.4 - 0.4 * abs(u))
    }

    mutating func advance(dt: CGFloat, input: InputSample, screen: CGRect,
                          face: CGPoint? = nil, faceScreen: CGRect? = nil, exactKey: Int? = nil) {
        let step = min(0.15, max(0, dt))
        pose.time += step
        let p = input.pointer
        let old = previousPointer ?? p
        previousPointer = p
        let moved = hypot(p.x - old.x, p.y - old.y)
        let down = input.leftDown || input.rightDown || input.otherDown
        let busy = input.keyPresses > 0 || input.leftClicks + input.rightClicks + input.otherClicks > 0 ||
                   input.scrollEvents > 0 || down || moved > 0.5
        if busy && quietTime > 28 { surpriseTime = 0.48 }
        quietTime = busy ? 0 : quietTime + step
        pose.sleep += (ease((quietTime - 26) / 2.5) - pose.sleep) * (1 - exp(-9 * step))

        let w = max(1, screen.width), h = max(1, screen.height)
        let mx = max(-1, min(1, (p.x - screen.midX) * 2 / w))
        let my = max(-1, min(1, (screen.midY - p.y) * 2 / h))
        let rest = 1 - pose.sleep
        // Crossing to another display must not reset the head's range mid-turn.
        let bounds = faceScreen ?? screen
        let gx = face.map { Self.direction(p.x, from: $0.x, minEdge: bounds.minX, maxEdge: bounds.maxX) } ?? mx
        let gy = face.map { -Self.direction(p.y, from: $0.y, minEdge: bounds.minY, maxEdge: bounds.maxY) } ?? my
        // Eyes land first. The heavier head catches up, even on quick reversals.
        let eyeSpeed = 1 - exp(-36 * step)
        let gazeSpeed = 1 - exp(-16 * step)
        let handSpeed = 1 - exp(-20 * step)
        pose.eyes.x += (gx * rest - pose.eyes.x) * eyeSpeed
        pose.eyes.y += (gy * rest - pose.eyes.y) * eyeSpeed
        pose.gaze.x += (gx * rest - pose.gaze.x) * gazeSpeed
        pose.gaze.y += (gy * rest - pose.gaze.y) * gazeSpeed
        pose.mouse.x += (mx * rest - pose.mouse.x) * handSpeed
        pose.mouse.y += (my * rest - pose.mouse.y) * handSpeed

        leftTime = input.leftClicks > 0 || input.leftDown ? 0.16 : max(0, leftTime - step)
        rightTime = input.rightClicks > 0 || input.rightDown ? 0.17 : max(0, rightTime - step)
        rollTime = input.otherClicks > 0 || input.otherDown ? 0.25 : max(0, rollTime - step)
        scrollTime = max(0, scrollTime - step)
        pose.scrollAge = scrollTime > 0 ? pose.scrollAge + step : 0
        if input.scrollEvents > 0 { scroll() }
        if input.keyPresses > 0 { scrollTime = min(scrollTime, 0.22) }
        pose.scrollReaction = ease(scrollTime / 0.26)
        pose.left = ease(leftTime / 0.11)
        pose.right = ease(rightTime / 0.11)
        pose.roll = ease(rollTime / 0.17)

        typingAge += step
        pose.energy *= exp(-2.6 * step)
        if input.keyPresses > 0 {
            // A rhythmic pattern unrelated to the user's text in default mode.
            let rhythm = [35, 19, 45, 38, 24, 32, 43, 21, 57, 30, 25, 47, 9, 37, 16, 42]
            let index = exactKey.flatMap { KeyCap.all.indices.contains($0) ? $0 : nil } ?? rhythm[keyNumber]
            keyNumber = (keyNumber + input.keyPresses) % rhythm.count
            pose.keyIndex = index
            let key = KeyCap.all[index].rect
            fromKey = pose.key
            targetKey = CGPoint(x: key.midX, y: key.midY)
            let facing = KeyCap.all[index].facingRect
            facingFrom = pose.facingKey
            facingTarget = CGPoint(x: facing.midX, y: facing.midY)
            typingAge = 0
            pose.energy = min(1, pose.energy + 0.24 * CGFloat(input.keyPresses))
        }
        pose.effort += (pose.energy - pose.effort) * (1 - exp(-4.2 * step))
        let restFacing = CGPoint(x: 301 + pose.gaze.x * 4, y: 179 + pose.breath + pose.sleep * 9)
        if typingAge < 0.26 {
            let travel = ease(typingAge / 0.057)
            let lift = ease((typingAge - 0.095) / 0.16)
            func tip(_ start: CGPoint, _ end: CGPoint, _ rest: CGPoint) -> CGPoint {
                let x = start.x + (end.x - start.x) * travel
                let y = start.y + (end.y - start.y) * travel
                return CGPoint(x: x + (rest.x - x) * lift, y: y + (rest.y - y) * lift)
            }
            pose.tap = travel * (1 - lift)
            pose.key = tip(fromKey, targetKey, CGPoint(x: 290, y: 219))
            pose.facingKey = tip(facingFrom, facingTarget, restFacing)
        } else {
            pose.facingKey = restFacing
            pose.keyIndex = nil
            pose.tap = 0
            pose.key = CGPoint(x: 290 + 3 * pose.gaze.x, y: 219 + pose.breath * 0.65 + 13 * pose.sleep)
        }

        if pose.time >= nextBlink {
            lastBlink = pose.time
            let cycle: [CGFloat] = [4.1, 2.75, 0.32, 4.65, 3.25, 3.85]
            nextBlink = pose.time + cycle[blinkIndex]
            blinkIndex = (blinkIndex + 1) % cycle.count
        }
        pose.blink = ease(1 - abs(pose.time - lastBlink - 0.092) / 0.092)
        smileTime = max(0, smileTime - step)
        surpriseTime = max(0, surpriseTime - step)
        pose.delight = ease(smileTime / 0.24)
        pose.surprise = ease(surpriseTime / 0.25)
        shadesTime = max(0, shadesTime - step)
        pose.shades = ease(min((2.8 - shadesTime) / 0.14, shadesTime / 0.18))
    }
}

/// Synthetic input only. Also used to exercise the real renderer in tests.
enum PreviewSequence {
    static func gestures(frame: Int, character: PetCharacter, motion: inout PetMotion) {
        if frame == 284 { motion.pat() }
        if frame == 317 && character == .usagi { motion.pat(sunglasses: true) }
    }

    static func input(frame: Int, in screen: CGRect, character: PetCharacter) -> InputSample {
        let t = CGFloat(frame) / 60
        let pointer = CGPoint(x: screen.midX + screen.width * 0.44 * sin(t * 2.35),
                              y: screen.midY + screen.height * 0.39 * cos(t * 3.1))
        // Let Hachiware finish the full strum before returning to the keyboard.
        let resume: CGFloat = character == .hachiware ? 3.25 + PetPose.strumDuration : 3.7
        let typing = (0.45...2.4).contains(t) || (resume...4.7).contains(t)
        return InputSample(pointer: pointer, keyPresses: typing && frame % 8 == 0 ? 1 : 0,
                           scrollEvents: (3.25...3.55).contains(t) ? 1 : 0,
                           leftDown: (2.65...2.86).contains(t), rightDown: (2.98...3.1).contains(t))
    }
}
