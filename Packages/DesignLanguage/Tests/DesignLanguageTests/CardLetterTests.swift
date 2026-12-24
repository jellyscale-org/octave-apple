import DesignLanguage
import Foundation
import Testing

// Runs spec/cases/card-letters.json.

struct Card: Decodable, Sendable, CustomTestStringConvertible {
    let name: String
    let expected: String

    var testDescription: String { "card-letters.json: \(name.debugDescription)" }
}

private struct CardVectors: Decodable {
    let cards: [Card]
}

// An empty list must fail: with no arguments a test passes.
private func cards() throws -> [Card] {
    let cards = try vectors(CardVectors.self, from: "card-letters.json").cards
    guard !cards.isEmpty else { throw EmptySection(file: "card-letters.json", section: "cards") }
    return cards
}

@Test func everySectionOfTheCardVectorsRuns() throws {
    #expect(try sectionNames(of: "card-letters.json") == ["cards"], "card-letters.json: a section has no test")
}

@Test(arguments: try cards())
func showsTheCardLetter(card: Card) {
    // Code points, not ==, which would let a composed accent pass for a decomposed one.
    let shown = Array(cardLetter(of: card.name).unicodeScalars)
    #expect(shown == Array(card.expected.unicodeScalars), "\(card.testDescription)")
}
