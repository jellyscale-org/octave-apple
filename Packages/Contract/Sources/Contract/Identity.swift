// What a server says it is.
public struct Identity: Decodable, Sendable {
    public struct Version: Decodable, Sendable {
        public let version: String
        public let operations: [String]

        public init(from decoder: any Decoder) throws {
            let body = try decoder.container(keyedBy: WireKey.self)
            version = try body.decode(String.self, forKey: body.key("version"))
            operations = try body.decode([String].self, forKey: body.key("operations"))
        }
    }

    public let release: String
    public let versions: [Version]

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        try body.requireJellyscale()
        release = try body.decode(String.self, forKey: body.key("release"))
        versions = try body.decode([Version].self, forKey: body.key("versions"))
    }
}
