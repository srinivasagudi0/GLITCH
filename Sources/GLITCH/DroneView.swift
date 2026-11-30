import SwiftUI


struct DroneView: View {
    @Binding var reachedExit: Bool
    @State private var playerX = 1
    @State private var playerY = 1


     let maze = [
        "###############",
        "#P#       #   #",
        "# # ##### # # #",
        "#   #   #   # #",
        "##### # ##### #",
        "#     #       #",
        "# ########### #",
        "#       #     #",
        "# ##### # #####",
        "# #     #     #",
        "# # ######### #",
        "#           #E#",
        "###############"
    ]//wall = #, p = drone, e = exit


    var body: some View {
        VStack(spacing:12) {
            Text("REMOTE DRONE CONTROL")
                .font(.title2)
            Text("Navigate to the exit.")

            VStack(spacing: 1) {
                ForEach(0..<maze.count, id: \.self) { y in
                    HStack(spacing: 1) {
                        ForEach(0..<maze[y].count, id: \.self) { x in 
                            Rectangle()
                                .fill(cellColor(x: x, y: y))
                                .frame(width: 20, height: 20)
                        }
                    }
                }
            }
            Text("W A S D / Arrow Keys")
                .foregroundColor(.gray)
        }
        .padding(15)
        .foregroundColor(.green)
        .font((.system(.body, design: .monospaced)))
    }
}