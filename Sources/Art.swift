import CoreGraphics
import Foundation

// A small drawing vocabulary in a 420 × 345, top-left-origin design space.
final class Line {
    let path = CGMutablePath()
    init(_ x: CGFloat, _ y: CGFloat) { path.move(to: CGPoint(x: x, y: y)) }
    @discardableResult func l(_ x: CGFloat, _ y: CGFloat) -> Self {
        path.addLine(to: CGPoint(x: x, y: y)); return self
    }
    @discardableResult func c(_ ax: CGFloat, _ ay: CGFloat, _ bx: CGFloat, _ by: CGFloat,
                              _ x: CGFloat, _ y: CGFloat) -> Self {
        path.addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: ax, y: ay), control2: CGPoint(x: bx, y: by))
        return self
    }
    @discardableResult func q(_ ax: CGFloat, _ ay: CGFloat, _ x: CGFloat, _ y: CGFloat) -> Self {
        path.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: ax, y: ay)); return self
    }
    @discardableResult func z() -> Self { path.closeSubpath(); return self }
}

struct Palette {
    let top, edge, base, accent, light, dark: Int
    init(_ theme: DeskTheme, _ character: PetCharacter) {
        if character == .hachiware && theme == .apricot {
            (top, edge, base, accent, light, dark) = (0xE1D4C2,0x709EBE,0x978975,0x4BA5E9,0xA3C8E6,0x23689E)
            return
        }
        if character == .usagi && theme == .apricot {
            (top, edge, base, accent, light, dark) = (0xFFCB94,0xC47A39,0xBE7758,0xFFAA47,0xFFDBAE,0xCF6717)
            return
        }
        if character != .puppy {
            switch theme {
            case .apricot:
                (top, edge, base, accent, light, dark) = (0xFACDDD,0xCA7C9D,0xAE6F87,0xEE849E,0xF8B8CF,0xBF4769)
            case .mint:
                (top, edge, base, accent, light, dark) = (0xCCF5E9,0x7DBDAF,0x5DA798,0x68BFB8,0xAAE6D9,0x327E7D)
            case .lilac:
                (top, edge, base, accent, light, dark) = (0xECE0FF,0xAE94DD,0x9076BC,0xBC97E8,0xDCC6F8,0x8452AD)
            }
            return
        }
        switch theme {
        case .apricot:
            (top, edge, base, accent, light, dark) = (0xFFE3B6,0xFFB787,0xE48B67,0x82D5C1,0xC5F1E2,0x398E83)
        case .mint:
            (top, edge, base, accent, light, dark) = (0xD0F5E6,0x8EDBC5,0x60B3A9,0xFFAA93,0xFFD9B8,0xCB6959)
        case .lilac:
            (top, edge, base, accent, light, dark) = (0xEDE3FF,0xC7B1F7,0xA18AD1,0xF599BD,0xFFDFE9,0xBF618B)
        }
    }
}

final class PetArt {
    var cache: SpriteCache?
    let g: CGContext
    let p: PetPose
    let palette: Palette
    let character: PetCharacter
    let ink: Int
    let fur = 0xFFFCF1
    let shadow = 0xF5D7B7
    static let rgb = CGColorSpace(name: CGColorSpace.sRGB)!
    private static var pigments: [Int: CGColor] = [:]
    init(_ context: CGContext, pose: PetPose, theme: DeskTheme, character: PetCharacter) {
        self.character = character
        ink = character == .puppy ? 0x513532 : 0x392127
        g = context
        p = pose
        palette = Palette(theme, character)
        g.setLineJoin(.round)
        g.setLineCap(.round)
    }
    func color(_ value: Int) -> CGColor {
        if let c = Self.pigments[value] { return c }
        let parts: [CGFloat] = [CGFloat(value >> 16 & 255)/255, CGFloat(value >> 8 & 255)/255, CGFloat(value & 255)/255, 1]
        let c = CGColor(colorSpace: Self.rgb, components: parts)!
        Self.pigments[value] = c
        return c
    }
    func group(_ draw: () -> Void) {
        g.saveGState(); draw(); g.restoreGState()
    }

    // Pivot at the neck, keeping the shoulders planted behind the desk.
    func turnHead(around neck: CGPoint, bounce: CGFloat) {
        let tilt = 0.15 * p.gaze.x + 0.064 * p.sleep + 0.04 * p.delight * sin(p.time * 8)
        // Chiikawa's wide-set ears rise farther on the outside of the tilt.
        let topLimit: CGFloat = character == .chiikawa ? -7 + 36 * abs(tilt) : -6
        let lift = max(topLimit, bounce + 5 * p.gaze.y)
        g.translateBy(x: neck.x + 8 * p.gaze.x, y: neck.y + lift)
        g.rotate(by: tilt)
        g.translateBy(x: -neck.x, y: -neck.y)
    }

    // Slide the features across the rounded head, narrowing their spacing
    // in profile. Keep glasses, cheeks and mouth on the same surface.
    func turnFace(around center: CGPoint) {
        let x = p.gaze.x, y = p.gaze.y
        g.translateBy(x: center.x + 19 * x, y: center.y + 13 * y + 2 * p.sleep)
        g.scaleBy(x: 1 - 0.10 * x * x, y: 1 - 0.045 * y * y)
        g.translateBy(x: -center.x, y: -center.y)
    }

    func clip(_ path: CGPath, _ draw: () -> Void) {
        group { g.addPath(path); g.clip(); draw() }
    }
    func shape(_ path: CGPath, _ fill: Int?, _ border: Int? = nil, _ weight: CGFloat = 1) {
        g.addPath(path)
        if let fill { g.setFillColor(color(fill)) }
        if let border {
            g.setStrokeColor(color(border)); g.setLineWidth(weight)
            g.drawPath(using: fill == nil ? .stroke : .fillStroke)
        } else { g.fillPath() }
    }
    func paint(_ line: Line, _ fill: Int, _ border: Int? = nil, _ weight: CGFloat = 1) {
        shape(line.path, fill, border, weight)
    }
    func stroke(_ line: Line, _ col: Int, _ weight: CGFloat) {
        shape(line.path, nil, col, weight)
    }
    func oval(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat) -> CGPath {
        CGPath(ellipseIn: CGRect(x: x-rx, y: y-ry, width: 2*rx, height: 2*ry), transform: nil)
    }
    func dot(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat,
             _ col: Int, _ border: Int? = nil, _ weight: CGFloat = 1) {
        shape(oval(x, y, rx, ry), col, border, weight)
    }
    func rounded(_ rect: CGRect, _ r: CGFloat) -> CGPath {
        CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil)
    }
    func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat,
             _ col: Int, _ border: Int? = nil, _ weight: CGFloat = 1) {
        shape(rounded(CGRect(x: x, y: y, width: w, height: h), r), col, border, weight)
    }
    func fade(_ path: CGPath, _ start: Int, _ end: Int) {
        let rect = path.boundingBoxOfPath
        let gradient = CGGradient(colorsSpace: Self.rgb, colors: [color(start),color(end)] as CFArray, locations: nil)!
        clip(path) {
            g.drawLinearGradient(gradient, start: CGPoint(x: rect.midX, y: rect.minY),
                                 end: CGPoint(x: rect.midX, y: rect.maxY), options: [])
        }
    }
    func heart(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ col: Int, outline: Int? = nil) {
        group {
            g.translateBy(x: x, y: y); g.scaleBy(x: size/20, y: size/20)
            let path = Line(0,9).c(-2,8,-12,1,-10,-5).c(-9,-10,-3,-10,0,-6)
                .c(4,-11,10,-9,10,-4).c(11,1,4,7,0,9).z()
            paint(path,col,outline,2.2)
        }
    }
    func sparkle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ fill: Int = 0xFFDB67) {
        group {
            g.translateBy(x: x, y: y); g.scaleBy(x: radius / 10, y: radius / 10)
            let star = Line(0,-12).q(1,-2,10,0).q(1,2,0,12).q(-1,2,-10,0).q(-1,-2,0,-12).z()
            paint(star,fill,ink,2.1)
        }
    }

    private func backdrop() {
        // Soft contact shadow is limited to the desk, never the transparent window.
        group {
            g.setShadow(offset: CGSize(width: 0, height: -3), blur: 7, color: color(0x3A1B16).copy(alpha: 0.23))
            dot(210,274,193,58,palette.base)
        }
        drawDesk()
        drawBody()
    }

    func draw() {
        g.saveGState()
        defer { g.restoreGState() }
        if character == .usagi { drawUsagi(); return }
        if character == .chiikawa { drawChiikawa(); return }
        if character == .hachiware { drawHachiware(); return }
        // Headroom for the tilting leaf during a happy bounce.
        g.translateBy(x: 3, y: 6)
        g.scaleBy(x: 0.986, y: 0.986)
        sprite(.desk, CGRect(x: 0, y: 164, width: 420, height: 181)) { $0.backdrop() }
        if let i = p.keyIndex { drawPressedKey(KeyCap.all[i]) }
        drawHead()
        sprite(.drink, CGRect(x: 339, y: 176, width: 60, height: 102)) { $0.drawDrink() }
        drawMouse()
        drawKeyboardPaw()
        drawReactions()
    }

    func drawIcon() {
        if character == .usagi { drawUsagiIcon(); return }
        if character == .chiikawa { drawChiikawaIcon(); return }
        if character == .hachiware { drawHachiwareIcon(); return }
        let tile = rounded(CGRect(x: 27, y: 27, width: 366, height: 366), 86)
        group {
            g.setShadow(offset: .init(width: 0, height: -5), blur: 9, color: color(0x553323).copy(alpha: 0.3))
            shape(tile,0xFBA86C)
        }
        fade(tile,0xFFE2A0,0xFF956B)
        clip(tile) {
            dot(214,353,217,94,0xFFD39B)
            g.translateBy(x: -9, y: 60); g.scaleBy(x: 1.04, y: 1.04)
            dot(210,317,110,119,fur,ink,6)
            paint(Line(128,212).q(210,308,292,212).z(), palette.accent, ink, 5)
            dot(210,251,14,14,0xFFC351,ink,4)
            dot(205,246,4,3,0xFFFFEC)
            drawHead()
            dot(128,311,32,26,fur,ink,6)
            dot(291,311,32,26,fur,ink,6)
            sparkle(76,208,13,0xFFFFDE)
            sparkle(349,232,10,0xFFFFDE)
        }
    }
}
