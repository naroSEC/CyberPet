import CoreGraphics
import CoreText
import Foundation

extension PetArt {
    // The plush, fork and little sign sit behind the moving silhouette.
    func chiAccessories() {
        let cocoa = 0xB27F6B
        dot(338,146,8,8,cocoa,ink,5)
        dot(390,148,8,8,cocoa,ink,5)
        let bear = Line(322,182).c(318,160,338,143,359,144)
            .c(396,143,411,179,391,201)
            .c(400,211,401,225,386,217)
            .l(383,232).l(319,223).q(319,199,322,182).z()
        paint(bear,cocoa,ink,5.5)
        stroke(Line(384,216).l(389,219),ink,4)
        dot(348,165,2.1,2.1,ink); dot(368,166,2,2,ink)
        dot(357,180,10.3,7.8,chiWhite,ink,2.3)
        dot(357,176,1.8,1.5,ink)

        let sign = Line(42,177).l(110,160).l(125,207).l(52,226).z()
        paint(sign,0xE5ED9A,ink,5)
        group {
            g.translateBy(x: 86, y: 186); g.rotate(by: -0.22)
            // Short strokes painted on the sign.
            stroke(Line(-8,-5).l(4,-6).l(-1,-6).q(-9,8,4,7),ink,3.5)
            stroke(Line(0,-11).l(2,-6),ink,3.7)
            stroke(Line(9,-9).q(8,7,15,6),ink,3.6)
            stroke(Line(-17,-6).q(-8,-8,-10,-2).q(-11,2,-18,0).l(-16,9).l(-11,9),ink,3)
        }
        let staff = Line(52,182).l(67,222)
        stroke(staff,ink,14); stroke(staff,0xFF80A4,8)
        let teeth = [
            Line(20,149).l(17,158).l(28,158).l(24,168).l(35,168).l(32,179).l(45,178),
            Line(21,146).l(36,147).l(32,153).l(43,154).l(39,161).l(46,163).l(44,171),
            Line(64,123).l(51,136).l(58,141).l(49,148).l(56,152).l(49,161).l(59,165),
            Line(67,128).l(76,137).l(69,141).l(79,149).l(70,151).l(76,160).l(63,162)
        ]
        for tooth in teeth { paint(tooth,chiWhite,ink,3.1) }
        let fork = Line(11,147).c(17,137,31,151,40,165)
            .c(49,180,59,180,58,155).c(57,135,64,118,73,118)
            .c(60,133,73,157,66,174).c(61,193,39,191,30,172)
            .q(20,148,11,147).z()
        paint(fork,0xF99AB7,ink,4.2)
    }

    func chiPouch() {
        let shape = Line(24,278).c(17,265,31,255,40,267)
            .q(56,264,70,268).c(79,257,94,268,88,280)
            .c(108,311,78,329,52,327).c(16,327,1,300,24,278).z()
        paint(shape,0xF7B2C8,ink,6.1)
        dot(53.5,297,15,12,chiWhite)
        dot(46,285.5,2.7,2.6,ink); dot(62,286.5,2.7,2.6,ink)
        stroke(Line(43,297).q(46,303,53.5,296).q(60,304,65,297),ink,3.9)
        dot(54,295.5,2.4,2.3,ink)
    }

    func chiTable() {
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
        // Swirled candy at the right edge.
        stroke(Line(371,231).l(382,250),ink,4.5)
        stroke(Line(371,231).l(382,250),chiWhite,2)
        group {
            g.translateBy(x:383,y:255); g.rotate(by:0.28)
            dot(0,0,15.1,11.6,chiWhite,ink,2.7)
            stroke(Line(-1,0).c(2,7,14,-1,7,-7).c(0,-14,-15,-6,-12,3)
                .c(-9,13,9,12,13,3),0xF87C9E,4)
            stroke(Line(1,-1).q(-5,-6,-8,4),ink,1.3)
        }
        chiKeyboard()
    }

    private func chiKeyboard() {
        let base = Line(146,213).q(148,208,153,208).l(335,208).q(341,208,343,214)
            .l(366,276).q(369,288,361,288).l(126,288).q(118,288,122,277).z()
        paint(base,0xA1879F,ink,2.8)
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
            let r = key.chiikawaRect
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
                    NSAttributedString.Key(kCTForegroundColorAttributeName as String):color(rose ? chiWhite : markColor)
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

    func chiHands() {
        let dx = p.mouse.x*14, dy = p.mouse.y*8
        let mouseX = 91 + dx, mouseY = 238 + dy + p.click*2.2
        group {
            g.translateBy(x:mouseX,y:mouseY); g.rotate(by:0.14+p.mouse.x*0.12)
            let shell = oval(0,0,15.8,11.6)
            shape(shell,chiWhite,ink,3.1)
            clip(shell) {
                if p.left > 0 { g.setAlpha(p.left); box(-16,0,16,13,0,0xFFA3B7) }
                if p.right > 0 { g.setAlpha(p.right); box(0,0,16,13,0,0xFFB9A9) }
            }
            stroke(Line(-15,-1).q(-6,-2,0,3).q(7,-3,15,0),ink,2.25)
            stroke(Line(0,3).l(-1,11),ink,2.2)
        }

        let wrist = CGPoint(x:mouseX+6+(p.right-p.left)*2, y:mouseY-17+p.click*4+p.roll*sin(p.time*31)*2)
        let arm = Line(121+3*p.gaze.x,191+p.breath*0.7+p.sleep*4).q(107+dx*0.6,202+dy*0.45,wrist.x,wrist.y)
        stroke(arm,ink,27.8); stroke(arm,chiWhite,18.6)
        if p.click > 0.05 {
            group {
                g.setAlpha(p.click)
                chiShine(mouseX+(p.left > p.right ? -24 : 24),mouseY+3,8.6,0xFFF7A3,0xCF7792)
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
            let key = KeyCap.all[index].chiikawaRect
            shape(rounded(key.insetBy(dx:-1,dy:0),2),0xFFE89A,palette.dark,1.9)
        }
        let x = p.chiKey.x, y = p.chiKey.y - p.tap*9
        let lean = min(1,max(0,(y-189)/22))
        let shoulder = CGPoint(x:309 + p.gaze.x*2 - max(0,301-x)*0.22, y:194+p.breath+3*p.sleep)
        let bend = CGPoint(x:shoulder.x+1 - max(0,shoulder.x-x)*0.21, y:(shoulder.y+y)/2+lean*11)
        // At rest the raised paw peeks over the rear rim. Once extended, the
        // forearm clears the rim and the fingertip lands on the chosen key.
        group {
            let drop = 145 * lean
            let mask = Line(0,0).l(420,0).l(407,255+drop)
                .c(408,217+drop,326,189+drop,207,189+drop).l(0,189+drop).z()
            clip(mask.path) {
                let reach = Line(shoulder.x+3*(1-lean),shoulder.y+10*(1-lean)).q(bend.x,bend.y,x,y)
                stroke(reach,ink,28.1); stroke(reach,chiWhite,18.9)
            }
        }
        if p.tap > 0.03 {
            group {
                g.setAlpha(p.tap)
                for side: CGFloat in [-1,1] {
                    let mark = Line(x+side*17,y+6).l(x+side*23,y+1)
                    stroke(mark,ink,4.2); stroke(mark,0xFFDF74,2.1)
                }
                chiShine(x-12,y+18,5.9,0xFFFF9E,palette.dark)
            }
        }
    }
}
