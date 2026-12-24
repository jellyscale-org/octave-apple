// An episode as a season or Continue watching lists it.
public struct Episode: Decodable, Sendable {
    public let id: String
    public let number: Int?
    public let lastNumber: Int?
    public let name: String?
    public let seasonNumber: Int
    public let seasonSpecials: Bool
    public let seasonName: String?
    public let showName: String
    public let ready: Bool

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
    }
}
