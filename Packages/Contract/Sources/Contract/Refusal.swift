// Why a server said no, and what to do next.
public struct Refusal: Decodable, Sendable {
    // The actions of the pinned contract.
    public static let knownActions: Set<String> = [
        "ask-operator", "check-address", "choose-another", "play-again",
        "reload", "retry", "sign-in", "update-app",
    ]

    public let reason: String
    public let action: String

    public init(from decoder: any Decoder) throws {
        let body = try decoder.container(keyedBy: WireKey.self)
        try body.requireJellyscale()
        reason = try body.decode(String.self, forKey: body.key("reason"))
        // Missing, null, not a string or unknown: all mean retry.
        let actionKey = try body.key("action")
        let sent = (try? body.decode(String.self, forKey: actionKey)) ?? "retry"
        action = Self.knownActions.contains(sent) ? sent : "retry"
    }
}
