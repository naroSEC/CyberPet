import CoreGraphics
import Foundation

extension PetArt {
    func drawBody() {
        let body = Line(109,229).c(119,160,303,160,311,229).q(214,253,109,229).z()
        paint(body,fur,ink,5)
        let bib = Line(139,206).q(208,188,281,206).q(270,228,213,245).q(155,229,139,206).z()
        paint(bib,palette.accent,ink,4)
        stroke(Line(169,219).q(215,229,246,219),palette.light,3)
        dot(211,231,10,9,0xFFC451,ink,3)
        dot(208,228,3,2,0xFFFFD9)
        stroke(Line(212,235).l(212,239),ink,2)
    }

    func drawHead() {
        group {
            let bounce = p.breath + p.tap * 4 + p.click * 2 - p.delight * 5 + p.sleep * 11 - p.surprise * 4
            g.translateBy(x: 210 + p.gaze.x * 5, y: 202 + bounce)
            g.rotate(by: p.gaze.x * 0.048 + 0.07 * p.sleep + sin(p.time * 8) * 0.038 * p.delight)
            g.translateBy(x: -210, y: -202)
            for side: CGFloat in [-1,1] {
                group {
                    g.translateBy(x: 210, y: 0); g.scaleBy(x: side, y: 1); g.translateBy(x: -210, y: 0)
                    drawEar(side)
                }
            }

            sprite(.head, CGRect(x: 74, y: 38, width: 272, height: 191)) { $0.faceOutline() }
            drawFruit()
            group {
                g.translateBy(x: 7 * p.gaze.x, y: 4.5 * p.gaze.y + p.sleep * 2)
                drawFace()
            }
        }
    }

    private func drawEar(_ side: CGFloat) {
        g.translateBy(x: 301, y: 94)
        let raised = p.delight * 0.32 + p.surprise * 0.24 + p.tap * 0.12 + p.energy * 0.08
        g.rotate(by: -raised + 0.028 * sin(3 * p.time + side) + 0.055 * side * p.gaze.x)
        g.translateBy(x: -301, y: -94)
        sprite(.ear, CGRect(x: 265, y: 58, width: 120, height: 123)) { $0.earOutline() }
    }

    private func drawFruit() {
        group {
            g.translateBy(x: 197, y: 54)
            g.rotate(by: -0.11 + p.gaze.x * 0.075 + sin(p.time * 4) * 0.025 + p.tap * 0.08)
            sprite(.fruit, CGRect(x: -40, y: -51, width: 81, height: 65)) { $0.fruitOutline() }
        }
    }

    private func drawFace() {
        for side: CGFloat in [-1,1] {
            let x = 210 + side * 76
            dot(x,168,21 + 4*p.delight,12.3 + 2*p.energy,0xFFB3A2)
            for i in -1...1 {
                let cx = x + CGFloat(i) * 8
                stroke(Line(cx + 1.6,164).l(cx - 1.6,171),0xE57470,3.1)
            }
            drawEye(x: 210 + side * 46, side: side)
        }

        let nose = Line(201,154).c(202,149,218,149,219,154)
            .c(220,158,214,163,210,163).c(206,163,200,158,201,154).z()
        paint(nose,ink)
        dot(207,153.8,2.6,1.25,0xAB7964)
        if p.surprise > 0.3 || p.sleep > 0.55 {
            dot(210,177,5,5.5 + 2.5 * p.surprise,0xA45848,ink,3)
        } else {
            let panting = max(p.delight, p.energy, p.click)
            let tongueHeight = 8 + 10 * panting
            let tongue = Line(200,170).c(198,170 + tongueHeight * 1.6,222,170 + tongueHeight * 1.6,220,170).z()
            paint(tongue,0xFA8A82,ink,3.5)
            if panting > 0.25 { stroke(Line(210,173).l(210,177),0xCC625F,2.4) }
            stroke(Line(210,162).l(210,165).c(208,174,197,175,193,168),ink,3.9)
            stroke(Line(210,165).c(212,174,223,175,227,168),ink,3.9)
        }
    }

    private func drawEye(x: CGFloat, side: CGFloat) {
        let wink = side > 0 ? p.right : 0
        let happy = max(p.delight, wink)
        let close = max(p.sleep, p.blink, happy)
        let y = 140 + 4*p.gaze.y
        let browY = 112 - p.surprise*8 - p.delight*3
        stroke(Line(x-6,browY+side*1.2).q(x,browY-3,x+6,browY-side*1.2),0x915636,3.7)
        if close > 0.78 {
            let bend: CGFloat = happy > 0.4 ? -15 : 9
            stroke(Line(x-12,y+2).q(x,y+2+bend,x+12,y+2),ink,5.4)
            return
        }
        group {
            g.translateBy(x: x + 5 * p.gaze.x, y: y)
            g.scaleBy(x: 1 + p.surprise * 0.14, y: (1 - close) * (1 + p.surprise * 0.17))
            sprite(.eye, CGRect(x: -17, y: -20, width: 34, height: 40)) { $0.eyeOutline() }
            if p.energy > 0.74 { sparkle(5,1,4.5,0xFFEA6A) }
        }
    }

    func drawReactions() {
        if p.sleep > 0.4 {
            for i in 0...2 {
                let phase = (p.time*0.36 + CGFloat(i)/3).truncatingRemainder(dividingBy: 1)
                group {
                    g.translateBy(x: 346 + phase * 39, y: 80 - phase * 50)
                    g.rotate(by: -0.15)
                    g.setAlpha(sin(phase * .pi) * p.sleep)
                    let s = 4 + phase * 6
                    let z = Line(-s,-s).l(s,-s).l(-s,s).l(s,s)
                    stroke(z,ink,6.3); stroke(z,0xFAF2DF,3.4)
                }
            }
        } else if p.delight > 0 {
            group {
                g.setAlpha(p.delight)
                heart(62,65 + 5*sin(p.time*5),33,0xFF8992,outline: ink)
                heart(357,43 + 8*cos(p.time*5),24,0xFFAFB5,outline: ink)
                sparkle(37,96,9)
                sparkle(386,81,11)
            }
        } else if p.energy > 0.32 || p.surprise > 0.1 {
            group {
                g.setAlpha(max(p.surprise,min(1,(p.energy - 0.32)*2)))
                sparkle(73,62,10+2*sin(p.time*10))
                sparkle(47,82,6)
                sparkle(349,58,9-2*sin(p.time*10))
            }
        }
    }

    private func faceOutline() {
        let face = Line(95,126)
            .c(99,78,137,48,193,49)
            .c(197,42,207,41,218,48)
            .c(267,45,314,73,323,122)
            .c(328,127,333,138,332,148)
            .c(343,161,337,177,328,182)
            .c(326,196,313,204,296,205)
            .c(280,219,248,221,211,221)
            .c(171,221,140,218,124,207)
            .c(106,207,93,198,92,186)
            .c(80,181,77,163,87,151)
            .q(84,138,95,126).z()
        fade(face.path,0xFFFFF9,0xFFF5DF)
        clip(face.path) {
            let rim = Line(76,157).c(96,203,139,208,209,209).c(283,209,325,196,342,151)
                .l(348,247).l(64,247).z()
            paint(rim,0xF7DFBF)
            stroke(Line(109,113).c(118,89,141,70,158,68),0xFFFFFF,8)
            dot(169,65,4,3,0xFFFFFF)
            // A toasted patch of fur on one side, with a small lock at the temple.
            let patch = Line(230,44).c(244,48,246,67,261,76)
                .q(260,70,263,69).c(278,92,289,88,295,113)
                .q(299,109,299,103).q(312,126,334,127).l(325,42).z()
            paint(patch,0xF9BC87)
            stroke(Line(270,69).q(290,77,300,91),0xFFD59F,5)
        }
        shape(face.path,nil,ink,5.7)
    }

    private func earOutline() {
        let ear = Line(271,70).c(298,57,328,64,348,87)
            .c(362,103,382,127,375,148)
            .c(368,171,332,182,313,160)
            .c(299,144,305,95,271,70).z()
        fade(ear.path,0xF5AF74,0xE69062)
        clip(ear.path) {
            let end = Line(298,131).q(329,167,357,147).q(376,136,375,111)
                .l(392,159).l(327,193).z()
            paint(end,0xCC7553)
            stroke(Line(309,79).q(330,83,339,99),0xFFD29A,7)
            dot(346,108,3.4,4.1,0xFFD29A)
        }
        shape(ear.path,nil,ink,5.7)
    }

    private func fruitOutline() {
        let citrus = Line(0,-31).c(15,-37,34,-27,34,-11)
            .c(35,2,20,9,1,8).c(-21,9,-35,1,-34,-13).c(-33,-29,-13,-36,0,-31).z()
        fade(citrus.path,0xFFCA40,0xFF8E25)
        clip(citrus.path) {
            paint(Line(-35,-10).q(0,10,34,-16).l(35,13).l(-35,13).z(),0xFA792C)
            stroke(Line(-23,-17).q(-21,-22,-15,-23),0xFFF4A7,4.5)
            dot(15,-11,1.9,1.9,0xDD6827); dot(22,-15,1.6,1.6,0xDD6827)
            dot(20,-7,1.4,1.4,0xDD6827)
        }
        shape(citrus.path,nil,ink,4.4)
        stroke(Line(-2,-26).q(1,-36,7,-40),ink,4)
        let leaf = Line(2,-33).q(10,-50,35,-41).q(25,-21,2,-33).z()
        paint(leaf,0x83CA86,ink,3.9)
        stroke(Line(6,-33).l(17,-36),0x488357,2.2)
    }

    private func eyeOutline() {
        let eye = oval(0,0,13.5,16.7)
        fade(eye,0x392322,0x8D4B32)
        shape(eye,nil,0x412826,3.2)
        stroke(Line(-6,10).q(0,14,6,9),0xCC8151,3.5)
        dot(-4,-6,5.5,5.7,0xFFFFFE)
        dot(5,2,2.6,2.6,0xFFFBEB)
    }
}
