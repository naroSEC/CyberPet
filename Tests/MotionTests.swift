import Foundation

@main
enum MotionTests {
    static func main() {
        let screen = CGRect(x: -1400, y: -200, width: 1400, height: 950)
        checkParkedGaze(in: screen)
        let center = CGPoint(x: screen.midX, y: screen.midY)
        let neutral = InputSample(pointer: center)
        var motion = PetMotion()
        func tick(_ sample: InputSample, frames: Int = 1, key: Int? = nil) {
            for _ in 0..<frames {
                motion.advance(dt: 1/60, input: sample, screen: screen, exactKey: key)
            }
        }

        tick(neutral, frames: 10)
        precondition(motion.pose.keyIndex == nil && motion.pose.click == 0)
        tick(.init(pointer: CGPoint(x: screen.maxX, y: screen.maxY)), frames: 40)
        precondition(motion.pose.gaze.x > 0.95 && motion.pose.gaze.y < -0.95)
        precondition(motion.pose.mouse.x > 0.95 && motion.pose.mouse.y < -0.95)
        tick(.init(pointer: CGPoint(x: screen.minX, y: screen.minY)), frames: 40)
        precondition(motion.pose.gaze.x < -0.95 && motion.pose.gaze.y > 0.95)
        tick(.init(pointer: center, leftClicks: 1, rightClicks: 1, scrollEvents: 1))
        precondition(motion.pose.left == 1 && motion.pose.right == 1 && motion.pose.roll == 1)
        tick(.init(pointer: center, rightDown: true), frames: 20)
        precondition(motion.pose.right == 1 && motion.pose.left == 0 && motion.pose.roll == 0)
        tick(neutral, frames: 15)
        precondition(motion.pose.click == 0)

        let caps = KeyCap.all
        precondition(caps.count == 64 && Set(caps.map(\.code)).count == caps.count)
        for (index, cap) in caps.enumerated() {
            tick(.init(pointer: center, keyPresses: 1), key: index)
            tick(neutral, frames: 4)
            precondition(motion.pose.keyIndex == index)
            precondition(motion.pose.tap > 0.96 && cap.rect.contains(motion.pose.key))
            precondition(cap.facingRect.contains(motion.pose.facingKey))
            precondition(CGRect(x:120, y:206, width:248, height:80).contains(cap.facingRect))
        }
        precondition(motion.pose.energy > 0.7 && motion.pose.effort > 0.55)
        precondition(caps[0].facingRect.midX > caps[13].facingRect.midX)
        precondition(caps[0].facingRect.midY > caps.last!.facingRect.midY)
        tick(neutral, frames: 30)
        precondition(motion.pose.keyIndex == nil && motion.pose.tap == 0)
        tick(.init(pointer: center, keyPresses: 2), key: -1)
        precondition(motion.pose.keyIndex != nil)
        tick(neutral, frames: 31*60)
        precondition(motion.pose.sleep > 0.99 && motion.pose.energy < 0.01)
        tick(.init(pointer: center, keyPresses: 1))
        precondition(motion.pose.surprise > 0.9)
        tick(neutral, frames: 35)
        precondition(motion.pose.sleep < 0.01)
        motion.pat()
        tick(neutral)
        precondition(motion.pose.delight > 0.99)
        tick(neutral, frames: 100)
        precondition(motion.pose.delight == 0)

        tick(.init(pointer: center, scrollEvents: 1))
        tick(neutral, frames: 35)
        precondition(motion.pose.scrollReaction == 1 && motion.pose.roll == 0)
        tick(neutral, frames: 42)
        precondition(motion.pose.scrollReaction == 0 && motion.pose.scrollAge == 0)

        // Repeated trackpad samples must not keep the strum stuck on frame zero.
        let scrolling = InputSample(pointer: center, scrollEvents: 1)
        tick(scrolling, frames: 21)
        precondition(motion.pose.strumming && motion.pose.scrollAge > 0.3)
        tick(scrolling, frames: 48)
        precondition(motion.pose.strumming && motion.pose.scrollAge < 0.15)
        tick(neutral, frames: 75)
        precondition(!motion.pose.strumming)
        motion.scroll()
        tick(neutral, frames: 18)
        precondition(motion.pose.strumming && abs(motion.pose.scrollAge - 0.3) < 0.01)
        motion.pat(sunglasses: true)
        tick(neutral, frames: 12)
        precondition(motion.pose.shades == 1 && motion.pose.delight == 0 && !motion.pose.strumming)
        tick(neutral, frames: 175)
        precondition(motion.pose.shades == 0)
        precondition(PetCharacter(rawValue: 0) == .chiikawa && PetCharacter(rawValue: 1) == .puppy)
        precondition(PetCharacter(rawValue: 2) == .usagi && PetCharacter(rawValue: 3) == .hachiware)
        precondition(PetCharacter.usagi.themeName(.apricot) == "오렌지 셔벗")
        let hachiware = PetCharacter.hachiware
        precondition(hachiware.name == "하치와레" && hachiware.themeName(.apricot) == "하늘 소다")
        precondition(hachiware.canvasSize == CGSize(width: 420, height: 369))
        let eyes = hachiware.eyePosition(in: CGRect(origin: .zero, size: hachiware.canvasSize))
        precondition(abs(eyes.x - 221) < 0.001 && abs(eyes.y - 238) < 0.001)

        var preview = PetMotion()
        var strokes = Set<Int>()
        var seenLeft = false, seenRight = false, seenWheel = false
        for i in 0..<360 {
            let input = PreviewSequence.input(frame: i, in: screen, character: .hachiware)
            preview.advance(dt: 1/60, input: input, screen: screen)
            let pose = preview.pose
            if let key = pose.keyIndex { strokes.insert(key) }
            seenLeft = seenLeft || pose.left > 0.5
            seenRight = seenRight || pose.right > 0.5
            seenWheel = seenWheel || pose.roll > 0.5
            precondition(pose.key.x.isFinite && pose.key.y.isFinite && pose.gaze.x.isFinite)
        }
        precondition(strokes.count > 10 && seenLeft && seenRight && seenWheel)
        print("Motion tests passed")
    }

    private static func checkParkedGaze(in screen: CGRect) {
        let face = CGPoint(x: screen.maxX - 0.12 * screen.width, y: screen.minY + 0.17 * screen.height)
        func gaze(_ pointer: CGPoint, fps: Int = 60, frames: Int = 30) -> CGPoint {
            var motion = PetMotion()
            for _ in 0..<frames {
                motion.advance(dt: 1 / CGFloat(fps), input: .init(pointer: pointer), screen: screen, face: face)
            }
            return motion.pose.gaze
        }

        // Keep room to look farther left and up after the pointer reaches mid-screen.
        let center = gaze(CGPoint(x: screen.midX, y: screen.midY))
        let farCorner = CGPoint(x: screen.minX, y: screen.maxY)
        let far = gaze(farCorner)
        let near = gaze(CGPoint(x: screen.maxX, y: screen.minY))
        precondition(gaze(face) == .zero)
        precondition(center.x < -0.2 && center.y < -0.2)
        precondition(far.x < center.x - 0.2 && far.y < center.y - 0.2)
        precondition(far.x < -0.95 && far.y < -0.95 && near.x > 0.95 && near.y > 0.95)

        // Compare the same 100 ms of motion before the eyes have fully settled.
        let slow = gaze(farCorner, fps: 30, frames: 3)
        let fast = gaze(farCorner, fps: 60, frames: 6)
        precondition(abs(slow.x - fast.x) < 0.02 && abs(slow.y - fast.y) < 0.02)

        var turn = PetMotion()
        turn.advance(dt: 1/30, input: .init(pointer: farCorner), screen: screen, face: face)
        precondition(turn.pose.eyes.x < turn.pose.gaze.x && turn.pose.gaze.x < 0)
        precondition(turn.pose.eyes.y < turn.pose.gaze.y && turn.pose.gaze.y < 0)

        // The hand crosses to the new screen while the head keeps looking right.
        let adjacent = screen.offsetBy(dx: screen.width, dy: 0)
        let pointer = CGPoint(x: adjacent.minX + 2, y: face.y)
        for _ in 0..<30 {
            turn.advance(dt: 1/60, input: .init(pointer: pointer), screen: adjacent,
                         face: face, faceScreen: screen)
        }
        precondition(turn.pose.gaze.x > 0.99 && turn.pose.mouse.x < -0.99)
        precondition(abs(turn.pose.gaze.y) < 0.01)
    }
}
