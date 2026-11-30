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
        "# ########## #",
        "#       #     #",
        "# ##### # #####",
        "# #     #     #",
        "# # ######### #",
        "#           #E#",
        "###############"
    ]
}

