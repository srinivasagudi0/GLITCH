import SwiftUI

struct MemoryView: View {
    @Binding var identified: Bool
    @State private var index = 0
    @State private var running = false
    @State private var selected: [String] = []
    @State private var message = "Restore the correct sequence."

    let correctOrder = [
        "boot", "Reactor", "Identity", "Transmission"
    ]

    @State private var fragments = [
        "TRANSFORM", "BOOT", "IDENTITY", "REACTOR" 
    ]

    let logs = [
        "Initializing memory reconstruction...",
        "Recovering damaged records...",
        "Analyzing reactor signatures...",
        "Identity confirmed: T.S",
        "Warning: Owner location unknown.",
        "Last transmission recovered.",
        "Stark Industies acess authorized."
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Memory Reconstruction")
                .font(.title2)
            
            Divider()

            if !identified && !running {
                Text("CORRUPTED MEMORY BLOCKS")
                    .foregroundColor(.gray)

                Text("Hint: Star the system, restore power, verify the owner, then resttore communication.")
                    .foregroundColor(.gray)
                    .font(.system(.body, design: .monospaced))
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ]) {
                    ForEach(fragments, id: \.self) { fragment in 
                        Button(fragment) {
                            selected.append(fragment)
                        }
                        .disabled(selected.contains(fragment))
                    }
                }
                Divider()

                ForEach(0..<4, id: \.self) { i in 
                    Text(i < selected.count ? selected[i] : "[EMPTY BLOCK]")
                        .frame(maxWidth: .infinity)
                        .padding(5)
                        .border(Color.green.opacity(0.4))
                }

                Text(message)

                Button("Reset Sequence") {
                    selected.removeAll()
                    message = "Restore the correct sequence."
                }
            }
            


            ForEach(0..<index, id: \.self) { i in 
                Text("> " + logs[i])
            }

            Spacer()

            ProgressView(
                value: Double(index),
                total: Double(logs.count)
            )
            .tint(.green)

            Button(identified ? "Access Authorized" : "Verify Sequence") {
                validateSequence()
            }
            .disabled(running || identified || selected.count != 4)
            
        }
        .padding(25)
        .foregroundColor(.green)
        .font(.system(.body, design: .monospaced))
        .task {
            if identified {
                index = logs.count
            }
        }
    }

    func reconstruct() {
        running = true

        Task {
            for i in 1...logs.count {
                try? await Task.sleep(for: .milliseconds(650))

                withAnimation {
                    index = i
                }
            }
            identified = true
            running = false
        }
    }

    func validateSequence() {
        if selected == correctOrder {
            message = "Sequence Verified."
            reconstruct()
        } else {
            message = "Incorrect sequence. Please try again."
            selected.removeAll()
            fragments.shuffle()
        }
    }
    
}