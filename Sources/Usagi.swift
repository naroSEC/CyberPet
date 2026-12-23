import Foundation
import CoreGraphics

extension PetArt {
    private var vanilla: Int { 0xFFF0C9 }
    private var flush: CGFloat { min(1, max(0, (p.effort - 0.46) * 4.8)) }

    func drawUsagi() {
        // Leave the two desks at the same height above the bottom edge.
        // Usagi's ears occupy the extra space above the shared work surface.
        g.translateBy(x: 0, y: 57)
        sprite(.accessories, CGRect(x: 19, y: 101, width: 389, height: 138)) { $0.usagiAccessories() }
        usagiHead()
        sprite(.desk, CGRect(x: 3, y: 184, width: 415, height: 156)) { $0.roundDesk() }
        deskHands(fur: vanilla)
        sprite(.star, CGRect(x: 6, y: 251, width: 94, height: 91)) { $0.usagiStar() }
        usagiReactions()
    }

    private func usagiHead() {
        let bounce = max(-5, p.breath + 3.5*p.tap + p.click*2 + p.sleep*10 - p.delight*4 - p.surprise*3)
        let tilt = 0.052*p.gaze.x + 0.057*p.sleep + 0.043*p.delight*sin(p.time*8)
        group {
            g.translateBy(x: 211+4.8*p.gaze.x, y: 187+bounce)
            g.rotate(by: tilt)
            g.translateBy(x: -211, y: -187)

            let head = Line(211,30.5).c(145,30.5,93,68,93,123)
                .c(93,178,143,207,211,207).c(278,207,328,178,328,123)
                .c(328,70,279,30.5,211,30.5).z()
            paint(head, vanilla)
            if flush > 0 {
                group {
                    g.setAlpha(flush)
                    clip(head.path) {
                        let tint = color(0xFF5140)
                        let gradient = CGGradient(colorsSpace: Self.rgb,
                            colors: [tint,tint.copy(alpha:0.7)!,tint.copy(alpha:0)!] as CFArray,
                            locations:[0,0.54,1])!
                        g.drawLinearGradient(gradient, start:CGPoint(x:211,y:30.5),
                                             end:CGPoint(x:211,y:174), options:.drawsBeforeStartLocation)
                    }
                }
            }
            stroke(head,ink,5.5)
            usagiEar(side: -1)
            usagiEar(side: 1)
            group {
                g.translateBy(x: 6.2*p.gaze.x, y: 4.5*p.gaze.y+2*p.sleep)
                usagiFace()
            }
        }
    }

    // Each ear has its own tip and two bend points. The roots barely move while
    // typing. As Usagi nods off the tips curl down the sides of the cheeks.
    private func usagiEar(side: CGFloat) {
        let fold = p.sleep * p.sleep * (3 - 2*p.sleep)
        let nudge = (6.5*p.gaze.x + 1.85*sin(p.time*3.3 + side*0.48))*side
        let flick = p.tap*8 + p.delight*(8+4*sin(p.time*8)) + p.surprise*6
        let lean = (side < 0 ? -6.5 : 6.5) + nudge + flick
        let root: CGFloat = side < 0 ? 20.5 : 12.5
        let shorten = 3.5*p.tap + 1.7*(1-cos(p.time*3.3)) + 3*p.delight
        // Pass through a sideways pose. A straight interpolation between
        // raised and dropped tips would collapse the ear halfway through.
        func bend(_ raised: CGFloat, _ sideways: CGFloat, _ dropped: CGFloat) -> CGFloat {
            let t = fold < 0.5 ? fold * 2 : (fold - 0.5) * 2
            let a = fold < 0.5 ? raised : sideways
            let b = fold < 0.5 ? sideways : dropped
            return a + (b - a) * t
        }
        group {
            g.translateBy(x: 211, y: 0)
            g.scaleBy(x: side, y: 1)
            let tip = root + lean
            let ear = Line(bend(root+7.5,45,66),bend(36,41,43))
                .c(bend(root+19+lean*0.5,59,113),bend(4,4,38),
                   bend(tip+15,104,130),bend(-38+shorten,1,116),
                   bend(tip,115,151),bend(-39.5+shorten,12,138))
                .c(bend(tip-17,130,157),bend(-41+shorten,27,145),
                   bend(tip-13,105,133),bend(-16+shorten,31,151),
                   bend(root-10+lean*0.4,82,120),bend(3,31,137))
                .q(bend(root-9,55,95),bend(19,29,79),bend(root-7,28,49),bend(35,39,42))
            paint(ear,vanilla)
            let inside = Line(bend(root+4.5,43,69),bend(34,37,49))
                .c(bend(root+14+lean*0.55,67,109),bend(7,9,49),
                   bend(tip+9,104,128),bend(-32+shorten,6,123),
                   bend(tip+1,111,144),bend(-34+shorten,15,138))
                .c(bend(tip-6,116,124),bend(-35+shorten,23,144),
                   bend(root-5+lean,77,102),bend(-7,15,86),
                   bend(root+4.5,43,69),bend(34,37,49)).z()
            paint(inside,0xFAC0BF)
            if flush > 0 {
                group {
                    g.setAlpha(flush)
                    paint(ear,0xFF5140)
                }
            }
            stroke(ear,ink,5)
        }
    }

    private func usagiFace() {
        let smile = p.delight > 0.28
        let drowsy = p.sleep > 0.48
        let dazed = flush > 0.58 || p.surprise > 0.32
        let open = smile || p.left > 0.2 || p.spirals > 0.2 || (p.effort > 0.22 && !dazed)

        for side: CGFloat in [-1,1] {
            let x: CGFloat = side < 0 ? 170 : 238.5
            let y: CGFloat = side < 0 ? 114.9 : 115.8
            group {
                g.translateBy(x:side < 0 ? 136 : 276.5,y:side < 0 ? 135 : 137.6)
                g.rotate(by:0.12)
                dot(0,0,22.4+p.delight*1.3,16.5,0xFFC0C3)
                for i in -1...1 {
                    let x = CGFloat(i)*11.2
                    stroke(Line(x+1.6,-4.7).q(x,-1.4,x-1.8,2.7),ink,4.1)
                }
            }

            // Tall crescent eyebrows are the main expression even at icon size.
            let lift = p.surprise*5 + p.delight*2 - p.tap*1.8
            stroke(Line(x-side*9,72-lift).c(x+side*5,69-lift,x+side*28,82-lift,
                                           x+side*33,102-lift),ink,3.45)
            let wink = side > 0 && p.right > 0.25
            if drowsy || smile || wink || p.blink > 0.86 {
                let bend: CGFloat = smile || wink ? -12 : 7
                stroke(Line(x-10,y+1).q(x,y+1+bend,x+10,y+1),ink,4.2)
            } else {
                group {
                    g.translateBy(x:x+p.gaze.x*3.5,y:y+p.gaze.y*3)
                    g.rotate(by:side*0.15)
                    g.scaleBy(x:1,y:1-p.blink)
                    if dazed {
                        dot(0,0,9.5,9.2,0xFFFFFF,ink,3)
                    } else {
                        dot(0,0,13.4,12.7,ink)
                        dot(0.5,-3.3,4.7,3.7,0xFFFFFF)
                        paint(Line(-6,3).q(0,5.6,6.3,2.8).q(-0.2,11,-6,3).z(),0xFFFFFF)
                    }
                }
            }
        }
        group {
            g.translateBy(x:207.5,y:130.8)
            if drowsy {
                dot(0,9,5,6,0xF59886,ink,3.1)
            } else {
                if open {
                    let tongue = Line(-7.3,6).c(-8,28,7,28,7.7,6).z()
                    paint(tongue,0xFF9E99,ink,3.4)
                } else {
                    stroke(Line(-4,8).q(-10,15,1.5,18.3),ink,3.3)
                }
                dot(0,0,3.4,3.5,ink)
                stroke(Line(-15.5,3).c(-11,9,-2,10,0,0.6).c(2,10,12,10,17,4),ink,3.9)
            }
        }
        if p.shades > 0 { usagiSunglasses() }
        else if p.spirals > 0 { usagiSpirals() }
    }

    private func usagiSpirals() {
        group {
            g.setAlpha(p.spirals)
            for x: CGFloat in [170,239] {
                dot(x,115,31,31,0xFFF4F8,0xCA7897,2.7)
                group {
                    g.translateBy(x:x,y:115)
                    g.rotate(by:p.time*8.5)
                    let spiral = Line(0,0)
                    for i in 1...100 {
                        let t = CGFloat(i) / 100
                        let angle = t * 5.25 * .pi
                        spiral.l(26*t*cos(angle),26*t*sin(angle))
                    }
                    stroke(spiral,0xEE9CC0,3.4)
                }
                dot(x,115,9,8.7,ink)
                dot(x+0.5,112.4,3.6,2.5,0xFFFFFF)
            }
            stroke(Line(201,112).q(204,109,208,112),0xCA7897,3)
        }
    }

    private func usagiSunglasses() {
        group {
            g.setAlpha(p.shades)
            g.translateBy(x:0, y: -24*(1-p.shades))
            let black = 0x201A22
            box(127,101,156,6,1,black)
            for x: CGFloat in [169,240] {
                let lens = Line(x-31,104).l(x+31,104).l(x+31,116).l(x+26,116)
                    .l(x+26,123).l(x+21,123).l(x+21,129).l(x+15,129)
                    .l(x+15,134).l(x-15,134).l(x-15,129).l(x-21,129)
                    .l(x-21,123).l(x-26,123).l(x-26,116).l(x-31,116).z()
                paint(lens,black)
                for i in 0..<3 {
                    let d = CGFloat(i)*5.3
                    box(x-21+d,107+d,5.3,5.3,0,0xFFFFFF)
                    box(x-10.4+d,107+d,5.3,5.3,0,0xFFFFFF)
                }
            }
        }
    }

    private func usagiReactions() {
        if p.sleep > 0.4 {
            drawReactions()
        } else if p.delight > 0 {
            group {
                g.setAlpha(p.delight)
                heart(102,36+5*sin(p.time*6),28,0xFF96A1,outline:ink)
                heart(315,18+6*cos(p.time*5),22,0xFFB8B7,outline:ink)
                pastelShine(77,72,9,0xFFE479,0xD39040)
                pastelShine(344,53,10,0xFFE479,0xD39040)
            }
        } else if p.shades > 0 || p.energy > 0.23 || p.surprise > 0 {
            group {
                g.setAlpha(max(p.shades,p.surprise,min(1,max(0,(p.energy-0.23)*2.6))))
                pastelShine(82,69,10+sin(p.time*9),0xFFF18D,0xD58A42)
                pastelShine(66,91,5,0xFFD0AB,0xDD8A52)
                pastelShine(334,58,9-sin(p.time*9),0xFFDF6E,0xD48A37)
            }
        }
    }

    func drawUsagiIcon() {
        let tile = rounded(CGRect(x:27,y:27,width:366,height:366),86)
        group {
            g.setShadow(offset:CGSize(width:0,height:-5),blur:9,color:color(ink).copy(alpha:0.24))
            shape(tile,0xF8B060)
        }
        clip(tile) {
            fade(tile,0xFFF1BF,0xFFA666)
            group {
                g.translateBy(x:-56,y:103)
                g.scaleBy(x:1.26,y:1.26)
                dot(211,232,91,90,vanilla,ink,5.6)
                usagiHead()
                group {
                    g.translateBy(x:149,y:-148)
                    g.scaleBy(x:1.2,y:1.2)
                    usagiStar()
                }
                for side: CGFloat in [-1,1] {
                    let arm = Line(211+side*75,217).q(211+side*62,201,211+side*42,209)
                    stroke(arm,ink,28); stroke(arm,vanilla,18.5)
                }
            }
            pastelShine(107,110,16,0xFFF296,0xD98C47)
            pastelShine(323,102,11,0xFFF296,0xD98C47)
        }
    }
}
