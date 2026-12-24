import Contract
import Foundation
import Testing

// Decodes each refusal reason's example and the identity example of the pinned contract.

struct Example: Sendable, CustomTestStringConvertible {
    let name: String
    let body: Data
    let reason: String
    let action: String

    var testDescription: String { "contract.json: \(name)" }
}

private func contract() throws -> [String: Any] {
    try jsonObject(at: "spec/contract/contract.json")
}

private func refusalExamples() throws -> [Example] {
    guard let reasons = try contract()["x-reasons"] as? [String: [String: Any]], !reasons.isEmpty else {
        throw MissingOrEmptySection(file: "contract.json", section: "x-reasons")
    }
    return try reasons.map { name, entry in
        let example = try #require(entry["example"] as? [String: String])
        return Example(
            name: name,
            body: try jsonData(example),
            reason: try #require(example["reason"]),
            action: try #require(example["action"])
        )
    }
}

@Test(arguments: try refusalExamples())
func readsEveryRefusalExample(example: Example) throws {
    let refusal = try JSONDecoder().decode(Refusal.self, from: example.body)
    #expect(refusal.reason == example.reason, "\(example.testDescription)")
    #expect(refusal.action == example.action, "\(example.testDescription)")
}

// A newly pinned action would otherwise be read as retry without anyone noticing.
@Test func knowsEveryActionOfThePinnedContract() throws {
    let actions = try #require(contract()["x-actions"] as? [String: Any])
    #expect(Refusal.knownActions == Set(actions.keys), "contract.json: x-actions")
}

@Test func readsTheIdentityExample() throws {
    let paths = try #require(contract()["paths"] as? [String: Any])
    let example = try ["/api", "get", "responses", "200", "content", "application/json", "example"]
        .reduce(paths as Any) { node, key in
            try #require((node as? [String: Any])?[key], "contract.json: identity has no \(key)")
        }
    let identity = try JSONDecoder().decode(Identity.self, from: jsonData(example))
    #expect(identity.versions.map(\.version) == ["v1"], "contract.json: identity")
}
