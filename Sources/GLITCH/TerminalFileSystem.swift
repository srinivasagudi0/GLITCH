import Foundation

struct VirtualDirectory {
    var name: String
    var parent: String?
    var children: [String] = []
    var files: [String: String] = [:]
}