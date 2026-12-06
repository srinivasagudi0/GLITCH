import SwiftUI
import Combine

struct DroneView: View {
    @Binding var reachedExit: Bool
    @State private var maze = Maze()
    @State private var player = Point(x: 1, y: 1)
    @State private var enemies: [Point] = []
    @State private var lives = 3
    @State private var shield = 0
    @State private var moves = 0
    @FocusState private var focused: Bool
    let timer = Timer.publish(every: 0.65, on: .main, in: .common).autoconnect()


    var body: some View {
        VStack(spacing: 8) {
            Text("REMOTE DRONE CONTROL")
                .font(.title2)
            Text("Integrity: \(lives)/3 Moves: \(moves)")
            Text("Find the yellow uplink. Aviod red patrols.")
                .font(.caption)
        Canvas { context, size in 
            let w = size.width / CGFloat(maze.width)
            let h = size.height / CGFloat(maze.height)
            for y in 0..<maze.height {
                for x in 0..<maze.width {
                    let p = Point(x: x, y: y)
                    let rect = CGRect(x: CGFloat(x)*w,
                        y: CGFloat(y)*h,
                        width: w-1, height: h-1)
                    context.fill(Path(rect), with: .color(color(p)))
                }
            }
        }
        .frame(width: 620, height: 300)
        Text(lives == 0 ? "SIGNAL LOST" : 
            "WASD / arrows | CLick to Focus"
        )
        if lives == 0 {
            Button("Reconnect") { reset(newMaze: true) }
        }
    }
    .padding(12)
    .foregroundStyle(.green)
    .font(.system(.body, design: .monospaced))
    .focusable()
    .focused($focused)
    .focusEffectDisabled()
    .onAppear { reset (newMaze: false); focused = true }
    .onTapGesture{ focused = true }
    .onKeyPress(.upArrow) { move(0,-1); return .handled }
    .onKeyPress(.downArrow) { move(0,1); return .handled }
    .onKeyPress(.leftArrow ) { move(-1, 0); return .handled }
    .onKeyPress(.rightArrow) { move(1,0); return .handled }
    .onKeyPress(characters: CharacterSet(charactersIn: "wasd")) { key in
    switch key.characters {
        case "w": move(0, -1)
        case "s": move(0, 1)
        case "a": move(-1, 0)
        case "d": move(1, 0)
        default: return .ignored
    }
    return .handled
    }
        
    .onReceive(timer) { _ in tick() }
    }

    func color(_ p: Point) -> Color {
        if p == player { return shield > 0 ? .cyan : .green }
        guard p.distance(player) <= 4 else { return .black }
        if enemies.contains(p) { return .red }
        if p == maze.exit { return .yellow }
        .onKeyPress(characters: CharacterSet(charactersIn: "wasd")) { key in
    switch key.characters {
    case "w": move(0, -1)
    case "s": move(0, 1)
    case "a": move(-1, 0)
    case "d": move(1, 0)
    default: return .ignored
    }
    return .handled
}
    }

    func reset(newMaze: Bool)  {
        if newMaze { maze = Maze() }
        player = maze.start
        lives = 3; moves = 0; shield = 4
        enemies = Array(maze.open.filter {
            $0.distance(maze.start) > 8 && $0 != maze.exit
        }.shuffled().prefix(2))
        focused = true
    }

    // used Ai to code the below one.
    func move(_ dx: Int, _ dy: Int) {
        guard lives > 0 && !reachedExit else { return }
        let next = player.step(dx, dy)
        guard maze.open.contains(next) else { return }
        player = next
        moves += 1
        hit()
        if lives > 0 && player == maze.exit {
            reachedExit = true
        }
    }

    func tick() {
        guard lives > 0 && !reachedExit else { return }
        if shield > 0 { shield -= 1 }
        enemies: enemies.map { enemy in 
            let options = maze.neighbors(enemy).filter {
                $0 != maze.start && $0 != maze.exit
            }
            return options.randomElement() ?? enemy
        }
        hit()
    }

    func hit() {
        guard shield == 0, enemies.contains(player) else { return }
        lives -= 1
        player = maze.start
        shield = 4
    }
}
