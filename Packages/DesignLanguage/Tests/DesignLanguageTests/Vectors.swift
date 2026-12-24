import Foundation

// The tests read spec/cases where it is, so it is never copied into a package.
private let repositoryRoot = (1...5).reduce(URL(fileURLWithPath: #filePath)) { url, _ in url.deletingLastPathComponent() }

struct UnreadableVectors: Error {
    let file: String
    let cause: any Error
}

// Thrown as a value, so the output names both: an arguments loader drops a #require comment.
struct EmptySection: Error {
    let file: String
    let section: String
}

func vectors<File: Decodable>(_ type: File.Type, from name: String) throws -> File {
    do {
        let file = repositoryRoot.appending(path: "spec/cases/\(name)")
        return try JSONDecoder().decode(type, from: Data(contentsOf: file))
    } catch {
        throw UnreadableVectors(file: name, cause: error)
    }
}

private struct SectionName: CodingKey {
    let stringValue: String
    var intValue: Int? { nil }

    init?(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { nil }
}

private struct Sections: Decodable {
    let names: [String]

    init(from decoder: any Decoder) throws {
        names = try decoder.container(keyedBy: SectionName.self).allKeys.map(\.stringValue).sorted()
    }
}

func sectionNames(of name: String) throws -> [String] {
    try vectors(Sections.self, from: name).names
}
