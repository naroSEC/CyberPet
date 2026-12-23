import Foundation
import CoreGraphics

@main
enum RenderTests {
    static func main() {
        let screen = CGRect(x: 0, y: 0, width: 1500, height: 900)
        var stills = Set<Data>()
        let key = KeyCap.all[30]
        var typing = PetPose(keyIndex: 30, tap: 1)
        typing.key = CGPoint(x: key.rect.midX, y: key.rect.midY)
        typing.facingKey = CGPoint(x: key.facingRect.midX, y: key.facingRect.midY)
        var rapid = typing
        rapid.effort = 1
        let strum = PetPose(roll: 1, scrollReaction: 1, scrollAge: 0.32)
        let later = PetPose(roll: 1, scrollReaction: 1, scrollAge: 0.65)
        for pet in PetCharacter.allCases {
            // At the smallest size even a single clipped pixel can flatten an ear.
            let small = SpriteCache(scale: 168 / pet.canvasSize.width, theme: .apricot, character: pet)
            for x: CGFloat in [-1, 1] {
                let time: CGFloat = (x > 0 ? 9 : 11) * .pi / 16
                for var pose in [PetPose(delight: 1), rapid] {
                    pose.time = time
                    pose.gaze = CGPoint(x: x, y: -1)
                    _ = pixels(small.render(pose), "small \(pet), tilt \(x)")
                }
            }
            for theme in DeskTheme.allCases {
                let cache = SpriteCache(scale: 264 / pet.canvasSize.width, theme: theme, character: pet)
                let label = "\(pet) / \(theme)"
                @discardableResult
                func render(_ pose: PetPose, _ detail: String = "") -> Data {
                    let frame = cache.render(pose)
                    let height = Int(ceil(264 * pet.canvasSize.height / 420))
                    precondition(frame.width == 264 && frame.height == height, label)
                    return pixels(frame, "\(label) \(detail)")
                }

                func region(_ pose: PetPose, x: Range<Int>, y: Range<Int>) -> Data {
                    let frame = cache.render(pose)
                    let bytes = pixels(frame, label)
                    func scaled(_ n: Int) -> Int { Int(CGFloat(n) * cache.scale) }
                    var result = Data()
                    for row in scaled(y.lowerBound)..<scaled(y.upperBound) {
                        let offset = row * frame.bytesPerRow
                        let start = offset + 4 * scaled(x.lowerBound)
                        let end = offset + 4 * scaled(x.upperBound)
                        result.append(bytes[start..<end])
                    }
                    return result
                }

                let idle = render(.init())
                precondition(stills.insert(idle).inserted, "Duplicate character or palette: \(label)")

                // Exercise each input separately, with breathing and time held fixed.
                let poses: [PetPose] = [
                    .init(gaze: CGPoint(x: -1, y: 1)),
                    .init(mouse: CGPoint(x: 1, y: -1)), typing,
                    .init(left: 1), .init(right: 1), .init(roll: 1),
                    .init(delight: 1), .init(sleep: 1), .init(blink: 1), .init(surprise: 1)
                ]
                for pose in poses {
                    precondition(render(pose) != idle, "No reaction: \(label), \(pose)")
                }

                if pet == .hachiware {
                    // Hold the mouse wheel still across comparisons to isolate the guitar reaction.
                    let rolling = PetPose(roll: 1)
                    func cheek(_ pose: PetPose) -> Data { region(pose, x: 115..<205, y: 144..<207) }
                    func notes(_ pose: PetPose) -> Data { region(pose, x: 315..<410, y: 15..<110) }
                    func guitar(_ pose: PetPose) -> Data { region(pose, x: 305..<396, y: 160..<219) }
                    precondition(Set([rolling, strum, later].map(cheek)).count == 1, "Tear on cheek: \(label)")
                    precondition(Set([rolling, strum, later].map(notes)).count == 3, "Missing moving notes: \(label)")
                    precondition(guitar(rolling) != guitar(strum), "Missing strum: \(label)")
                    var interrupted = typing
                    interrupted.scrollReaction = 1
                    interrupted.scrollAge = strum.scrollAge
                    func keyboard(_ pose: PetPose) -> Data { region(pose, x: 125..<375, y: 240..<314) }
                    precondition(keyboard(typing) == keyboard(interrupted), "Missed key during strum: \(label)")
                    func face(_ pose: PetPose) -> Data { region(pose, x: 135..<305, y: 94..<184) }
                    precondition(face(typing) != face(rapid), label)
                } else if pet == .usagi {
                    precondition(render(.init(shades: 1)) != idle)
                    // Compare just the lens area at two neutral breathing phases.
                    // The frames must stay still, but the eyelids must remain visible.
                    func lenses(_ pose: PetPose) -> Data {
                        region(pose, x: 96..<315, y: 135..<210)
                    }
                    let glasses = lenses(.init(scrollReaction: 1))
                    precondition(glasses != lenses(.init()))
                    precondition(glasses == lenses(.init(time: .pi / 2.45, scrollReaction: 1)))
                    precondition(glasses != lenses(.init(blink: 1, scrollReaction: 1)))
                    precondition(glasses != lenses(.init(eyes: CGPoint(x: 1, y: 0), scrollReaction: 1)))
                    for amount in stride(from: CGFloat(0.1), through: 1, by: 0.1) {
                        render(.init(sleep: amount), "drooping ears")
                    }
                }

                // Tilt the head in both directions at the top of a bounce.
                // Upright ears must stay clear of the transparent window edge.
                for x: CGFloat in [-1, 1] {
                    for y: CGFloat in [-1, 1] {
                        let corner = CGPoint(x: x, y: y)
                        let time: CGFloat = (x > 0 ? 9 : 11) * .pi / 16
                        render(.init(time: time, gaze: corner, eyes: corner, mouse: corner, delight: 1), "pat \(corner)")
                        render(.init(time: time, gaze: corner, eyes: corner, mouse: corner, surprise: 1), "wake \(corner)")
                        if pet == .hachiware {
                            for var pose in [strum, later] {
                                pose.time = time
                                pose.gaze = corner
                                pose.eyes = corner
                                pose.mouse = corner
                                render(pose, "strum \(corner)")
                                if theme == .apricot { _ = pixels(small.render(pose), "small strum \(corner)") }
                            }
                        }
                    }
                }

                // Hold a sustained 12 presses/second to reach the fastest expression.
                var burst = PetMotion()
                for i in 0..<90 {
                    let sample = InputSample(pointer: CGPoint(x: screen.maxX, y: screen.maxY),
                                             keyPresses: i % 5 == 0 ? 1 : 0)
                    burst.advance(dt: 1/60, input: sample, screen: screen)
                    if i % 5 == 4 { render(burst.pose, "fast typing \(i)") }
                }
                precondition(burst.pose.effort > 0.75 && burst.pose.tap > 0.95)

                var motion = PetMotion()
                var previewedScroll = false
                for i in 0..<360 {
                    PreviewSequence.gestures(frame: i, character: pet, motion: &motion)
                    let sample = PreviewSequence.input(frame: i, in: screen, character: pet)
                    motion.advance(dt: 1/60, input: sample, screen: screen)
                    if i % 8 == 0 {
                        render(motion.pose, "frame \(i)")
                        if motion.pose.scrollReaction > 0.5 { previewedScroll = true }
                    }
                }
                precondition(previewedScroll, "Missing scroll reaction in \(label) preview")
                if pet == .puppy { precondition(cache.images.count == 6) }
            }
        }
        print("Render tests passed")
    }

    static func pixels(_ frame: CGImage, _ label: String) -> Data {
        precondition(frame.bitsPerPixel == 32)
        let bytes = frame.dataProvider!.data! as Data
        bytes.withUnsafeBytes { (data: UnsafeRawBufferPointer) in
            func alpha(_ x: Int, _ y: Int) -> UInt8 { data[y * frame.bytesPerRow + 4 * x + 3] }
            precondition(alpha(frame.width / 2, frame.height / 2) == 255, "Empty center: \(label)")
            for x in 0..<frame.width {
                precondition(alpha(x, 0) < 8 && alpha(x, frame.height - 1) < 8, "Clipped vertically: \(label)")
            }
            for y in 0..<frame.height {
                precondition(alpha(0, y) < 8 && alpha(frame.width - 1, y) < 8, "Clipped horizontally: \(label)")
            }
        }
        return bytes
    }
}
