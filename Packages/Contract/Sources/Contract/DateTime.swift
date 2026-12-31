import Foundation

extension KeyedDecodingContainer<WireKey> {
    // An RFC 3339 date-time. The shape is checked here because Foundation reads text
    // with junk after it, and refuses the lower-case t and z that RFC 3339 allows.
    func date(_ name: String) throws -> Date {
        let field = try key(name)
        let text = try decode(String.self, forKey: field)
        let shape = /[0-9]{4}-[0-9]{2}-[0-9]{2}[Tt][0-9]{2}:[0-9]{2}:[0-9]{2}(\.[0-9]+)?([Zz]|[+\-][0-9]{2}:[0-9]{2})/
        guard text.wholeMatch(of: shape) != nil, let date = try? Date.ISO8601FormatStyle().parse(text.uppercased()) else {
            throw DecodingError.dataCorruptedError(forKey: field, in: self, debugDescription: "not a date-time")
        }
        return date
    }
}
