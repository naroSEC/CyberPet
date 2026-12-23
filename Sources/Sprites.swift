import CoreGraphics
import Foundation

/// Keep only one scale and palette resident. The moving joints, gaze, eyelids
/// and expressions are posed live. Large, unchanging fills are drawn once.
final class SpriteCache {
    enum Part { case desk, head, ear, fruit, eye, drink, accessories, pouch, star, camera, guitar }
    let scale: CGFloat
    let theme: DeskTheme
    let character: PetCharacter
    var images = [Part: CGImage]()

    init(scale: CGFloat, theme: DeskTheme, character: PetCharacter) {
        self.character = character
        self.scale = scale
        self.theme = theme
    }

    static func bitmap(size: CGSize, scale: CGFloat) -> CGContext {
        let w = Int(ceil(size.width * scale))
        let h = Int(ceil(size.height * scale))
        let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                                space: PetArt.rgb, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.translateBy(x: 0, y: CGFloat(h))
        context.scaleBy(x: CGFloat(w)/size.width, y: -CGFloat(h)/size.height)
        return context
    }

    func render(_ pose: PetPose) -> CGImage {
        let context = Self.bitmap(size: character.canvasSize, scale: scale)
        let art = PetArt(context, pose: pose, theme: theme, character: character)
        art.cache = self
        art.draw()
        return context.makeImage()!
    }
}

extension PetArt {
    func sprite(_ part: SpriteCache.Part, _ bounds: CGRect, draw: (PetArt) -> Void) {
        guard let cache else { draw(self); return }
        let image: CGImage
        if let cached = cache.images[part] {
            image = cached
        } else {
            let bitmap = SpriteCache.bitmap(size: bounds.size, scale: max(cache.scale, 1.5))
            bitmap.translateBy(x: -bounds.minX, y: -bounds.minY)
            draw(PetArt(bitmap, pose: PetPose(), theme: cache.theme, character: cache.character))
            image = bitmap.makeImage()!
            cache.images[part] = image
        }
        group {
            g.translateBy(x: bounds.minX, y: bounds.maxY)
            g.scaleBy(x: 1, y: -1)
            g.draw(image, in: CGRect(origin: .zero, size: bounds.size))
        }
    }
}
