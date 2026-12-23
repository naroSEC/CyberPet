import CoreGraphics

@main
enum PlacementTests {
    static func main() {
        let screen = CGRect(x: -1440, y: -280, width: 1440, height: 900)
        let pet = CGSize(width: 250, height: 200)
        precondition(Placement.home(size: pet, in: screen) == CGPoint(x: -272, y: -258))
        let far = CGPoint(x: -3000, y: 2000)
        precondition(Placement.clamped(far, size: pet, in: screen) == CGPoint(x: -1434, y: 414))
        let compact = CGRect(x: 0, y: 0, width: 254, height: 190)
        precondition(Placement.clamped(far, size: pet, in: compact) == CGPoint(x: 2, y: -5))

        // The 22 pt preferred gap may shrink before the pet changes sides.
        var last: CGPoint?
        for x in [-300, -275, -278, -269, -275, -280] {
            let cursor = CGPoint(x: x, y: 150)
            let target = Placement.follow(pointer: cursor, size: pet, in: screen, previous: last)
            precondition(target.x >= cursor.x + 12)
            last = target
        }
        for x in [-267, -269, -275, -280] {
            let cursor = CGPoint(x: x, y: 150)
            let target = Placement.follow(pointer: cursor, size: pet, in: screen, previous: last)
            precondition(target.x < cursor.x)
            last = target
        }

        let narrow = CGRect(x: 0, y: 0, width: 300, height: 800)
        let center = CGPoint(x: 150, y: 400)
        let below = Placement.follow(pointer: center, size: pet, in: narrow, previous: nil)
        precondition(below.y + pet.height == center.y - 22)

        // Test following through all four display edges, including menu bar
        // and Dock coordinates just outside the visible frame.
        for x in stride(from: screen.minX - 20, through: screen.maxX + 20, by: 10) {
            for y in stride(from: screen.minY - 20, through: screen.maxY + 20, by: 10) {
                let cursor = CGPoint(x: x, y: y)
                let target = Placement.follow(pointer: cursor, size: pet, in: screen, previous: last)
                let rect = CGRect(origin: target, size: pet)
                precondition(screen.insetBy(dx: 6, dy: 6).contains(rect))
                precondition(!rect.insetBy(dx: -11, dy: -11).contains(cursor))
                last = target
            }
        }
        print("Placement tests passed")
    }
}
