// What a query finds, best match first.
public struct SearchResults: Decodable, Sendable {
    // A film or a show. An entry of a later kind has neither.
    public struct Entry: Decodable, Sendable {
        public let film: Film?
        public let show: Show?

        public init(from decoder: any Decoder) throws {
            let body = try decoder.container(keyedBy: WireKey.self)
            film = try body.decodeIfPresent(Film.self, forKey: body.key("film"))
            show = try body.decodeIfPresent(Show.self, forKey: body.key("show"))
        }
    }

    public let entries: [Entry]
    public let next: String?

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        entries = try body.decode([Entry].self, forKey: body.key("entries"))
        next = try body.decode(String?.self, forKey: body.key("next"))
    }
}
