import SwiftUI

struct TerminalView: View {
    @Binding var completed: Bool
    @State private var fs = TerminalFileSystem()
    @State private var input = ""
    @State private var output = "STARK RECOVERY SYSTEM\n"

    var body: some View {
        VStack(alignment: .leading) {
            ScrollView {
                Text(output)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack {
                Text("\(fs.currentPath) $")

                TextField("", text: $input)
                    .textFieldStyle(.plain)
                    .onSubmit { runCommand() }
            }
        }
        .padding()
        .font(.system(size: 14, design: .monospaced))
        .foregroundColor(.green)
        .background(Color.black)
    }

    func runCommand() {
        if input == "clear" {
            output = ""
        } else {
            output += "\n\(fs.currentPath) $ \(input)\n"
            output += fs.execute(input) + "\n"
        }
        if fs.unlocked && fs.currentPath == fs.targetPath && input == "cat transmission.enc" {
            completed = true
        }
        input = ""
    }
}
