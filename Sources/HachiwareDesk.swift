import CoreGraphics

extension PetArt {
    func hachiwareDesk() {
        let front = Line(16,298).l(402,298).l(402,324)
            .q(402,328,398,328).l(20,328).q(16,328,16,324).z()
        paint(front,palette.base,ink,4.6)
        let top = Line(16.6,295.5).l(51.4,205.3).q(55,197,63,197)
            .l(357,197).q(367,197,370,205.8).l(402,295.4)
            .q(403,307.5,392.4,307.5).l(26,307.5).q(14.5,307.5,16.6,295.5).z()
        paint(top,palette.top,ink,4.9)
        dot(94.8,240.5,44.5,28.2,palette.light,palette.edge,2)
        group {
            g.translateBy(x: 7, y: 1)
            facingKeyboard()
        }

        // A torn strip of tape bends over the lip of the worn writing desk.
        let tape = Line(257.5,298).l(265.7,300.5).l(264.7,294)
            .l(276,296.5).l(279.6,291).l(285.8,296).l(291.7,291.5)
            .l(301,307.5).l(295,319.6).l(290.7,325.8).l(285.8,321.4)
            .l(276.5,325.2).l(275.5,320.8).l(265.6,326).l(261.7,318.3)
            .l(255,320.6).l(261.2,309).z()
        paint(tape,0xEAE6E0)
        clip(tape.path) { box(251,307.5,55,21,0,0xABA598) }
        stroke(tape,ink,2.6)
        stroke(Line(254,307.5).l(303,307.5),ink,4.6)
        stroke(Line(359,213).l(361,219),ink,2.1)
        for mark in [
            Line(65,318).l(63.5,322),Line(71.6,318).l(71,320),Line(78.8,317).l(78.5,322),
            Line(356,293).l(354.3,298),Line(363,295).l(362,297.5),Line(379,297).l(379.5,299.2)
        ] { stroke(mark,ink,1.9) }
    }
}
