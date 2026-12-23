import CoreGraphics
import Foundation

// All motion is relative to the first wheel event, including short trackpad flicks.
struct GuitarStrum {
    var paw = CGPoint.zero
    var tilt: CGFloat = 0
    var vibration: CGFloat = 0
    var singing: CGFloat = 0

    init(_ pose: PetPose) {
        guard pose.strumming else { return }
        let t = pose.scrollAge
        let strength = pose.scrollReaction
        // Lift the paw, sweep across the strings, then arc back above them.
        let lift = ease(t / 0.17)
        let sweep = ease((t - 0.17) / 0.18)
        let back = ease((t - 0.39) / 0.36)
        paw.x = (19*lift + 39*sweep) * (1-back) * strength
        paw.y = ((-15*lift + 17*sweep) * (1-back) - 21*sin(.pi*back)) * strength

        let ring = max(0, t - 0.255)
        vibration = strength * 6 * sin(54*ring) * exp(-7*ring)
        tilt = strength * (0.115*sweep*(1-back) + 0.085*sin(22*ring)*exp(-5*ring))
        singing = strength * ease((t - 0.10) / 0.16) * ease((0.91 - t) / 0.24)
                       * (1-pose.sleep) * (1-pose.delight)
    }
}

extension PetArt {
    func drawGuitar(_ strum: GuitarStrum) {
        group {
            // Keep the foot of the guitar anchored just behind the desk.
            g.translateBy(x: 345, y: 196)
            g.rotate(by: strum.tilt)
            g.translateBy(x: -345, y: -196)
            sprite(.guitar, CGRect(x: 310, y: 91, width: 82, height: 126)) { $0.hachiwareGuitar() }
            let bend = strum.vibration
            stroke(Line(347,164.6).q(341+bend,184.8,335,205),ink,2.5)
            stroke(Line(353.1,166.1).q(347.05+bend,185.55,341,205),ink,2.5)
            stroke(Line(359,168.4).q(353.25+bend,186.7,347.5,205),ink,2.5)
        }
    }

    func drawMusicNotes() {
        // Stagger the notes so the tune rises from the headstock, clear of the ears.
        func rise(start: CGFloat, x: CGFloat, drift: CGFloat, height: CGFloat,
                  size: CGFloat, tint: Int, pair: Bool = false) {
            let t = (p.scrollAge - start) / (PetPose.strumDuration - start)
            guard t > 0, t < 1 else { return }
            let fade = ease(t / 0.12) * ease((1-t) / 0.24) * p.scrollReaction
            let s = size * (0.68 + 0.32 * ease(t / 0.16))
            group {
                g.setAlpha(fade)
                g.beginTransparencyLayer(auxiliaryInfo: nil)
                g.translateBy(x: x + drift*t + 4*sin(5*t), y: 85 - height*t)
                g.rotate(by: -0.15 + 0.28*sin(6*t + start*7))
                g.scaleBy(x: s, y: s)
                musicNote(tint, pair: pair)
                g.endTransparencyLayer()
            }
        }
        rise(start: 0.19, x: 360, drift: -20, height: 78, size: 1.06, tint: 0x7AC9FA, pair: true)
        rise(start: 0.31, x: 390, drift: 4, height: 68, size: 0.94, tint: 0xFFD866)
        rise(start: 0.55, x: 363, drift: 6, height: 37, size: 0.76, tint: 0xFFA5B9)
    }

    private func musicNote(_ tint: Int, pair: Bool) {
        // One continuous outline keeps the stems legible even at 168 points.
        let note = Line(-7,4).l(-7,-14)
        if pair {
            note.l(13,-18).l(13,6).c(12,14,-2,16,-1,8)
                .q(0,3,8,3).l(8,-10).l(-2,-8)
        } else {
            note.c(-3,-16,0,-10,5,-10).q(11,-10,9,-4)
                .q(4,-2,-2,-6)
        }
        note.l(-2,7).c(-2,16,-16,18,-16,10).q(-16,4,-7,4).z()
        paint(note,tint,ink,2.8)
        stroke(Line(-12.5,9.5).q(-11,7.6,-8.5,7.5),0xFFFFFF,1.8)
    }
}
