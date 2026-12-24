import Foundation
import Testing

struct UnreadableFile: Error {
    let path: String
    let cause: any Error
}

// Thrown as a value, so the output names both: an arguments loader drops a #require comment.
struct MissingOrEmptySection: Error {
    let file: String
    let section: String
}

// The tests read spec/ where it is, so it is never copied into a package.
private let repositoryRoot = (1...5).reduce(URL(fileURLWithPath: #filePath)) { url, _ in url.deletingLastPathComponent() }

func jsonObject(at path: String) throws -> [String: Any] {
    do {
        let data = try Data(contentsOf: repositoryRoot.appending(path: path))
        return try #require(JSONSerialization.jsonObject(with: data) as? [String: Any], "\(path): not an object")
    } catch {
        throw UnreadableFile(path: path, cause: error)
    }
}

func jsonData(_ object: Any) throws -> Data {
    try JSONSerialization.data(withJSONObject: object, options: [.fragmentsAllowed])
}
