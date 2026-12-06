import SwiftUI

struct StarkView: View {
    @Binding var completed: Bool
    @State private var scanning = false
    @State private var progress = 0
    @State private var started = false
    @State private var reachedExit = false
    @State private var debugPassword = ""
    @State private var showDebug = false


    let logs = [
        "JARVIS: Welcome to Stark Industries.",
        "JARVIS: Mr. Stark has gone missing.",
        "Acessing satellite network...",
        "Matching reactor energy signature...",
        "Signal detected.",
        "Location: Gulmira, Afghanistan.",
        "JARVIS: We found him."
    ]

    var body: some View {
        VStack {
            if started && !reachedExit {
                
                #if DEBUG
                Button("Bypass Drone") {
                    showDebug = true
                }
                .alert("Debug Acess", isPresented: $showDebug) {
                    SecureField("Enter Password", text: $debugPassword)
                    Button("Submit") {
                        if debugPassword == "STARK3000" {
                            reachedExit = true
                        }
                        debugPassword = ""
                    }
                    Button("Cancel", role: .cancel) {
                        debugPassword = ""
                    }
                }
                #endif
                DroneView(reachedExit: $reachedExit)
            } else {
            Text("Stark Industries")
                .font(.system(size: 30, weight: .light))
                .tracking(5)
            Text("J.A.R.V.I.S - ONLINE")
                .font(.caption)

            Divider()

            ForEach(0..<progress, id: \.self) { i in
                Text("> " + logs[i])
            }

            Spacer()

            ProgressView(
                value: Double(progress),
                total: Double(logs.count)
            ).tint(.cyan)

            if completed {
                Text("Mission Complete")
                    .font(.title)
                    .foregroundColor(.green)
                
                Text("TONY STARK LOCATED")
            } else {
               Button("Deploy Drone") {
                    started = true
                }
                .disabled(scanning)
               }
            }
        }
        .padding(25)
        .foregroundColor(.green)
        .font(.system(.body, design: .monospaced))
        .task {
            if completed {
                progress = logs.count
            }
        }

        
    }
    func scan() {
        scanning = true

        Task {
            for i in 1...logs.count {
                try? await Task.sleep(for: .seconds(1))
                withAnimation {
                    progress = i
                }
            }
            withAnimation {
                completed = true
                scanning = false
            }
        }
    }
}