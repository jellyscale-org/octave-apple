import Contract
import Foundation
import Testing

// The success examples of the operations a client signs in and browses with,
// read from the pinned contract where it is.

struct AnswerExample: Sendable, CustomTestStringConvertible {
    let name: String
    let body: Data
    let model: any (Decodable & Sendable).Type

    var testDescription: String { "contract.json: \(name)" }
}

private let answers: [(operation: String, status: String, model: any (Decodable & Sendable).Type)] = [
    ("startTvSignIn", "201", TvSignIn.self),
    ("finishTvSignIn", "201", Device.self),
    ("finishTvSignIn", "202", TvSignInWaiting.self),
    ("listContinueWatching", "200", ContinueWatching.self),
    ("listFilms", "200", FilmList.self),
    ("listFilmLetters", "200", LetterList.self),
    ("listShows", "200", ShowList.self),
    ("listShowLetters", "200", LetterList.self),
    ("searchTitles", "200", SearchResults.self),
    ("getTitle", "200", TitleDetails.self),
]

private func responses(of operation: String) throws -> [String: Any] {
    let paths = try jsonObject(at: "spec/contract/contract.json")["paths"] as? [String: [String: [String: Any]]]
    let operations = (paths ?? [:]).values.flatMap(\.values)
    guard let found = operations.first(where: { $0["operationId"] as? String == operation }),
          let responses = found["responses"] as? [String: Any]
    else { throw MissingOrEmptySection(file: "contract.json", section: operation) }
    return responses
}

// An answer has one example, or several by name.
private func examples(of operation: String, status: String) throws -> [(name: String, body: Any)] {
    let response = try responses(of: operation)[status] as? [String: Any]
    let content = (response?["content"] as? [String: [String: Any]])?["application/json"]
    if let example = content?["example"] {
        return [("\(operation) \(status) example", example)]
    }
    guard let named = content?["examples"] as? [String: [String: Any]], !named.isEmpty else {
        throw MissingOrEmptySection(file: "contract.json", section: "\(operation) \(status) examples")
    }
    return try named.sorted { $0.key < $1.key }.map { name, example in
        ("\(operation) \(status) \(name)", try #require(example["value"], "\(operation) \(status) \(name)"))
    }
}

func answerExamples() throws -> [AnswerExample] {
    try answers.flatMap { answer in
        try examples(of: answer.operation, status: answer.status).map { example in
            AnswerExample(name: example.name, body: try jsonData(example.body), model: answer.model)
        }
    }
}

// The first example of an answer, for tests that change it.
func exampleObject(of operation: String, status: String = "200") throws -> [String: Any] {
    let example = try #require(try examples(of: operation, status: status).first)
    return try #require(example.body as? [String: Any], "\(example.name): not an object")
}

// A success status no model is listed for would otherwise go unread.
@Test(arguments: Set(answers.map(\.operation)).sorted())
func modelsEverySuccessStatus(operation: String) throws {
    let pinned = try responses(of: operation).keys.filter { $0.hasPrefix("2") }.sorted()
    let modeled = answers.filter { $0.operation == operation }.map(\.status).sorted()
    #expect(pinned == modeled, "contract.json: \(operation)")
}

// Where a decoded model disagrees with the JSON it came from. An optional field read
// under a misspelled name is nil without an error, so decoding alone proves little.
// Returns field paths only, so a failure never prints a value.
private func differences(between model: Any, and json: Any?, at path: String) -> [String] {
    func unless(_ agrees: Bool) -> [String] { agrees ? [] : [path] }

    switch model {
    case let credential as Credential: return unless(credential.secret == json as? String)
    case let date as Date: return unless(date == (json as? String).flatMap { try? Date.ISO8601FormatStyle().parse($0) })
    // The kind picks the case; the fields are in the same object.
    case let title as TitleDetails:
        return differences(between: Mirror(reflecting: title).children.first?.value as Any, and: json, at: path)
    case let text as String: return unless(text == json as? String)
    case let flag as Bool: return unless(flag == json as? Bool)
    case let number as Int: return unless(number == json as? Int)
    case let number as Double: return unless(number == json as? Double)
    default: break
    }

    let mirror = Mirror(reflecting: model)
    if mirror.displayStyle == .optional {
        guard let wrapped = mirror.children.first?.value else { return unless(json == nil || json is NSNull) }
        return differences(between: wrapped, and: json, at: path)
    }
    if mirror.displayStyle == .collection {
        guard let items = json as? [Any], items.count == mirror.children.count else { return [path] }
        return zip(mirror.children, items).enumerated().flatMap { index, pair in
            differences(between: pair.0.value, and: pair.1, at: "\(path)[\(index)]")
        }
    }
    guard let object = json as? [String: Any], !mirror.children.isEmpty else { return [path] }
    return mirror.children.flatMap { child in
        let field = child.label ?? ""
        return differences(between: child.value, and: object[field], at: "\(path).\(field)")
    }
}

@Test(arguments: try answerExamples())
func readsEveryAnswerExample(example: AnswerExample) throws {
    let answer = try JSONDecoder().decode(example.model, from: example.body)
    let json = try JSONSerialization.jsonObject(with: example.body)
    #expect(differences(between: answer, and: json, at: "answer") == [], "\(example.testDescription)")
}

// Fields of the examples an answer may leave out: the contract does not require them,
// or, for film, show and episode, an entry may be of another kind.
private let mayBeAbsent: Set<String> = [
    "atmos", "cast", "derived", "derivedFrom", "description", "device", "director", "episode",
    "film", "genres", "original", "originalSource", "profile", "rating", "reason", "show",
    "still", "studio",
]

// Every copy of the value with one field removed, at any depth, with that field's path.
private func removals(from json: Any, at path: String) -> [(path: String, field: String, body: Any)] {
    if let items = json as? [Any] {
        return items.enumerated().flatMap { index, item in
            removals(from: item, at: "\(path)[\(index)]").map { removal in
                var changed = items
                changed[index] = removal.body
                return (removal.path, removal.field, changed as Any)
            }
        }
    }
    guard let object = json as? [String: Any] else { return [] }
    return object.flatMap { field, value in
        let here = "\(path).\(field)"
        let removed = (path: here, field: field, body: object.filter { $0.key != field } as Any)
        // A signed-in device is not read, so nothing inside it is needed.
        if field == "device" { return [removed] }
        return [removed] + removals(from: value, at: here).map { removal in
            var changed = object
            changed[field] = removal.body
            return (removal.path, removal.field, changed as Any)
        }
    }
}

@Test(arguments: try answerExamples())
func needsEveryRequiredField(example: AnswerExample) throws {
    let json = try JSONSerialization.jsonObject(with: example.body)
    let wrong = removals(from: json, at: "answer").filter { removal in
        let decoded = try? JSONDecoder().decode(example.model, from: jsonData(removal.body))
        return (decoded != nil) != mayBeAbsent.contains(removal.field)
    }
    #expect(wrong.map(\.path).sorted() == [], "\(example.testDescription)")
}
