// Only A to Z have a lower-case form in a field name.
private func lowercasedASCII(_ byte: UInt8) -> UInt8 {
    (UInt8(ascii: "A")...UInt8(ascii: "Z")).contains(byte) ? byte + 32 : byte
}

// A body field name as sent. Names match in any capitals, and unknown fields are ignored.
struct WireKey: CodingKey {
    let stringValue: String
    var intValue: Int? { nil }

    init(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { nil }
}

extension KeyedDecodingContainer<WireKey> {
    // The sent key for a name, or the name itself so decoding reports it missing.
    // A field sent twice in different capitals is not trusted.
    func key(_ name: String) throws -> WireKey {
        // Bytes, because Swift's lowercasing and string equality both read the Kelvin sign as a k.
        let wanted = name.utf8.map(lowercasedASCII)
        let matches = allKeys.filter { $0.stringValue.utf8.map(lowercasedASCII) == wanted }
        guard matches.count <= 1 else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: codingPath, debugDescription: "\(name) is sent twice in different capitals")
            )
        }
        return matches.first ?? WireKey(stringValue: name)
    }

    // An answer is jellyscale's only when its service is exactly that.
    func requireJellyscale() throws {
        let service = try key("service")
        guard try decode(String.self, forKey: service) == "jellyscale" else {
            throw DecodingError.dataCorruptedError(forKey: service, in: self, debugDescription: "not jellyscale")
        }
    }
}
