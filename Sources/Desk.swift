import CoreGraphics
import Foundation

extension PetArt {
    func drawDesk() {
        let edge = Line(14,259).c(10,178,405,178,406,259).l(406,271)
            .c(405,354,15,354,14,271).z()
        paint(edge,palette.base,ink,5.8)
        let top = oval(210,259,196,62)
        fade(top,palette.top,palette.edge)
        clip(top) {
            shape(oval(210,262,191.5,58),nil,0xFFF4CE,3.2)
            // Fine inlaid dashes along the rim.
            group {
                g.setAlpha(0.57)
                g.setLineDash(phase: 0, lengths: [3.5,6])
                shape(oval(210,258,186,56),nil,0xFFFFFF,1.7)
            }
            dot(208,222,137,16,palette.edge)
        }
        shape(top,nil,ink,5.8)
        dot(79,262,43,32,0xFFFBDF,0xA96C51,2.8)
        dot(79,262,39,28,palette.light)
        group {
            g.setAlpha(0.7)
            shape(oval(79,262,35,24),nil,0xFFFFFF,2)
        }
        drawKeyboard()
    }

    private func drawKeyboard() {
        let base = Line(127,240).q(128,235,135,235).l(326,235).q(333,235,335,241)
            .l(348,298).q(350,310,340,310).l(122,310).q(112,310,114,298).z()
        paint(base,palette.dark,ink,4)
        let lip = Line(127,239).q(128,234,135,234).l(326,234)
            .q(333,234,335,240).l(347,296).q(348,304,341,304)
            .l(121,304).q(113,304,115,296).z()
        paint(lip,palette.light,ink,3.5)
        for key in KeyCap.all {
            let r = key.rect
            let modifier = key.column == 0 || r.width > 17 || key.row == 4
            let peach = key.code == 50 || key.code == 36 || key.code == 49
            let fill = (peach ? 0xFFAA91 : (modifier ? palette.accent : 0xFFFFF7))
            let rim = (peach ? 0xBC6157 : (modifier ? palette.dark : 0x907366))
            shape(rounded(r.offsetBy(dx: 0, dy: 1),2.3),rim)
            shape(rounded(r.insetBy(dx: 0, dy: 0.5).offsetBy(dx: 0, dy: -0.5),2.1),fill,rim,1.1)
            if key.code == 49 {
                heart(r.midX,r.midY,6.3,0xFFF7EA)
            } else if key.code == 36 {
                stroke(Line(r.midX+3,r.midY-2).l(r.midX+3,r.midY+1).l(r.midX-3,r.midY+1),0xFFFFFF,1.5)
            } else {
                let length: CGFloat = modifier ? 2 : 1
                stroke(Line(r.midX-length,r.midY).l(r.midX+length,r.midY),rim,1.5)
            }
        }
    }

    func drawPressedKey(_ key: KeyCap) {
        let r = key.rect
        shape(rounded(r.insetBy(dx: -1.1, dy: -1), 2.8), 0xFFC139, 0xAB4A24, 1.8)
        stroke(Line(r.minX+1.8,r.maxY-1).l(r.maxX-1.8,r.maxY-1), 0xFFF1A4, 2.8)
    }

    // Each arm is an articulated brush stroke, shoulder to paw, with a slightly
    // curved elbow and a rounded wrist. Its tip is anchored to the moving device.
    private func arm(from start: CGPoint, via elbow: CGPoint, to tip: CGPoint, radius: CGFloat) {
        let curve = Line(start.x,start.y).q(elbow.x,elbow.y,tip.x,tip.y)
        stroke(curve,ink,2 * radius + 9)
        stroke(curve,shadow,2 * radius)
        stroke(Line(start.x-1,start.y-1.5).q(elbow.x-1,elbow.y-2,tip.x-1,tip.y-2),fur,2*radius-3.4)
        for dir: CGFloat in [-1,1] {
            let x = tip.x + dir * 4.9
            stroke(Line(x,tip.y+radius-5.8).l(x+dir,tip.y+radius-2.7),0xBE8060,2.1)
        }
    }

    func drawKeyboardPaw() {
        let tip = CGPoint(x: p.key.x, y: p.key.y-11)
        if p.tap > 0.1 {
            group {
                g.setAlpha(p.tap * 0.22)
                dot(tip.x,p.key.y,22,8,ink)
            }
        }
        let shoulder = CGPoint(x: 286+p.gaze.x*4, y: 201 + p.breath + p.sleep * 8)
        let bend = CGPoint(x: max(shoulder.x, tip.x) + 11 - 6*p.tap, y: (tip.y + shoulder.y)/2 + 6)
        arm(from: shoulder, via: bend, to: tip, radius: 14)
        if p.tap > 0.08 {
            group {
                g.setAlpha(p.tap)
                for side: CGFloat in [-1,1] {
                    let x = tip.x + 19*side
                    let mark = Line(x,tip.y+7).l(x+side*6,tip.y+2)
                    stroke(mark,ink,5.4); stroke(mark,0xFFF193,2.8)
                }
                sparkle(tip.x-14,tip.y+20,5.1,0xFFF38B)
            }
        }
    }

    func drawMouse() {
        let x = 79 + p.mouse.x * 15
        let y = 262 + p.mouse.y * 9 + p.click * 2
        group {
            g.translateBy(x: x, y: y)
            g.rotate(by: -0.13 + p.mouse.x * 0.09)
            dot(0,3,17,17,palette.dark,ink,3.2)
            let shell = oval(0,0,17.2,17.5)
            shape(shell,0xFFFFF9,ink,3.2)
            clip(shell) {
                if p.left > 0 { g.setAlpha(p.left); box(-18,1,18,18,0,0xFFAA77) }
                if p.right > 0 { g.setAlpha(p.right); box(0,1,18,18,0,0xFFAAA3) }
            }
            stroke(Line(-16,0).q(0,5,16,0),ink,2.3)
            stroke(Line(0,3).l(0,17),ink,2.3)
            box(-3,2,6,8,2.9,p.roll > 0 ? 0xFF8D6C : palette.accent,ink,1.6)
        }
        let wrist = CGPoint(x: x + 2 + p.right*3 - p.left*3,
                            y: y - 13 + p.click * 4 + sin(p.time*39) * p.roll * 2.8)
        arm(from: CGPoint(x: 129+p.gaze.x*5, y: 200+p.breath+p.sleep*7),
            via: CGPoint(x: 104+p.mouse.x*8, y: 201+p.mouse.y*8), to: wrist, radius: 14)
        if p.click > 0.05 {
            group {
                g.setAlpha(p.click)
                let dir: CGFloat = p.left > p.right ? -1 : 1
                sparkle(x + dir * 25,y + 8,8.6,p.left > p.right ? 0xFFE46A : 0xFF9E9C)
                dot(x + dir*22,y-5,2.6,2.6,0xFFFFFF,ink,1.5)
            }
        }
        if p.roll > 0.05 {
            group {
                g.setAlpha(p.roll)
                for i in 0...1 {
                    let top = y + 8*CGFloat(i) + 2.6*sin(p.time*24)
                    stroke(Line(x-33,top).l(x-28,top-4).l(x-23,top),palette.dark,3.4)
                }
            }
        }
    }

    func drawDrink() {
        group {
            g.translateBy(x: 368, y: 229)
            dot(0,37,21,6,palette.base)
            let straw = Line(5,-7).l(11,-39).l(23,-45)
            stroke(straw,ink,9); stroke(straw,0xFFF6E3,4.8)
            stroke(Line(9,-32).l(8,-28),0xFF897D,5)
            stroke(Line(16,-42).l(19,-43),0xFF897D,5)
            let glass = Line(-19,-9).l(19,-9).l(14,30)
                .q(13,36,0,36).q(-14,36,-14,30).z()
            paint(glass,0xFFFAE2,ink,4)
            clip(glass.path) {
                let juice = Line(-18,1).q(-11,-4,-1,1).q(12,6,18,0).l(16,40).l(-20,40).z()
                fade(juice.path,0xFFE477,0xFF8B33)
                stroke(Line(-11,3).l(-9,23),0xFFF5B9,3.2)
                heart(3,16,13,0xFFFFDE)
            }
            box(-21,-14,42,9,4.5,palette.accent,ink,3.4)
            stroke(Line(-14,-10).l(-6,-10),0xFFFFFF,2)
            dot(-16,-16,9,9,0xFFA736,ink,3)
            paint(Line(-16,-23).q(-14,-34,-4,-30).q(-5,-23,-16,-23).z(),0x85BF65,ink,2.5)
        }
    }
}
