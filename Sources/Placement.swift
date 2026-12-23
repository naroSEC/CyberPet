import CoreGraphics

/// AppKit screen coordinates, with the origin at the bottom left.
enum Placement {
    static func clamped(_ origin: CGPoint, size: CGSize, in frame: CGRect,
                        margin: CGFloat = 6) -> CGPoint {
        func fit(_ value: CGFloat, _ start: CGFloat, _ space: CGFloat) -> CGFloat {
            // Center a large pet if there isn't enough room for both margins.
            guard space > 2 * margin else { return start + space / 2 }
            return min(max(value, start + margin), start + space - margin)
        }
        return CGPoint(x: fit(origin.x, frame.minX, frame.width - size.width),
                       y: fit(origin.y, frame.minY, frame.height - size.height))
    }

    static func home(size: CGSize, in frame: CGRect) -> CGPoint {
        clamped(CGPoint(x: frame.maxX, y: frame.minY), size: size, in: frame, margin: 22)
    }

    /// Pass the last target, before smoothing, to keep the pet on the same side
    /// of the pointer until the available gap drops below 12 points.
    static func follow(pointer: CGPoint, size: CGSize, in frame: CGRect,
                       previous: CGPoint?) -> CGPoint {
        let gap: CGFloat = 22
        let x = pointer.x - size.width / 2
        let y = pointer.y - size.height * 0.6
        let targets = [
            CGPoint(x: pointer.x + gap, y: y),
            CGPoint(x: pointer.x - size.width - gap, y: y),
            CGPoint(x: x, y: pointer.y - size.height - gap),
            CGPoint(x: x, y: pointer.y + gap)
        ].map { clamped($0, size: size, in: frame) }

        func clearance(_ p: CGPoint) -> CGFloat {
            max(p.x - pointer.x, pointer.x - p.x - size.width,
                p.y - pointer.y, pointer.y - p.y - size.height)
        }
        let best = targets.map(clearance).max() ?? gap
        if let previous, best >= 12 {
            func distance(_ p: CGPoint) -> CGFloat {
                hypot(p.x - previous.x, p.y - previous.y)
            }
            let safe = targets.filter { clearance($0) >= 12 }
            if let nearest = safe.min(by: { distance($0) < distance($1) }) {
                return nearest
            }
        }
        return targets.first { clearance($0) >= min(gap, best) } ?? targets[0]
    }
}
