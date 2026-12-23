import Foundation
import CoreGraphics

extension PetArt {
    private var snow: Int { 0xFFFEFE }
    private var sky: Int { 0x79AED8 }

    func drawHachiware() {
        g.translateBy(x: 0, y: character.headroom)
        sprite(.accessories, CGRect(x: 6, y: 90, width: 386, height: 128)) { $0.hachiwareAccessories() }
        // The shoulders stay behind the paws even when the chin lifts or tilts away.
        let shoulders = Line(121,207).c(121,167,169,149,215,149)
            .c(277,149,311,167,312,207).z()
        paint(shoulders,snow,ink,4.6)
        hachiwareHead()
        sprite(.desk, CGRect(x: 8, y: 190, width: 402, height: 146)) { $0.hachiwareDesk() }
        group {
            // Move the keyboard and paws together on the wider, straight-edged desk.
            g.translateBy(x: 7, y: 1)
            deskHands(fur: snow)
        }
        sprite(.camera, CGRect(x: 26, y: 249, width: 76, height: 60)) { $0.hachiwareCamera() }
        hachiwareReactions()
    }

    private func hachiwareHead() {
        group {
            let bounce = p.breath + p.tap*3.6 + p.click*1.8 + p.sleep*10 - p.delight*3 - p.surprise*4
            turnHead(around: CGPoint(x: 215, y: 191), bounce: bounce)
            // The tips flex independently while the roots stay attached to the cheeks.
            let fold = p.sleep * 10 + p.tap * 2.4
            let flick = p.delight * sin(p.time * 9) + p.surprise
            let left = 149 + 5*p.gaze.x - 0.45*fold - 3*flick
            let right = 284 + 5*p.gaze.x + 0.45*fold + 3*flick
            let ly = 2.4 + fold + 1.4*flick
            let ry = 0.8 + fold - 1.4*flick
            let outline = Line(129.5,52.5)
                .c(131,31,135,ly+13,left-4,ly+2).q(left-2,ly-2,left+4,ly)
                .c(left+16,ly+3,181,16.5,191,27)
                .q(213.5,22.3,237.5,26.8)
                .c(249,14.2,right-16,ry+3,right-4,ry).q(right+1,ry-1.5,right+4,ry+3)
                .c(right+11,ry+17,300,31,301.6,52.6)
                .c(325,68.5,338,95.5,338,122)
                .c(338,181,279,205.5,215,205.5)
                .c(147,205.5,93,182.7,93,121)
                .c(93,92.5,106,68,129.5,52.5).z()
            paint(outline,snow)
            clip(outline.path) {
                hachiwareMarking()
            }
            stroke(outline,ink,5.4)
            group {
                turnFace(around: CGPoint(x: 221, y: 107))
                hachiwareFace()
            }
        }
    }

    // The white peak follows the face as it turns. The outer ends meet the ear roots.
    private func hachiwareMarking() {
        let mid = 218 + 12*p.gaze.x
        let y = 48 + 9*p.gaze.y - 10*p.surprise
        let happy = p.delight
        let sleepy = p.sleep
        let dip = 21 - 5*happy - 22*sleepy - 7*p.surprise
        let peakWidth = 28 - 25*happy
        let pitch = min(0, p.gaze.y) * 10
        let width = 4.5*happy
        let fringe = Line(118,58)
            .c(142,68-6*happy+pitch,mid-peakWidth,y+dip,mid-width,y+13*happy)
            .l(mid,y).l(mid+width,y+13*happy)
            .c(mid+peakWidth,y+dip,287,73-10*happy+pitch,313,60)
        let cap = CGMutablePath()
        cap.addPath(fringe.path)
        cap.addLine(to: CGPoint(x: 314, y: -10))
        cap.addLine(to: CGPoint(x: 117, y: -10))
        cap.closeSubpath()
        shape(cap,sky)
        stroke(fringe,ink,4.5)
    }

    private func hachiwareFace() {
        let happy = p.delight > 0.25
        let drowsy = p.sleep > 0.48
        let focused = p.effort > 0.54 && !happy && !drowsy && p.scrollReaction < 0.15
        for side: CGFloat in [-1,1] {
            let x: CGFloat = side < 0 ? 181.8 : 259.6
            let y: CGFloat = side < 0 ? 106.2 : 107.8
            group {
                g.translateBy(x: side < 0 ? 143.5 : 291.4, y: side < 0 ? 129.5 : 132.1)
                g.rotate(by: side < 0 ? 0.17 : 0.12)
                dot(0,0,22.8 + 1.2*p.delight,16.8 + 1.3*p.energy,0xFFCCD6)
                for i in -1...1 {
                    let dx = CGFloat(i)*11.5
                    stroke(Line(dx+1.9,-5.3).q(dx,-1,dx-1.7,2.7),ink,4.1)
                }
            }

            let bx = x - (side < 0 ? 1.9 : 6.3)
            let by = 78.4 + 1.5*p.sleep - p.surprise*4 + p.tap - min(0, p.gaze.y)*3.2
            if focused {
                stroke(Line(x+side*11,by-3).q(x+side*6,by-5,x,by+1)
                        .q(x-side*7,by+8,x-side*14,by+5),ink,3.7)
                stroke(Line(x-side*19,by+6).l(x-side*21,by+4),ink,2.5)
            } else {
                dot(bx,by,3.8,2.55,ink)
            }
            let wink = side > 0 && p.right > 0.25
            if happy || drowsy || wink || p.blink > 0.86 {
                let bend: CGFloat = happy || wink ? -10 : 6
                stroke(Line(x-12,y+2).q(x,y+2+bend,x+12,y+2),ink,4.4)
            } else {
                group {
                    g.translateBy(x: x+4.5*p.eyes.x, y: y+4*p.eyes.y)
                    g.rotate(by: 0.19*side)
                    g.scaleBy(x: 1+0.1*p.surprise, y: (1-p.blink)*(1+0.12*p.surprise))
                    dot(0,0,16.1,15.2,ink)
                    dot(0.45,-4.2,6,4.35,0xFFFFFF)
                    paint(Line(-7.2,3.4).q(0.1,6.3,7.2,3.4).c(5.4,11.2,-4.4,11.6,-7.2,3.4).z(),0xFFFFFF)
                }
            }
        }
        group {
            g.translateBy(x: 222.4, y: 130.2)
            if drowsy || p.surprise > 0.3 {
                dot(0,7,5.5,5.9+2*p.surprise,0xFFB6C2,ink,3.3)
            } else if focused {
                let mouth = Line(-11,0).l(-6,6).l(-2,2).l(3,7).l(8,2).l(12,0)
                    .l(11,18).q(0,13,-11,18).z()
                paint(mouth,0xFFAFC3,ink,3.5)
                stroke(Line(-14,-5).l(-11,-1),ink,3.1)
                stroke(Line(14,-5).l(11,-1),ink,3.1)
                stroke(Line(-4,-9).l(-6,-13),ink,2.4)
                stroke(Line(4,-9).l(6,-13),ink,2.4)
            } else {
                let open = happy || p.left > 0.25 || (p.effort > 0.14 && p.scrollReaction < 0.15)
                if open {
                    let mouth = Line(-8,6).c(-7.3,29,7.5,29,8,6).z()
                    paint(mouth,0xFFACBA,ink,3.6)
                    stroke(Line(-1,9).l(-2,12),ink,2.5)
                }
                dot(0,0,3.6,3.55,ink)
                stroke(Line(-16,3.2).c(-12,11,-2,9.5,0,0.4).c(2,9.5,12,11,16,4),ink,4.8)
                let chin: CGFloat = open ? 29 : 17
                stroke(Line(-4.7,chin-0.5).q(0,chin+2.6,4.5,chin-0.5),ink,3.3)
            }
        }
        if p.scrollReaction > 0 && !drowsy && !happy {
            group {
                g.setAlpha(p.scrollReaction)
                g.translateBy(x: 176 + p.eyes.x*3.5, y: 122 + p.eyes.y*3 + 7*(1-p.scrollReaction))
                g.scaleBy(x: 1, y: 1-0.2*p.roll)
                let tear = Line(2,0).c(-3,8,-14,19,-14,28).c(-14,41,2,42,4,30)
                    .q(6,14,2,0).z()
                paint(tear,0x99E1F7,ink,3.3)
                stroke(Line(-6,20).q(-10,25,-9,29),0xF4FEFF,2.8)
            }
        }
    }

    private func hachiwareReactions() {
        if p.sleep > 0.4 {
            drawReactions()
        } else if p.delight > 0 {
            group {
                g.setAlpha(p.delight)
                heart(78,48+4*sin(p.time*6),25,0xFFA7B8,outline:ink)
                heart(348,34+6*cos(p.time*5),19,0xFFBDCA,outline:ink)
                pastelShine(53,79,9,0xFFE88C,0xDC9E52)
                pastelShine(369,66,10,0xBCEBFF,0x669ED2)
            }
        } else if p.surprise > 0 || (p.effort > 0.54 && p.scrollReaction < 0.15) {
            group {
                g.setAlpha(max(p.surprise,min(1,(p.effort-0.54)*8)))
                let pulse = 2*sin(p.time*23)
                for side: CGFloat in [-1, 1] {
                    let x = 211 + side*(136 + pulse)
                    stroke(Line(x,75).l(x+side*5,65),ink,3.6)
                    stroke(Line(x+side*6,83).l(x+side*14,79),ink,3.6)
                }
            }
        }
        // A little reflection on the painted camera responds to a mouse click.
        if p.left > 0 || p.delight > 0 {
            group {
                g.setAlpha(max(p.left,p.delight))
                pastelShine(69,289,5+3*p.left,0xFFFFFF,0x8BD0ED)
                pastelShine(94,262,7+2*sin(p.time*7),0xFFF7AC,0xDE994B)
            }
        }
    }

    func drawHachiwareIcon() {
        let tile = rounded(CGRect(x:27,y:27,width:366,height:366),86)
        group {
            g.setShadow(offset:CGSize(width:0,height:-5), blur:9, color:color(ink).copy(alpha:0.24))
            shape(tile,0x8DC2ED)
        }
        clip(tile) {
            fade(tile,0xE2F5FF,0x8DC2ED)
            group {
                g.translateBy(x:-57,y:63)
                g.scaleBy(x:1.24,y:1.24)
                dot(215,221,87,84,snow,ink,5.6)
                hachiwareHead()
                group {
                    g.translateBy(x:123,y:-194)
                    g.scaleBy(x:1.44,y:1.44)
                    hachiwareCamera()
                }
                for side: CGFloat in [-1,1] {
                    let arm = Line(215+side*76,216).q(215+side*67,197,215+side*46,207)
                    stroke(arm,ink,29)
                    stroke(arm,snow,19)
                }
            }
            pastelShine(78,105,13,0xFFF5A7,0xE3A24C)
            pastelShine(341,304,12,0xE2FAFF,0x4C8EC3)
        }
    }
}
