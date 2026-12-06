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
            directories[parent]?.children.append(path)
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
    }
}