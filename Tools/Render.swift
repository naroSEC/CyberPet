import AppKit
import ImageIO
import UniformTypeIdentifiers

private extension PetCharacter {
    var previewName: String {
        switch self {
        case .chiikawa: return "Chiikawa"
        case .hachiware: return "Hachiware"
        case .puppy: return "Gyulmeong"
        case .usagi: return "Usagi"
        }
    }
}

@main
enum Render {
    static func frame(width: Int, character: PetCharacter, pose: PetPose = .init(), icon: Bool = false) -> CGImage {
        let canvas = character.canvasSize
        let scale = CGFloat(width) / canvas.width
        let height = icon ? width : Int(ceil(canvas.height * scale))
        let c = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                          space: PetArt.rgb, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.translateBy(x: 0, y: CGFloat(height))
        c.scaleBy(x: scale, y: -scale)
        let art = PetArt(c, pose: pose, theme: .apricot, character: character)
        if icon { art.drawIcon() } else { art.draw() }
        return c.makeImage()!
    }

    static func write(_ image: CGImage, to file: URL) {
        let dest = CGImageDestinationCreateWithURL(file as CFURL, UTType.png.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(dest, image, nil)
        precondition(CGImageDestinationFinalize(dest))
    }

    static func main() throws {
        let args = CommandLine.arguments
        guard args.count == 3 else { fatalError("render [icon|preview|frames|puppy-frames|usagi-frames|hachiware-frames] directory") }
        let directory = URL(fileURLWithPath: args[2], isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        func save(_ image: CGImage, _ name: String) {
            write(image, to: directory.appendingPathComponent(name + ".png"))
        }
        switch args[1] {
        case "icon":
            for size in [16,32,128,256,512] {
                for multiple in 1...2 {
                    let suffix = multiple == 1 ? "" : "@2x"
                    save(frame(width: size * multiple, character: .chiikawa, icon: true),
                         "icon_\(size)x\(size)\(suffix)")
                }
            }
        case "preview":
            var typing = PetPose()
            typing.gaze = CGPoint(x: -0.65, y: -0.5)
            typing.eyes = typing.gaze
            typing.mouse = .init(x: -1, y: -1)
            typing.keyIndex = 30
            typing.key = KeyCap.all[30].rect.center
            typing.facingKey = KeyCap.all[30].facingRect.center
            typing.tap = 1; typing.energy = 0.85; typing.left = 1
            var fast = typing
            fast.left = 0; fast.energy = 1; fast.effort = 1
            for character in PetCharacter.allCases {
                let prefix = character == .puppy ? "" : character.previewName + "-"
                save(frame(width: 840, character: character), character.previewName)
                save(frame(width: 270, character: character), prefix + "small")
                save(frame(width: 512, character: character, icon: true), prefix + "icon")
                save(frame(width: 630, character: character, pose: typing), prefix + "typing")
                save(frame(width: 630, character: character, pose: fast), prefix + "fast")
                save(frame(width: 420, character: character, pose: .init(right: 1)), prefix + "wink")
                save(frame(width: 420, character: character, pose: .init(delight: 1)), prefix + "pat")
                save(frame(width: 420, character: character, pose: .init(sleep: 1)), prefix + "sleep")
                if character == .usagi {
                    save(frame(width: 420, character: character, pose: .init(shades: 1)), prefix + "shades")
                    save(frame(width: 420, character: character, pose: .init(sleep: 0.5)), prefix + "doze")
                }
                if character == .usagi || character == .hachiware {
                    save(frame(width: 420, character: character, pose: .init(roll: 1, scrollReaction: 1, scrollAge: 0.36)), prefix + "scroll")
                }
            }
        default:
            let frameModes: [String: PetCharacter] = [
                "frames": .chiikawa, "puppy-frames": .puppy, "usagi-frames": .usagi,
                "hachiware-frames": .hachiware
            ]
            guard let character = frameModes[args[1]] else { fatalError("Unknown rendering option") }
            var motion = PetMotion()
            let screen = CGRect(x: 0, y: 0, width: 1440, height: 900)
            for i in 0..<360 {
                PreviewSequence.gestures(frame: i, character: character, motion: &motion)
                let input = PreviewSequence.input(frame: i, in: screen, character: character)
                motion.advance(dt: 1/60, input: input, screen: screen)
                if i % 2 == 0 {
                    autoreleasepool {
                        save(frame(width: 504, character: character, pose: motion.pose), String(format:"%03d", i/2))
                    }
                }
            }
        }
    }
}

private extension CGRect {
    var center: CGPoint { CGPoint(x: midX, y: midY) }
}
