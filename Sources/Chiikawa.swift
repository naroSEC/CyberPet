import Foundation
import CoreGraphics

// Separate layers follow the supplied desk and expression references. The
// outline, face and eyes each move independently as the pointer travels.
extension PetArt {
    var chiWhite: Int { 0xFFFEFE }

    func drawChiikawa() {
        sprite(.accessories, CGRect(x: 3, y: 111, width: 410, height: 140)) { $0.chiAccessories() }
        drawChiHead()
        sprite(.desk, CGRect(x: 3, y: 184, width: 415, height: 156)) { $0.roundDesk() }
        deskHands(fur: chiWhite)
        sprite(.pouch, CGRect(x: 4, y: 250, width: 98, height: 90)) { $0.chiPouch() }
        if p.sleep > 0.4 {
            drawReactions()
        } else if p.delight > 0 {
            group {
                g.setAlpha(p.delight)
                heart(77,54+4*sin(p.time*6),24,0xFF9CBB,outline:ink)
                heart(353,36+7*cos(p.time*5),17,0xFFB4CC,outline:ink)
                pastelShine(54,90,9,0xFFEB93,0xD69D6E)
                pastelShine(360,80,12,0xFFD5E5,0xE7809F)
            }
        } else if p.surprise > 0 || p.energy > 0.24 {
            group {
                g.setAlpha(max(p.surprise,min(1,max(0,(p.energy-0.24)*2.5))))
                pastelShine(77,76,11 + sin(p.time*11),0xFFE789,0xD99A70)
                pastelShine(59,98,5,0xFFD5EA,0xEC92B0)
                pastelShine(355,66,8 - sin(p.time*11),0xFFCCDF,0xD77A9F)
            }
        }
    }

    func pastelShine(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ fill: Int, _ edge: Int) {
        group {
            g.translateBy(x: x, y: y)
            g.scaleBy(x: radius/10, y: radius/10)
            let path = Line(0,-12).q(2,-3,10,0).q(3,2,0,12).q(-2,3,-10,0).q(-3,-2,0,-12).z()
            paint(path,fill,edge,2.4)
        }
    }

    private func drawChiHead() {
        group {
            let vertical = max(-5, p.breath + p.tap*3.6 + p.click*1.6 + p.sleep*9 - p.surprise*4 - p.delight*3)
            let tilt = p.gaze.x*0.045 + p.sleep*0.063 + sin(p.time*8)*0.04*p.delight
            g.translateBy(x: 212 + 4.8*p.gaze.x, y: 185+vertical)
            g.rotate(by: tilt)
            g.translateBy(x: -212, y: -185)
            sprite(.head, CGRect(x: 83, y: 7, width: 259, height: 220)) { $0.chiSilhouette() }
            // The blush grows gradually with sustained typing.
            let flush = min(1, max(0, (p.effort - 0.5) * 5))
            if flush > 0.01 {
                group {
                    g.setAlpha(flush * 0.84)
                    clip(chiOutline().path) {
                        let rose = color(0xFF7197)
                        let gradient = CGGradient(colorsSpace: Self.rgb,
                            colors: [rose,rose.copy(alpha:0.65)!,rose.copy(alpha:0)!] as CFArray,
                            locations: [0,0.55,1])!
                        g.drawLinearGradient(gradient,start:CGPoint(x:205,y:32),
                                             end:CGPoint(x:205,y:191),options:.drawsBeforeStartLocation)
                    }
                    stroke(chiOutline(),ink,5.5)
                    chiEarLines()
                }
            }
            group {
                g.translateBy(x: 6.8*p.gaze.x, y: 4.7*p.gaze.y + p.sleep*1.8)
                chiExpression()
            }
            if flush > 0.15 {
                group {
                    g.setAlpha(flush)
                    g.translateBy(x: 288, y: 59 + 2.8*sin(p.time*5))
                    let drop = Line(0,-9).c(2,-2,7,2,6,7).c(5,14,-6,14,-6,6).q(-6,1,0,-9).z()
                    paint(drop,0xDDF8FF,ink,2.4)
                    stroke(Line(-2,4).l(-2,7),0xFFFFFF,2)
                }
            }
        }
    }

    private func chiOutline() -> Line {
        Line(142,45).c(135,35,136,19,148,16).c(159,13,168,21,169,32)
            .c(195,23,229,24,257,33).c(260,18,272,12,281,18)
            .c(290,23,290,37,283,46).c(318,65,335,96,331,131)
            .c(328,171,294,201,252,208).c(225,213,181,211,153,202)
            .c(114,191,90,160,92,122).c(93,90,112,61,142,45).z()
    }

    private func chiEarLines() {
        stroke(Line(142,45).q(144,47,148,48),ink,5.3)
        stroke(Line(169,32).q(170,36,168.5,40),ink,5.2)
        stroke(Line(257,33).q(256,37,257,40),ink,5.2)
        stroke(Line(283,46).q(280,48,275,49),ink,5.1)
    }

    private func chiSilhouette() {
        paint(chiOutline(),chiWhite,ink,5.6)
        chiEarLines()
    }

    private func chiExpression() {
        let smile = p.delight > 0.24
        let concentrating = p.effort > 0.32 && p.effort < 0.56 && !smile
        let tired = p.sleep > 0.52
        let shocked = p.surprise > 0.25
        for side: CGFloat in [-1,1] {
            let x: CGFloat = side < 0 ? 180.5 : 257.4
            let y: CGFloat = side < 0 ? 112.2 : 113.8
            group {
                g.translateBy(x: side < 0 ? 145.6 : 287.3, y: side < 0 ? 133.6 : 136)
                g.rotate(by: side < 0 ? 0.21 : 0.11)
                dot(0,0,22.4 + p.delight*2.5,16.4 + p.energy,0xFBC6D2)
                g.rotate(by: side < 0 ? -0.21 : -0.11)
                for i in -1...1 {
                    let dx = CGFloat(i) * 11
                    let dy = CGFloat(i) * (side < 0 ? 2 : 1.35)
                    stroke(Line(dx+1.5,dy-5.3).q(dx-0.8,dy-2.5,dx-2.7,dy+1.9),ink,3.8)
                }
            }
            let sx = side < 0 ? x-3 : x-2
            let by: CGFloat = 78 + (side > 0 ? 1 : 0) - 5*p.surprise + 2*p.sleep
            if concentrating {
                stroke(Line(sx-side*8,by+9).q(sx,by+7,sx+side*10,by),ink,4.2)
            } else {
                stroke(Line(sx-side*9,by-1.5).q(sx,by-1,sx+side*10,by+3),ink,3.6)
            }
            let wink = side > 0 && p.right > 0.33
            if tired || p.blink > 0.85 || smile || wink {
                let arch: CGFloat = (smile || wink) ? -10 : (tired ? 7 : 2)
                stroke(Line(x-12,y+2).q(x,y+2+arch,x+12,y+2),ink,4.4)
            } else {
                group {
                    g.translateBy(x: x+p.gaze.x*3.5, y: y+p.gaze.y*3.1)
                    g.rotate(by: side < 0 ? -0.17 : 0.20)
                    g.scaleBy(x: 1+p.surprise*0.08, y: (1-p.blink)*(1 + p.surprise*0.12))
                    dot(0,0,16,15.3,ink)
                    dot(1.1,-4.1,6.1,4.7,0xFFFFFF)
                    let glint = Line(-7,3.6).q(0.5,7.5,7.6,3.2).c(5.1,11.6,-4.2,11.5,-7,3.6).z()
                    paint(glint,0xFFF8FA)
                }
            }
        }

        group {
            g.translateBy(x: 221, y: 136)
            if shocked || tired {
                dot(0,8,5.2,5 + 2*p.surprise,0xFFB0BC,ink,3.4)
                if shocked { stroke(Line(-4,19).q(0,21,4,19),ink,2.9) }
                return
            }
            let open = smile || p.left > 0.35 || (p.effort > 0.55 && p.delight < 0.1)
            if open {
                let tongue = Line(-8,6).c(-7,12,-7,22,0,22).c(7,22,8,13,8,6).z()
                paint(tongue,p.effort > 0.55 ? chiWhite : 0xFFADBD,ink,3.7)
            }
            dot(0,0,3.6,3.4,ink)
            stroke(Line(-15,3.6).c(-11,11,-1,9,0,1).c(1,9,11,11,15,4),ink,4.9)
            let chin: CGFloat = open ? 29 : 17
            stroke(Line(-4.5,chin-0.5).q(0,chin+2.3,4.2,chin-0.4),ink,3.3)
            if concentrating {
                stroke(Line(-3,-10).l(-5,-12),ink,1.9)
                stroke(Line(3,-10).l(5,-12),ink,1.9)
            }
        }
    }
}

extension PetArt {
    func drawChiikawaIcon() {
        let tile = rounded(CGRect(x: 27, y: 27, width: 366, height: 366), 86)
        group {
            g.setShadow(offset: CGSize(width: 0, height: -5),blur: 9,color:color(ink).copy(alpha:0.24))
            shape(tile,0xF8B6C5)
        }
        clip(tile) {
            fade(tile,0xFFEBF0,0xFFB0CB)
            group {
                g.setAlpha(0.26)
                for i in 0..<8 {
                    let at = CGFloat(i)*52 + 20
                    box(at,20,23,380,0,0xFFFFFF)
                    box(20,at,380,23,0,0xFFFFFF)
                }
            }
            group {
                g.translateBy(x:-55,y:45)
                g.scaleBy(x:1.25,y:1.25)
                drawChiHead()
                let body = Line(120,185).c(114,214,115,258,133,291)
                    .l(291,291).c(308,255,310,218,304,184)
                paint(body,chiWhite)
                stroke(body,ink,5.6)
                group {
                    g.translateBy(x: 140, y: -183)
                    g.scaleBy(x: 1.38, y: 1.38)
                    chiPouch()
                }
                for side: CGFloat in [-1,1] {
                    let arm = Line(213+side*81,214).q(213+side*67,196,213+side*52,203)
                    stroke(arm,ink,28)
                    stroke(arm,chiWhite,19)
                }
            }
            pastelShine(72,101,14,0xFFE789,0xDC986C)
            pastelShine(346,290,12,0xFEF0A9,0xDD916A)
        }
    }
}
