// One version of a film or an episode. Only a ready one has a length, picture, tracks and chapters.
public struct Version: Decodable, Sendable {
    public let id: String
    public let state: String
    public let reason: String?
    public let lengthMs: Int?
    public let picture: Picture?
    public let tracks: [Track]?
    public let chapters: [Chapter]?

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        id = try body.decode(String.self, forKey: body.key("id"))
        state = try body.decode(String.self, forKey: body.key("state"))
        reason = try body.decodeIfPresent(String.self, forKey: body.key("reason"))
        lengthMs = try body.decode(Int?.self, forKey: body.key("lengthMs"))
        picture = try body.decode(Picture?.self, forKey: body.key("picture"))
        tracks = try body.decode([Track]?.self, forKey: body.key("tracks"))
        chapters = try body.decode([Chapter]?.self, forKey: body.key("chapters"))
    }
}

public struct Picture: Decodable, Sendable {
    public let codec: String
    public let width: Int
    public let height: Int
    public let hdr: String

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        codec = try body.decode(String.self, forKey: body.key("codec"))
        width = try body.decode(Int.self, forKey: body.key("width"))
        height = try body.decode(Int.self, forKey: body.key("height"))
        hdr = try body.decode(String.self, forKey: body.key("hdr"))
    }
}

// An audio or subtitle track.
public struct Track: Decodable, Sendable {
    public let id: String
    public let kind: String
    public let codec: String
    public let language: String?
    public let title: String?
    public let channels: Int?
    public let text: Bool
    public let image: Bool
    public let beside: Bool
    public let `default`: Bool
    public let forced: Bool
    public let hearingImpaired: Bool
    public let audioDescription: Bool
    public let commentary: Bool

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        id = try body.decode(String.self, forKey: body.key("id"))
        kind = try body.decode(String.self, forKey: body.key("kind"))
        codec = try body.decode(String.self, forKey: body.key("codec"))
        language = try body.decode(String?.self, forKey: body.key("language"))
        title = try body.decode(String?.self, forKey: body.key("title"))
        channels = try body.decode(Int?.self, forKey: body.key("channels"))
        text = try body.decode(Bool.self, forKey: body.key("text"))
        image = try body.decode(Bool.self, forKey: body.key("image"))
        beside = try body.decode(Bool.self, forKey: body.key("beside"))
        `default` = try body.decode(Bool.self, forKey: body.key("default"))
        forced = try body.decode(Bool.self, forKey: body.key("forced"))
        hearingImpaired = try body.decode(Bool.self, forKey: body.key("hearingImpaired"))
        audioDescription = try body.decode(Bool.self, forKey: body.key("audioDescription"))
        commentary = try body.decode(Bool.self, forKey: body.key("commentary"))
    }
}

public struct Chapter: Decodable, Sendable {
    public let startMs: Int
    public let name: String?

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        startMs = try body.decode(Int.self, forKey: body.key("startMs"))
        name = try body.decode(String?.self, forKey: body.key("name"))
    }
}
