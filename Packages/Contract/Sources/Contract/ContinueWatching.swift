// What this person can carry on with.
public struct ContinueWatching: Decodable, Sendable {
    // A film, or a show and the episode to play. An entry of a later kind has neither.
    public struct Entry: Decodable, Sendable {
        public let positionMs: Int
        public let lengthMs: Int?
        public let film: Film?
        public let show: Show?
        public let episode: Episode?

        public init(from decoder: any Decoder) throws {
            let body = try decoder.container(keyedBy: WireKey.self)
            positionMs = try body.decode(Int.self, forKey: body.key("positionMs"))
            lengthMs = try body.decode(Int?.self, forKey: body.key("lengthMs"))
            film = try body.decodeIfPresent(Film.self, forKey: body.key("film"))
            show = try body.decodeIfPresent(Show.self, forKey: body.key("show"))
            episode = try body.decodeIfPresent(Episode.self, forKey: body.key("episode"))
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
