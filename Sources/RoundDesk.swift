import CoreGraphics
import CoreText
import Foundation

// The round desks and Hachiware's workbench share the same keys and paw travel.
extension PetArt {
    func roundDesk() {
        let lip = Line(13,254).c(13,173,407,173,407,254)
            .l(407,266).c(409,301,326,329,212,329)
            .c(101,329,15,302,13,268).z()
        paint(lip,palette.base,ink,5.4)
        let surface = Line(13,256).c(13,220,95,191,207,191)
            .c(326,191,408,219,407,257)
            .c(406,290,315,318,208,318).c(99,318,13,292,13,256).z()
        paint(surface,palette.top,palette.edge,3)
        stroke(Line(15,266).c(2,223,91,191,207,191).c(326,191,412,220,407,263),ink,3.6)
        dot(89,241,44,27,palette.light,palette.edge,2.1)
        if character == .usagi { usagiCard() } else { chiCandy() }
        facingKeyboard()
    }

    func facingKeyboard() {
        let base = Line(146,213).q(148,208,153,208).l(335,208).q(341,208,343,214)
            .l(366,276).q(369,288,361,288).l(126,288).q(118,288,122,277).z()
        let housing = character == .usagi ? 0xB88863 : 0xA1879F
        paint(base,character == .hachiware ? palette.dark : housing,ink,2.8)
        let front = Line(147,212).q(148,208,154,208).l(335,208).q(341,208,343,214)
            .l(365,276).q(367,282,361,282).l(126,282).q(120,282,123,275).z()
        paint(front,0xF5EAF1,ink,1.8)

        // Fixed miniature legends face the pet, as on its physical keyboard.
        // These paths are static, and are entirely independent of text input.
        let labels = [
            ["·","1","2","3","4","5","6","7","8","9","0","−","=","←"],
            ["⇥","Q","W","E","R","T","Y","U","I","O","P","[","]","/"],
            ["caps","A","S","D","F","G","H","J","K","L",":","'","↵"],
            ["shift","Z","X","C","V","B","N","M",",",".","/","shift"],
            ["fn","⌃","⌥","⌘","","⌘","⌥","←","↑","↓","→"]
        ]
        let font = CTFontCreateWithName("HelveticaNeue-Medium" as CFString, 9.25, nil)
        let markColor = palette.dark
        for key in KeyCap.all {
            let r = key.facingRect
            let rose = key.code == 51 || key.code == 36 || key.code == 60 || key.column == 0 && key.row == 0 ||
                       key.row == 4 && key.column >= 7
            let top = r.insetBy(dx:0.2,dy:0.6).offsetBy(dx:0,dy:-0.55)
            shape(rounded(r.offsetBy(dx:0,dy:0.45),2.1),0xC7B2BC,0x82616E,0.95)
            shape(rounded(top,2),rose ? palette.accent : 0xFFFFFD,0x98747F,0.8)
            let label = labels[key.row][key.column]
            if label.isEmpty { continue }
            group {
                let line = CTLineCreateWithAttributedString(NSAttributedString(string:label,attributes:[
                    NSAttributedString.Key(kCTFontAttributeName as String):font,
                    NSAttributedString.Key(kCTForegroundColorAttributeName as String):color(rose ? 0xFFFEFE : markColor)
                ]))
                let width = CGFloat(CTLineGetTypographicBounds(line,nil,nil,nil))
                let scale = min(1,(top.width-2)/max(1,width))
                g.translateBy(x:top.midX,y:top.midY)
                g.scaleBy(x:-scale,y:scale)
                g.textMatrix = .identity
                g.textPosition = CGPoint(x:-width/2,y:-3.15)
                CTLineDraw(line,g)
            }
        }
    }

    func deskHands(fur pawColor: Int, pawOffset: CGPoint = .zero) {
        let dx = p.mouse.x*14, dy = p.mouse.y*8
        let mouseX = 91 + dx, mouseY = 238 + dy + p.click*2.2
        group {
            g.translateBy(x:mouseX,y:mouseY); g.rotate(by:0.14+p.mouse.x*0.12)
            let shell = oval(0,0,15.8,11.6)
            shape(shell,0xFFFEFE,ink,3.1)
            clip(shell) {
                if p.left > 0 { g.setAlpha(p.left); box(-16,0,16,13,0,0xFFA3B7) }
                if p.right > 0 { g.setAlpha(p.right); box(0,0,16,13,0,0xFFB9A9) }
            }
            stroke(Line(-15,-1).q(-6,-2,0,3).q(7,-3,15,0),ink,2.25)
            stroke(Line(0,3).l(-1,11),ink,2.2)
        }

        let wrist = CGPoint(x:mouseX+6+(p.right-p.left)*2, y:mouseY-17+p.click*4+p.roll*sin(p.time*31)*2)
        let arm = Line(121+3*p.gaze.x,191+p.breath*0.7+p.sleep*4).q(107+dx*0.6,202+dy*0.45,wrist.x,wrist.y)
        stroke(arm,ink,27.8); stroke(arm,pawColor,18.6)
        if p.click > 0.05 {
            group {
                g.setAlpha(p.click)
                pastelShine(mouseX+(p.left > p.right ? -24 : 24),mouseY+3,8.6,0xFFF7A3,0xCF7792)
            }
        }
        if p.roll > 0.01 {
            group {
                g.setAlpha(p.roll)
                for n in 0...1 {
                    let y = mouseY + 8*CGFloat(n) + 2.8*sin(p.time*26)
                    stroke(Line(mouseX-30,y).l(mouseX-25,y-4).l(mouseX-20,y),palette.dark,2.8)
                }
            }
        }

        if let index = p.keyIndex {
            let key = KeyCap.all[index].facingRect
            shape(rounded(key.insetBy(dx:-1,dy:0),2),0xFFE89A,palette.dark,1.9)
        }
        let x = p.facingKey.x + pawOffset.x * (1-p.tap)
        let y = p.facingKey.y - p.tap*9 + pawOffset.y * (1-p.tap)
        let lean = min(1,max(0,(y-189)/22))
        let shoulder = CGPoint(x:309 + p.gaze.x*2 - max(0,301-x)*0.22, y:194+p.breath+3*p.sleep)
        let bend = CGPoint(x:shoulder.x+1 - max(0,shoulder.x-x)*0.21, y:(shoulder.y+y)/2+lean*11)
        // At rest the raised paw peeks over the rear rim. Once extended, the
        // forearm clears the rim and the fingertip lands on the chosen key.
        group {
            let drop = 145 * lean
            let mask = Line(0,0).l(420,0)
            if character == .hachiware {
                mask.l(420,195+drop).l(0,195+drop).z()
            } else {
                mask.l(407,255+drop).c(408,217+drop,326,189+drop,207,189+drop).l(0,189+drop).z()
            }
            clip(mask.path) {
                let reach = Line(shoulder.x+3*(1-lean),shoulder.y+10*(1-lean)).q(bend.x,bend.y,x,y)
                stroke(reach,ink,28.1); stroke(reach,pawColor,18.9)
            }
        }
        if p.tap > 0.03 {
            group {
                g.setAlpha(p.tap)
                for side: CGFloat in [-1,1] {
                    let mark = Line(x+side*17,y+6).l(x+side*23,y+1)
                    stroke(mark,ink,4.2); stroke(mark,0xFFDF74,2.1)
                }
                pastelShine(x-12,y+18,5.9,0xFFFF9E,palette.dark)
            }
        }
    }
}
