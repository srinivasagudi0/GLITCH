import Foundation

struct Point: Hashable {
    let x: Int
    let y: Int

    func step(_ dx: Int, _ dy: Int) -> Point {
        Point(x: x + dx, y: y + dy)
    }

    func distance(_ other: Point) -> Int {
        abs(x - other.x) + abs(y - other.y)
    }
}

struct Maze {
    let width = 31
    let height = 21

    let start = Point(x: 1, y: 1)
    let exit = Point(x: 29, y: 19)

    var open: Set<Point> = []

    let directions = [
        (0, -1),
        (0, 1),
        (-1, 0),
        (1, 0)
    ]

    init() {
        open.insert(start)

        var stack = [start]

        while let current = stack.last {
            let options = directions.map {
                current.step($0.0 * 2, $0.1 * 2)
            }.filter {
                $0.x > 0 &&
                $0.y > 0 &&
                $0.x < width - 1 &&
                $0.y < height - 1 &&
                !open.contains($0)
            }

            if let next = options.randomElement() {
                let middle = Point(
                    x: (current.x + next.x) / 2,
                    y: (current.y + next.y) / 2
                )

                open.insert(middle)
                open.insert(next)
                stack.append(next)
            } else {
                stack.removeLast()
            }
        }
    }

    func neighbors(_ p: Point) -> [Point] {
        directions.map {
            p.step($0.0, $0.1)
        }
        .filter {
            open.contains($0)
        }
    }
}