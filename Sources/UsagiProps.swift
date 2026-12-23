import CoreGraphics

extension PetArt {
    // Everything in this layer tucks behind the head and rear edge of the desk.
    func usagiAccessories() {
        let staff = Line(29,117).c(28,113,39,109,44,111)
            .q(45,111.5,46,115).l(72,216).l(55,220).z()
        paint(staff,0xF6D46E)
        clip(staff.path) {
            paint(Line(25,108).l(48,105).l(56,153).q(49,146,37,155).z(),0xFFFFFF)
            stroke(Line(37,155).q(47,147.5,56,153),ink,2.8)
        }
        stroke(staff,ink,4.4)

        let bun = Line(65,214).c(51,193,62,177,79,168)
            .c(91,160,102,157,112,164).l(130,191).l(103,219).z()
        fade(bun.path,0xFBD795,0xFFE7AE)
        let filling = Line(61.5,187).c(66,176,81,166,91,164)
            .c(97,169,84,176,80,181).q(76,183,74,186)
            .q(72,186,70,188).q(65,192,61.5,187).z()
        paint(filling,0xEF6148,ink,2.5)
        stroke(Line(66,198).c(73,196,73,192,79,188)
            .c(87,182,94,177,97,167),ink,2.7)
        stroke(bun,ink,4.3)

        let snack = Line(342,204).c(347,193,355,182,367,182.3)
            .c(385,182,380,195,388,202.5).c(396,209,396,220,390,227.5)
            .l(346,224).z()
        paint(snack,0xEFBB89)
        clip(snack.path) {
            dot(367,192,8.1,5.6,0xFBDAAD)
            let toast = Line(352,217).c(359,202,378,198,384,222).l(384,230).l(353,230).z()
            fade(toast.path,0xF1B67B,0xF79F4D)
            stroke(Line(375,185).c(383,189,379,198,385,203)
                .q(393,209,391,217),0xFFF0C5,5.5)
        }
        stroke(snack,ink,4.3)

        let soda = Line(319,210).q(317,194,327.5,180)
            .c(326,174,327,166,329,158).c(330,152,338,153,339,144)
            .l(352,147).c(351,154,358,154,355.5,166.5)
            .q(354,176,348,182).q(349,198,345,216).z()
        paint(soda,0x403537,ink,4.2)
        let label = Line(329.5,157).q(340,156,355.6,164)
            .q(355,172,351,179.6).q(338,174,327,174).q(326,167,329.5,157).z()
        paint(label,0xC02A2A,ink,3.1)
        let cap = Line(338,141).c(338.5,136,351,138,354.5,141.5)
            .q(356,144,352.5,150).q(346,148,339,147).q(337,145,338,141).z()
        paint(cap,0xFFFFFF,ink,4)
    }

    func usagiCard() {
        group {
            // A tiny laminated license lying in perspective, with a stamp and ID photo.
            g.concatenate(CGAffineTransform(a:1,b:-0.25,c:0.46,d:1,tx:355,ty:234.5))
            let printColor = 0x806F52
            box(0,1.2,29,35.4,3.2,0xAF875E,ink,1.65)
            box(0,0,29,35.4,3.2,0xEEE4B2,0x836545,1.1)
            shape(rounded(CGRect(x:2.4,y:2.3,width:24.2,height:30),1.7),nil,0xA99974,0.75)
            stroke(Line(14.1,3).l(14.1,19),0xA99974,0.75)
            stroke(Line(6.5,6.5).l(10.7,6.4).l(7.5,10).l(11,10.2),printColor,1.25)
            stroke(Line(6.6,13).l(11.3,13).l(8.8,16.5).l(6.5,15),printColor,1.15)
            stroke(Line(5.8,18).l(10.6,18),printColor,1.2)
            stroke(Line(17,5.7).l(21.5,5.7),printColor,1.3)
            stroke(Line(17,9.2).l(19.5,9.2),printColor,1.15)
            stroke(Line(17,12.4).l(21,12.4),printColor,1.1)
            stroke(Line(17,15.5).l(19.5,15.5),printColor,1.1)
            dot(24.7,15.2,1.2,2.5,printColor)
            dot(7.2,25.3,4.6,3.3,0xD0BD88,printColor,1.05)
            stroke(Line(4.8,25).q(6,27,9.5,24.3),printColor,1.15)
            box(12.5,19.5,12.8,10.9,1.8,0xBCE7F5,printColor,1)
            let portrait = Line(14.3,26.6).q(14,24.5,16.7,23.9)
                .c(15,20.1,18.7,19.6,18.2,23.5).l(19.5,23.5)
                .c(19.4,19.4,23,19.8,21,24.1).c(25.9,26.6,21.6,30.3,18.3,29.4)
                .q(14.5,29.4,14.3,26.6).z()
            paint(portrait,0xFFF5D5,printColor,0.8)
            dot(17,26,0.7,0.7,ink)
            dot(20.8,26,0.7,0.7,ink)
            stroke(Line(18.1,27.4).q(19,28.2,19.7,27.4),ink,0.65)
        }
    }

    func usagiStar() {
        let star = Line(38,276).c(43,268,54,258,60.6,258.4)
            .c(66.2,258.4,68,271,69.5,280)
            .c(79,281.5,91.5,293.5,92.4,299.5)
            .c(92.5,303.7,83.5,309.1,77.6,311.2)
            .c(78.4,321.7,73.5,335.8,67,335.8)
            .c(61,335.5,52,329.2,47.8,322)
            .c(42,328.1,31.5,332.8,25.7,330.4)
            .c(20.2,328,21.9,315.5,25.8,305.5)
            .c(20,302.3,12.8,296.6,13.5,290.2)
            .c(14.5,283.6,27.3,275.8,38,276).z()
        paint(star,0xFFE887,ink,4.9)
        dot(42.3,291.8,2.45,2.85,ink)
        dot(59.5,294.6,2.35,3,ink)
    }
}
