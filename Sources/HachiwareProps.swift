import CoreGraphics

extension PetArt {
    func hachiwareAccessories() {
        hachiwareFork()

        // Gathered mouth of the sack, with the lower folds behind the desk.
        let sack = Line(53,205).c(54,193,62,186,70,180)
            .c(60,176,63,169,70,166).q(75,162,79,166)
            .q(85,162,90,167).c(95,161,104,165,106,170)
            .q(108,175,102,179).c(118,182,126,193,129,206).z()
        paint(sack,0x748967,ink,3.5)
        stroke(Line(76.5,181).q(79,178,82.4,180.1).q(85,181,87,180),ink,2.7)
        dot(94,181.2,1.9,1.45,ink)
        stroke(Line(98.4,188).q(105,188.4,101.6,195.3),ink,1.9)

        hachiwareGuitar()
    }

    private func hachiwareFork() {
        let blue = 0x7BBDF0
        let steel = 0x25232C
        let shaft = Line(55.5,162).l(70,203)
        stroke(shaft,steel,13.9)
        stroke(shaft,blue,7.7)

        let teeth = [
            Line(16,130).l(16.5,139).l(23.5,138).l(19,145.4)
                .l(26,145.5).l(20.5,153.3).l(28,153.6).l(26.4,162).l(38,162),
            Line(15.5,129.5).l(30.3,131.5).l(27.6,137).l(37.2,138.2)
                .l(33.1,144.7).l(43,146.3).l(39.8,154.4),
            Line(68.2,106).l(54.5,117).l(60.5,121.5).l(52.1,127.2)
                .l(58.7,131.6).l(52.8,138.3).l(59.8,142.5).l(54.5,148.5).l(62,151.2),
            Line(68.8,111).l(75,118.6).l(68.2,122.3).l(76.2,128.6)
                .l(69.4,132.6).l(75.2,139.3).l(67.4,141.7).l(71.7,148.4).l(64.7,149.4)
        ]
        for tooth in teeth { paint(tooth,0xD6EFF2,steel,3) }
        let fork = Line(13.4,128.8).c(24,126,34,141.5,40.5,152.3)
            .c(47.4,163.3,58.6,156.2,58.4,141.5)
            .c(58,122,57.8,110.6,73.2,102.4)
            .c(64.7,113.5,70,133.5,67.5,150.6)
            .c(65.7,172,47.8,176.1,34.6,161.4)
            .c(26.9,153.1,26,141.7,13.4,128.8).z()
        paint(fork,blue,steel,3.8)
    }

    private func hachiwareGuitar() {
        // Six short tuning pegs project beyond the headstock.
        for peg in [
            Line(358.5,104.6).l(354,102),
            Line(355.2,110.5).l(351,108.4),
            Line(353.2,117.4).l(349,115.8),
            Line(379.6,108.7).l(384.5,110.6),
            Line(376.8,115.3).l(381.8,118.1),
            Line(374.9,123.3).l(378.6,125.1)
        ] { stroke(peg,ink,2.3) }

        let guitar = Line(318,207).c(315,183,324,166,344,159.7)
            .l(357.4,129.6).c(355,125.4,351.3,122.6,352.3,117.6)
            .l(358,102.5).q(358.9,97.1,367.1,98.8)
            .c(375.6,100.2,382.8,103.3,380.2,109.2)
            .l(374.8,123.9).c(373.5,128.3,368.8,127.7,367.5,131.5)
            .l(360.9,161.7).c(377.1,170.4,379.7,193.2,368,207.9).z()
        paint(guitar,0xE2A059,ink,2.7)
        stroke(Line(365.6,108).l(362.9,117.7),ink,2.6)
        stroke(Line(372,110.5).l(369,118.6),ink,2.6)
        stroke(Line(347,164.6).l(335,205),ink,2.5)
        stroke(Line(353.1,166.1).l(341,205),ink,2.5)
        stroke(Line(359,168.4).l(347.5,205),ink,2.5)

        let ribbon = 0x76ADD8
        let leftTail = Line(357.8,139).q(347,148,341.4,159.9)
            .l(348.2,162.1).q(351,150,359.8,140).z()
        let rightTail = Line(360.8,140.5).q(362,150.2,361.1,162.6)
            .l(369.8,163.9).q(367.7,149,363.5,140.8).z()
        paint(leftTail,ribbon,ink,2.2)
        paint(rightTail,ribbon,ink,2.2)
        let leftLoop = Line(359.1,137).c(353.5,135.3,346.3,128.9,344.8,134.4)
            .c(343.2,140,341.5,144.7,347.2,143.2).l(358.2,140.4).z()
        let rightLoop = Line(362.4,137.2).q(378.5,136.2,377.8,143.7)
            .c(377.9,149.6,376,153.2,372.1,149.4).l(362.4,141.9).z()
        paint(leftLoop,ribbon,ink,2.2)
        paint(rightLoop,ribbon,ink,2.2)
        paint(Line(356.3,136.2).q(361.8,134.2,364.1,137.9)
            .l(362.7,142.7).q(359.7,143.3,355.5,140.9).z(),ribbon,ink,2.1)
    }

    func hachiwareCamera() {
        // The sloping top and narrow right edge give the compact camera depth.
        let shell = Line(33.1,267).q(35.8,260.1,41.8,260.9)
            .l(94.6,262.1).l(95.9,294.8).q(94.3,299,90.9,301.5)
            .l(35.9,301.5).q(32.9,301.5,33,298.6).z()
        paint(shell,0x544D4D)
        clip(shell.path) {
            paint(Line(91.3,267.8).l(95,261).l(98,295).l(91.1,302).z(),0x372B2C,ink,2)
            paint(Line(31,267).l(91.4,268).l(91.3,277).l(31,275.6).z(),0xFFFFFF,ink,1.9)
            paint(Line(31,267).l(39,258.8).l(97,261.1).l(91.4,268).z(),0xD5CECE,ink,1.9)
        }
        stroke(shell,ink,3.1)
        box(43.4,255.5,12,9,2.2,0xFFFFFF,ink,2.1)
        box(50.8,257,3.3,6,0.6,0xE1DDDD)
        box(73.1,270.1,5.9,2.5,1,0xAFA8A8,ink,1.1)
        stroke(Line(45.2,280.8).l(44.8,296),ink,1.9)
        dot(69,289,10.5,9.9,0xFFFFFF,ink,1.7)
        dot(69,289,6.3,5.9,0x5B5154)
    }
}
