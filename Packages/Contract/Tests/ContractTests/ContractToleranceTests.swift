import Contract
import Foundation
import Testing

// Runs spec/cases/contract-tolerance.json against the contract models.

private let vectorFile = "contract-tolerance.json"

struct ToleranceCase: Sendable, CustomTestStringConvertible {
    let name: String
    let body: Data
    let expected: [String: String]
    let operations: [String]

    var testDescription: String { "\(vectorFile): \(name)" }
}

private func vectors() throws -> [String: Any] {
    try jsonObject(at: "spec/cases/\(vectorFile)")
}

// An empty or missing section must fail: with no arguments a test passes.
private func cases(_ section: String) throws -> [ToleranceCase] {
    let entries = try #require(vectors()[section] as? [[String: Any]], "\(vectorFile): no \(section)")
    try #require(!entries.isEmpty, "\(vectorFile): \(section) is empty")
    return try entries.map { entry in
        ToleranceCase(
            name: try #require(entry["name"] as? String),
            body: try jsonData(try #require(entry["body"])),
            expected: entry.compactMapValues { $0 as? String },
            operations: entry["operations"] as? [String] ?? []
        )
    }
}

@Test func everySectionOfTheVectorFileRuns() throws {
    let sections = ["$description", "identities", "refusals", "rejectedIdentities", "rejectedRefusals"]
    #expect(try vectors().keys.sorted() == sections, "\(vectorFile): a section has no test")
}

@Test(arguments: try cases("identities"))
func readsAnIdentity(vector: ToleranceCase) throws {
    let identity = try JSONDecoder().decode(Identity.self, from: vector.body)
    let version = try #require(identity.versions.first, "\(vector.testDescription)")
    #expect(identity.release == vector.expected["release"], "\(vector.testDescription)")
    #expect(version.version == vector.expected["version"], "\(vector.testDescription)")
    #expect(version.operations == vector.operations, "\(vector.testDescription)")
}

@Test(arguments: try cases("refusals"))
func readsARefusal(vector: ToleranceCase) throws {
    let refusal = try JSONDecoder().decode(Refusal.self, from: vector.body)
    #expect(refusal.reason == vector.expected["reason"], "\(vector.testDescription)")
    #expect(refusal.action == vector.expected["action"], "\(vector.testDescription)")
}

@Test(arguments: try cases("rejectedIdentities"))
func rejectsAnIdentity(vector: ToleranceCase) {
    #expect(throws: DecodingError.self, "\(vector.testDescription)") {
        try JSONDecoder().decode(Identity.self, from: vector.body)
    }
}

@Test(arguments: try cases("rejectedRefusals"))
func rejectsARefusal(vector: ToleranceCase) {
    #expect(throws: DecodingError.self, "\(vector.testDescription)") {
        try JSONDecoder().decode(Refusal.self, from: vector.body)
    }
}
