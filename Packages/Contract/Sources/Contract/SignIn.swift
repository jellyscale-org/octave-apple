import Foundation

// The code a TV shows, and where a person approves it.
public struct TvSignIn: Decodable, Sendable {
    public let code: String
    public let expiresAt: Date
    public let pollAfter: Int
    public let approveAt: String

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        code = try body.decode(String.self, forKey: body.key("code"))
        expiresAt = try body.date("expiresAt")
        pollAfter = try body.decode(Int.self, forKey: body.key("pollAfter"))
        approveAt = try body.decode(String.self, forKey: body.key("approveAt"))
    }
}

// The code is not approved yet.
public struct TvSignInWaiting: Decodable, Sendable {
    public let expiresAt: Date
    public let pollAfter: Int

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        expiresAt = try body.date("expiresAt")
        pollAfter = try body.decode(Int.self, forKey: body.key("pollAfter"))
    }
}

// The code was approved: this device is signed in.
public struct Device: Decodable, Sendable {
    public let credential: Credential

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        credential = try body.decode(Credential.self, forKey: body.key("credential"))
    }
}

// Read `secret` to use it. Descriptions, dumps and test failures show nothing of it.
public struct Credential: Decodable, Sendable, CustomStringConvertible, CustomReflectable {
    public let secret: String

    public var description: String { "Credential(redacted)" }
    public var customMirror: Mirror { Mirror(self, children: [:]) }

    public init(from decoder: any Decoder) throws {
        secret = try decoder.singleValueContainer().decode(String.self)
    }
}
