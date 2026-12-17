import Foundation

struct VirtualDirectory {
    var name: String
    var parent: String?
    var children: [String] = []
    var files: [String: String] = [:]
}

struct TerminalFileSystem {
    var directories: [String: VirtualDirectory] = [:]
    var currentPath = "/"
    var targetPath = "/"
    var securityCode = ""
    var unlocked = false

    init() {
        generate()
    }

    mutating func generate() {
        directories.removeAll()
        currentPath = "/"

        directories["/"] = VirtualDirectory(
            name: "/",
            parent: nil
        )

        let names = [
            "system", "archive", "network", "security", "backup", "reactor", "transmission", "satellite", "data", "memory", "access", "protocol"
        ]

        for i in 1...180 {
            let parent = directories.keys.randomElement()!
            let name = "\(names.randomElement()!)-\(i)"
            let path = parent == "/"
                ? "/\(name)"
                : "\(parent)/\(name)"

            directories[path] = VirtualDirectory(
                name: name,
                parent: parent
            )
            directories[parent]?.children.append(name)
        }

                let candidates = directories.keys.filter {
            $0.split(separator: "/").count >= 4
        }

        let parent = candidates.randomElement()
            ?? "/"
        targetPath = parent == "/"
            ? "/.Location"
            : "\(parent)/.Location"
        directories[targetPath] = VirtualDirectory(
            name: ".Location",
            parent: parent
        )

        directories[parent]?.children.append(".Location")

        securityCode = String(Int.random(in: 100000...999999))
        unlocked = false

        directories[targetPath]?.files["transmission.enc"] = "ENCRYPTED DATA: - ACCESS DENIED"
        directories[targetPath]?.files["readme.txt"] = "Authorization required. Recover all three security fragments."
        directories["/"]?.files["mission.txt"] = "Recover three security fragments. Follow the transmission trail."
        

        


        let fragments = Array(securityCode)
        let locations = Array(directories.keys.filter {
            $0 != "/" && $0 != targetPath
        }.shuffled().prefix(3))

        directories["/"]?.files["signal.log"] =
            "First signal detected at: \(locations[0])"
            
        for i in 0..<3 {
            let fragment = String(
                fragments[(i * 2)..<(i * 2 + 2)]
            )

            directories[locations[i]]?.files[
                "fragment_\(i + 1).key"
            ] = fragment
        }

        for path in directories.keys.shuffled().prefix(100) {
            directories[path]?.files["system.log"] = [
                "Satellite connection terminated.",
                "Invalid reactor signature detected.",
                "Transmission breached.",
                "Access denied",
                "No matching signal detected."
            ].randomElement()!
        } 
        for i in 0..<3 {
            let nextPath = i < 2
                ? locations[i + 1]
                : targetPath
            directories[locations[i]]?.files["trace.log"] =
                "Next transmission detected at: \(nextPath)"
        }
        }
        func resolvePath(_ input: String) -> String {
            let fullPath = input.hasPrefix("/")
                ? input
                : "\(currentPath)/\(input)"
            var components: [String] = []

        for part in fullPath.split(separator: "/") {
                if part == ".." {
                    if !components.isEmpty {
                        components.removeLast()
                    }
                } else if part != "." && !part.isEmpty {
                    components.append(String(part))
                }
            }
            return "/" + components.joined(separator: "/")
        }

        func listDirectory(showHidden: Bool) -> String {
            guard let directory = directories[currentPath] else {
                return "Directory not found."
            }
            let items = directory.children.map { $0 + "/" }
                + Array(directory.files.keys)
            
            return items.filter {
                showHidden || !$0.hasPrefix(".")
            }.sorted().joined(separator: "\n")
            
        }
        mutating func execute(_ input: String) -> String {
            let parts = input.split(separator: " ")
                .map(String.init)
            guard let command = parts.first else {
                return ""
            }

            switch command {
                case "ls":
                    return listDirectory(
                        showHidden: parts.contains("-a")
                    )
                case "cd":
                    return changeDirectory(
                        parts.count > 1 ? parts[1] : "/"
                    )
                case "pwd":
                    return currentPath
                case "cat":
                    guard parts.count > 1 else {
                        return "Usage: cat <filename>"
                    }                
                    return readFile(parts[1])
                case "whoami":
                    return "stark_recovery_agent"
                case "help":
                    return "Available commands: ls, ls -a, cd, pwd, cat, whoami, help, unlock, clear"
                case "unlock":
                    guard parts.count > 1 else {
                        return "Usage: unlock <code>"
                    }
                    return unlock(parts[1])
                case "clear":
                    return ""

                default:
                    return "Unknown command: \(command)"
            }
        } 

        mutating func changeDirectory(_ input: String) -> String {
            let path = resolvePath(input)
            guard directories[path] != nil else {
                return "Directory not found: \(path)"
            }
            currentPath = path
            return ""
        }

        mutating func unlock(_ code: String) -> String {
            guard currentPath == targetPath else {
                return "No security terminal detected."
            }
            guard code == securityCode else {
                return "ACESS DENIED."
            }

            unlocked = true
            directories[targetPath]?.files["transmission.enc"] =
                "TARGET IDENTIFIED: TONY STARK"

            return "ACCESS GRANTED."
        }
    
        func readFile(_ name: String) -> String {
            guard let content = directories[currentPath]?.files[name] else {
                return "File not found."
            }
            return content
        }

}
