@testable import Contract
import Foundation
import Testing

// No field read today has a k in its name, so this asks for one that does.
private struct KindBody: Decodable {
    let kind: String?

    init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        kind = try body.decodeIfPresent(String.self, forKey: body.key("kind"))
    }
}

// The Kelvin sign, U+212A, lowercases to an ASCII k without being a capital of it.
@Test func matchesFieldNamesByASCIICapitalsOnly() throws {
    let capitals = try JSONDecoder().decode(KindBody.self, from: Data(#"{"KIND": "sent"}"#.utf8))
    let kelvin = try JSONDecoder().decode(KindBody.self, from: Data(#"{"\u212Aind": "sent"}"#.utf8))

    #expect(capitals.kind == "sent")
    #expect(kelvin.kind == nil)
}
