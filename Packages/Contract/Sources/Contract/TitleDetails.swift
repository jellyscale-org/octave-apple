// One title's page, shaped by its kind. A later kind is carried by name.
public enum TitleDetails: Decodable, Sendable {
    case film(FilmDetails)
    case show(ShowDetails)
    case season(SeasonDetails)
    case episode(EpisodeDetails)
    case other(kind: String)

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        let kind = try body.decode(String.self, forKey: body.key("kind"))
        switch kind {
        case "film": self = .film(try FilmDetails(from: decoder))
        case "show": self = .show(try ShowDetails(from: decoder))
        case "season": self = .season(try SeasonDetails(from: decoder))
        case "episode": self = .episode(try EpisodeDetails(from: decoder))
        default: self = .other(kind: kind)
        }
    }
}

public struct FilmDetails: Decodable, Sendable {
    public let id: String
    public let name: String
    public let label: String?
    public let year: Int?
    public let poster: String?
    public let widePicture: WidePicture?
    public let ready: Bool
    public let versions: [Version]
    public let description: String?
    public let director: String?
    public let genres: [String]?
    public let cast: [String]?
    public let rating: Double?
    public let studio: String?

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        id = try body.decode(String.self, forKey: body.key("id"))
        name = try body.decode(String.self, forKey: body.key("name"))
        label = try body.decode(String?.self, forKey: body.key("label"))
        year = try body.decode(Int?.self, forKey: body.key("year"))
        poster = try body.decode(String?.self, forKey: body.key("poster"))
        widePicture = try body.decode(WidePicture?.self, forKey: body.key("widePicture"))
        ready = try body.decode(Bool.self, forKey: body.key("ready"))
        versions = try body.decode([Version].self, forKey: body.key("versions"))
        description = try body.decodeIfPresent(String.self, forKey: body.key("description"))
        director = try body.decodeIfPresent(String.self, forKey: body.key("director"))
        genres = try body.decodeIfPresent([String].self, forKey: body.key("genres"))
        cast = try body.decodeIfPresent([String].self, forKey: body.key("cast"))
        rating = try body.decodeIfPresent(Double.self, forKey: body.key("rating"))
        studio = try body.decodeIfPresent(String.self, forKey: body.key("studio"))
    }
}

public struct ShowDetails: Decodable, Sendable {
    public let id: String
    public let name: String
    public let year: Int?
    public let poster: String?
    public let widePicture: WidePicture?
    public let seasons: [Season]

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        id = try body.decode(String.self, forKey: body.key("id"))
        name = try body.decode(String.self, forKey: body.key("name"))
        year = try body.decode(Int?.self, forKey: body.key("year"))
        poster = try body.decode(String?.self, forKey: body.key("poster"))
        widePicture = try body.decode(WidePicture?.self, forKey: body.key("widePicture"))
        seasons = try body.decode([Season].self, forKey: body.key("seasons"))
    }
}

// A season as its show lists it.
public struct Season: Decodable, Sendable {
    public let id: String
    public let number: Int
    public let specials: Bool
    public let name: String?
    public let episodes: [Episode]

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        id = try body.decode(String.self, forKey: body.key("id"))
        number = try body.decode(Int.self, forKey: body.key("number"))
        specials = try body.decode(Bool.self, forKey: body.key("specials"))
        name = try body.decode(String?.self, forKey: body.key("name"))
        episodes = try body.decode([Episode].self, forKey: body.key("episodes"))
    }
}

// A season asked for by its own id.
public struct SeasonDetails: Decodable, Sendable {
    public let id: String
    public let number: Int
    public let specials: Bool
    public let name: String?
    public let episodes: [Episode]
    public let showId: String
    public let showName: String

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        id = try body.decode(String.self, forKey: body.key("id"))
        number = try body.decode(Int.self, forKey: body.key("number"))
        specials = try body.decode(Bool.self, forKey: body.key("specials"))
        name = try body.decode(String?.self, forKey: body.key("name"))
        episodes = try body.decode([Episode].self, forKey: body.key("episodes"))
        showId = try body.decode(String.self, forKey: body.key("showId"))
        showName = try body.decode(String.self, forKey: body.key("showName"))
    }
}

public struct EpisodeDetails: Decodable, Sendable {
    public let id: String
    public let number: Int?
    public let lastNumber: Int?
    public let name: String?
    public let seasonNumber: Int
    public let seasonSpecials: Bool
    public let seasonName: String?
    public let showName: String
    public let ready: Bool
    public let showId: String
    public let seasonId: String
    public let versions: [Version]
    public let description: String?
    public let director: String?
    public let genres: [String]?
    public let cast: [String]?
    public let rating: Double?
    public let studio: String?
    public let still: String?

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        id = try body.decode(String.self, forKey: body.key("id"))
        number = try body.decode(Int?.self, forKey: body.key("number"))
        lastNumber = try body.decode(Int?.self, forKey: body.key("lastNumber"))
        name = try body.decode(String?.self, forKey: body.key("name"))
        seasonNumber = try body.decode(Int.self, forKey: body.key("seasonNumber"))
        seasonSpecials = try body.decode(Bool.self, forKey: body.key("seasonSpecials"))
        seasonName = try body.decode(String?.self, forKey: body.key("seasonName"))
        showName = try body.decode(String.self, forKey: body.key("showName"))
        ready = try body.decode(Bool.self, forKey: body.key("ready"))
        showId = try body.decode(String.self, forKey: body.key("showId"))
        seasonId = try body.decode(String.self, forKey: body.key("seasonId"))
        versions = try body.decode([Version].self, forKey: body.key("versions"))
        description = try body.decodeIfPresent(String.self, forKey: body.key("description"))
        director = try body.decodeIfPresent(String.self, forKey: body.key("director"))
        genres = try body.decodeIfPresent([String].self, forKey: body.key("genres"))
        cast = try body.decodeIfPresent([String].self, forKey: body.key("cast"))
        rating = try body.decodeIfPresent(Double.self, forKey: body.key("rating"))
        studio = try body.decodeIfPresent(String.self, forKey: body.key("studio"))
        still = try body.decodeIfPresent(String.self, forKey: body.key("still"))
    }
}
