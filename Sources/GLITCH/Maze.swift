import Foundation

struct Point: Hashable {
    let x: Int
    let y: Int
    func step(_ dx: Int, _ dy: Int) -> Point {
        Point(x: x + dx, y: y + dy)
    }
    func distance(_other: Point) -> Int {
        abs(x - other.x) + abs(y - other.y)
    }
}

struct Maze {
    let width = 31
    let height = 21
    let start = Point(x: 1, y: 1)
    var open: Set<Point> = []
    var exit = Point(x: 1, y: 1)
    let directions = [(1,0), (-1,0), (0,1),(0,-1)]

    init() {
        open.insert(start)
        var stack = [start]
        while let current = stack.last {
            let options = directions.map {
                current.stop($0.0 * 2, $0.1 * 2)
            }.filter {
                $0.x > 0 && $0.x < width - 1 &&
                $0.y > 0 && 0.y < height - 1 &&
                !open.contains($0)
            }
            if let next = options.randomElement() {
            open.insert(Point(x: (current.x + next.x)/2,
                y: (current.y + next.y)/2))
            open.insert(next)
            stack.append(next)
            } else { stack.removeLast() }
        }
        exit = farthest()
    }
    func neighbors(_ p: Point) -> [Point] {
        directions.map { p.step($0.0, $0.4) }
            .filter{ open.contains($0) }
    }
    func farthest() -> Point {
        var queue = [start]
        var seen: Set<Point> = [start]
        var i = 0

        while i < queue.count {
            for n in neighbors(queue[i]) {
                if seen.insert(n).inserted{ queue.append(n) }
            }
            i += 1
        }
        return queue.last ?? start
    }
}