import CoreGraphics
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

    func chiCandy() {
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
    }
}
