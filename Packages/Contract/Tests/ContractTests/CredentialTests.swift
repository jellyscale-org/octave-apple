import Contract
import Foundation
import Testing

// The credential a TV sign-in answers with must not reach a log, an error or test output.
// Each check counts, so that a failure never prints it.

private func exampleToken() throws -> String {
    try #require(try exampleObject(of: "finishTvSignIn", status: "201")["credential"] as? String)
}

private func shown(_ value: Any) -> [String] {
    var dumped = ""
    dump(value, to: &dumped)
    return [String(describing: value), String(reflecting: value), dumped]
}

@Test func keepsTheCredentialOutOfDescriptionsAndDumps() throws {
    let token = try exampleToken()
    let body = try jsonData(exampleObject(of: "finishTvSignIn", status: "201"))
    let device = try JSONDecoder().decode(Device.self, from: body)

    let leaks = (shown(device) + shown(device.credential)).filter { $0.contains(token) }.count

    #expect(device.credential.secret.count == token.count)
    #expect(leaks == 0)
}

@Test(arguments: [
    "cut short", "not quoted", "in a list", "in an object", "sent twice", "beside a wrong type",
])
func keepsTheCredentialOutOfDecodingErrors(broken: String) throws {
    let token = try exampleToken()
    let bodies = [
        "cut short": #"{"credential":"\#(token)""#,
        "not quoted": #"{"credential":\#(token)}"#,
        "in a list": #"{"credential":["\#(token)"]}"#,
        "in an object": #"{"credential":{"value":"\#(token)"}}"#,
        "sent twice": #"{"credential":"\#(token)","Credential":"\#(token)"}"#,
        "beside a wrong type": #"{"credential":"\#(token)","CREDENTIAL":1}"#,
    ]
    let body = try #require(bodies[broken])

    let error = #expect(throws: DecodingError.self) {
        try JSONDecoder().decode(Device.self, from: Data(body.utf8))
    }
    let failure = try #require(error)
    let leaks = (shown(failure) + [failure.localizedDescription]).filter { $0.contains(token) }.count

    #expect(leaks == 0, "\(broken)")
}
