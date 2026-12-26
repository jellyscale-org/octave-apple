import Contract
import Foundation
import Testing

// What the browsing models do with answers the examples do not show.

private let film = #"{"id":"f","name":"n","label":null,"year":null,"poster":null,"widePicture":null}"#

private func version(_ fields: String) -> String {
    #"{"id":"v","state":"ready","lengthMs":1,"picture":null,"tracks":[],"chapters":[]\#(fields)}"#
}

private func filmDetails(versions: String = "[]", extra: String = "") -> String {
    #"{"kind":"film","id":"f","name":"n","label":null,"year":null,"poster":null,"widePicture":null,"ready":true,"versions":\#(versions)\#(extra)}"#
}

private func decode<Answer: Decodable>(_ type: Answer.Type, _ body: String) throws -> Answer {
    try JSONDecoder().decode(type, from: Data(body.utf8))
}

private func filmVersion(_ body: String) throws -> Version {
    guard case .film(let details) = try decode(TitleDetails.self, filmDetails(versions: "[\(body)]")) else {
        throw MissingOrEmptySection(file: "test body", section: "film")
    }
    return try #require(details.versions.first)
}

struct BadAnswer: Sendable, CustomTestStringConvertible {
    let name: String
    let model: any (Decodable & Sendable).Type
    let body: String

    var testDescription: String { name }
}

private let badAnswers: [BadAnswer] = [
    .init(name: "not an object", model: FilmList.self, body: "[]"),
    .init(name: "another server's page", model: FilmList.self, body: #"{"error":"not found"}"#),
    .init(name: "a null list", model: FilmList.self, body: #"{"films":null,"next":null}"#),
    .init(name: "a null in a list", model: FilmList.self, body: #"{"films":[null],"next":null}"#),
    .init(name: "a null name", model: FilmList.self, body: #"{"films":[\#(film.replacing(#""n""#, with: "null"))],"next":null}"#),
    .init(name: "a numeric id", model: FilmList.self, body: #"{"films":[\#(film.replacing(#""f""#, with: "7"))],"next":null}"#),
    .init(name: "a numeric cursor", model: ShowList.self, body: #"{"shows":[],"next":7}"#),
    .init(name: "a list that is an object", model: LetterList.self, body: #"{"letters":{}}"#),
    .init(name: "a fraction of a millisecond", model: ContinueWatching.self, body: #"{"entries":[{"positionMs":1.5,"lengthMs":null}],"next":null}"#),
    .init(name: "a position past 64 bits", model: ContinueWatching.self, body: #"{"entries":[{"positionMs":9223372036854775808,"lengthMs":null}],"next":null}"#),
    .init(name: "a rating no number holds", model: TitleDetails.self, body: filmDetails(extra: #","rating":1e400"#)),
    .init(name: "a rating as text", model: TitleDetails.self, body: filmDetails(extra: #","rating":"7.8""#)),
    .init(name: "a genre that is not text", model: TitleDetails.self, body: filmDetails(extra: #","genres":["Drama",1]"#)),
    .init(name: "a kind that is not text", model: TitleDetails.self, body: #"{"kind":1}"#),
    .init(name: "no kind", model: TitleDetails.self, body: "{}"),
    .init(name: "a readiness as a number", model: TitleDetails.self, body: filmDetails().replacing("true", with: "1")),
    .init(name: "one field twice in different capitals", model: FilmList.self, body: #"{"films":[],"Films":[],"next":null}"#),
    .init(name: "one nested field twice in different capitals", model: SearchResults.self, body: #"{"entries":[{"film":\#(film),"Film":\#(film)}],"next":null}"#),
    .init(name: "a two-word field twice in different capitals", model: ContinueWatching.self, body: #"{"entries":[{"positionMs":0,"positionms":1,"lengthMs":null}],"next":null}"#),
    .init(name: "the kind twice in different capitals", model: TitleDetails.self, body: filmDetails(extra: #","Kind":"show""#)),
    .init(name: "the credential twice in different capitals", model: Device.self, body: #"{"credential":"a","Credential":"b"}"#),
]

@Test(arguments: badAnswers)
func rejectsAnAnswer(answer: BadAnswer) {
    #expect(throws: DecodingError.self, "\(answer.name)") {
        try JSONDecoder().decode(answer.model, from: Data(answer.body.utf8))
    }
}

@Test func readsEmptyLists() throws {
    #expect(try decode(ContinueWatching.self, #"{"entries":[],"next":null}"#).entries.isEmpty)
    #expect(try decode(SearchResults.self, #"{"entries":[],"next":null}"#).entries.isEmpty)
    #expect(try decode(FilmList.self, #"{"films":[],"next":null}"#).films.isEmpty)
    #expect(try decode(ShowList.self, #"{"shows":[],"next":null}"#).shows.isEmpty)
    #expect(try decode(LetterList.self, #"{"letters":[]}"#).letters.isEmpty)
    #expect(try filmVersion(version("")).tracks?.isEmpty == true)
}

@Test func readsFieldNamesInAnyCapitalsAndIgnoresUnknownOnes() throws {
    let list = try decode(
        FilmList.self,
        #"{"FILMS":[{"ID":"f","Name":"N","label":null,"YEAR":1961,"poster":null,"WidePicture":{"LINK":"/w","Width":2,"height":1,"lettering":true},"later":1,"Later":2}],"Next":"c","later":{}}"#
    )
    let film = try #require(list.films.first)

    #expect(film.name == "N")
    #expect(film.year == 1961)
    #expect(film.widePicture?.link == "/w")
    #expect(list.next == "c")
}

@Test func carriesATitleKindItDoesNotKnow() throws {
    guard case .other(let kind) = try decode(TitleDetails.self, #"{"kind":"collection","id":"c"}"#) else {
        Issue.record("an unknown kind was not carried")
        return
    }
    #expect(kind == "collection")
}

// One entry of a later kind must not blank the whole screen.
@Test func keepsAListWithAnEntryOfALaterKind() throws {
    let search = try decode(SearchResults.self, #"{"entries":[{"collection":{"id":"c"}},{"film":\#(film)}],"next":null}"#)
    let watching = try decode(ContinueWatching.self, #"{"entries":[{"positionMs":0,"lengthMs":null,"collection":{}}],"next":null}"#)

    #expect(search.entries.map(\.film?.id) == [nil, "f"])
    #expect(watching.entries.count == 1)
    #expect(watching.entries.first?.film == nil)
}

@Test func carriesValuesItDoesNotKnow() throws {
    let track = #"{"id":"t","kind":"later","codec":"later","language":null,"title":null,"channels":null,"text":false,"image":false,"beside":false,"default":false,"forced":false,"hearingImpaired":false,"audioDescription":false,"commentary":false}"#
    let read = try filmVersion(#"{"id":"v","state":"later","reason":"later","lengthMs":null,"picture":{"codec":"later","width":1,"height":1,"hdr":"later"},"tracks":[\#(track)],"chapters":null}"#)

    #expect(read.state == "later")
    #expect(read.reason == "later")
    #expect(read.picture?.hdr == "later")
    #expect(read.tracks?.first?.kind == "later")
}

@Test func readsTheLargestNumbers() throws {
    let watching = try decode(
        ContinueWatching.self,
        #"{"entries":[{"positionMs":9223372036854775807,"lengthMs":9223372036854775807}],"next":null}"#
    )

    #expect(watching.entries.first?.positionMs == Int.max)
    #expect(watching.entries.first?.lengthMs == Int.max)
}

private func waiting(until text: String) throws -> TvSignInWaiting {
    try decode(TvSignInWaiting.self, #"{"expiresAt":"\#(text)","pollAfter":5}"#)
}

// Every way RFC 3339 writes 2026-12-04 18:12:00 UTC, and the fraction each adds.
private let instants: [(text: String, after: Double)] = [
    ("2026-12-04T18:12:00Z", 0),
    ("2026-12-04t18:12:00z", 0),
    ("2026-12-04T18:12:00.5Z", 0.5),
    ("2026-12-04T18:12:00.123456789Z", 0.123456789),
    ("2026-12-04T18:12:00+00:00", 0),
    ("2026-12-04T18:12:00-00:00", 0),
    ("2026-12-04T20:12:00+02:00", 0),
    ("2026-12-04T10:12:00.25-08:00", 0.25),
    ("2026-12-04T23:57:00+05:45", 0),
    // A leap second counts as the second after it.
    ("2026-12-04T18:11:60Z", 0),
]

@Test(arguments: instants)
func readsADateTime(text: String, after: Double) throws {
    let expiresAt = try waiting(until: text).expiresAt.timeIntervalSince1970
    #expect(abs(expiresAt - (1_796_407_920 + after)) < 0.001, "\(text)")
}

@Test(arguments: [
    "", "2026-12-04", "2026-12-04T18:12:00", "2026-12-04T18:12Z", "2026-12-04 18:12:00Z",
    "2026-12-04T18:12:00+0200", "2026-12-04T18:12:00.Z", "2026-12-04T18:12:00Zjunk",
    " 2026-12-04T18:12:00Z", "2026-13-04T18:12:00Z", "1796407920",
])
func rejectsWhatIsNotADateTime(text: String) {
    #expect(throws: DecodingError.self, "\(text)") { try waiting(until: text) }
}

@Test func rejectsADateSentAsANumber() {
    #expect(throws: DecodingError.self) {
        try decode(TvSignInWaiting.self, #"{"expiresAt":1796407920,"pollAfter":5}"#)
    }
}
