// The Films and Shows lists, and the entries Home and Search show too.
// Picture links are paths on the server, to resolve against the address the app reached it at.
public struct WidePicture: Decodable, Sendable {
    public let link: String
    public let width: Int
    public let height: Int
    public let lettering: Bool

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        link = try body.decode(String.self, forKey: body.key("link"))
        width = try body.decode(Int.self, forKey: body.key("width"))
        height = try body.decode(Int.self, forKey: body.key("height"))
        lettering = try body.decode(Bool.self, forKey: body.key("lettering"))
    }
}

public struct Film: Decodable, Sendable {
    public let id: String
    public let name: String
    public let label: String?
    public let year: Int?
    public let poster: String?
    public let widePicture: WidePicture?

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        id = try body.decode(String.self, forKey: body.key("id"))
        name = try body.decode(String.self, forKey: body.key("name"))
        label = try body.decode(String?.self, forKey: body.key("label"))
        year = try body.decode(Int?.self, forKey: body.key("year"))
        poster = try body.decode(String?.self, forKey: body.key("poster"))
        widePicture = try body.decode(WidePicture?.self, forKey: body.key("widePicture"))
    }
}

public struct Show: Decodable, Sendable {
    public let id: String
    public let name: String
    public let year: Int?
    public let poster: String?
    public let widePicture: WidePicture?

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        id = try body.decode(String.self, forKey: body.key("id"))
        name = try body.decode(String.self, forKey: body.key("name"))
        year = try body.decode(Int?.self, forKey: body.key("year"))
        poster = try body.decode(String?.self, forKey: body.key("poster"))
        widePicture = try body.decode(WidePicture?.self, forKey: body.key("widePicture"))
    }
}

public struct FilmList: Decodable, Sendable {
    public let films: [Film]
    public let next: String?

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        films = try body.decode([Film].self, forKey: body.key("films"))
        next = try body.decode(String?.self, forKey: body.key("next"))
    }
}

public struct ShowList: Decodable, Sendable {
    public let shows: [Show]
    public let next: String?

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        shows = try body.decode([Show].self, forKey: body.key("shows"))
        next = try body.decode(String?.self, forKey: body.key("next"))
    }
}

// Where each first letter starts, for the Films or the Shows list.
public struct LetterList: Decodable, Sendable {
    public struct Letter: Decodable, Sendable {
        public let letter: String
        public let from: String

        public init(from decoder: any Decoder) throws {
            let body = try decoder.container(keyedBy: WireKey.self)
            letter = try body.decode(String.self, forKey: body.key("letter"))
            from = try body.decode(String.self, forKey: body.key("from"))
        }
    }

    public let letters: [Letter]

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        letters = try body.decode([Letter].self, forKey: body.key("letters"))
    }
}
