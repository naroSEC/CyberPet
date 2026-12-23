import Foundation

@main
enum MotionTests {
    static func main() {
        let screen = CGRect(x: -1400, y: -200, width: 1400, height: 950)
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
        precondition(motion.pose.spirals == 1 && motion.pose.roll == 0)
        tick(neutral, frames: 42)
        precondition(motion.pose.spirals == 0)
        motion.pat(sunglasses: true)
        tick(neutral, frames: 12)
        precondition(motion.pose.shades == 1 && motion.pose.delight == 0)
        tick(neutral, frames: 175)
        precondition(motion.pose.shades == 0)
        precondition(PetCharacter(rawValue: 0) == .chiikawa && PetCharacter(rawValue: 1) == .puppy)
        precondition(PetCharacter(rawValue: 2) == .usagi)
        precondition(PetCharacter.usagi.themeName(.apricot) == "오렌지 셔벗")

        var preview = PetMotion()
        var strokes = Set<Int>()
        var seenLeft = false, seenRight = false, seenWheel = false
        for i in 0..<360 {
            let input = PreviewSequence.input(frame: i, in: screen)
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
}
