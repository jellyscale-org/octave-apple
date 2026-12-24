import DesignLanguage
import Foundation
import Testing

// Runs spec/cases/ambient-hue.json.

// The vectors write a bin as a number and neutral as a word.
struct WrittenHue: Decodable, Sendable {
    let hue: AmbientHue

    init(from decoder: any Decoder) throws {
        let value = try decoder.singleValueContainer()
        if let bin = try? value.decode(Int.self) {
            hue = .bin(bin)
            return
        }
        try #require(value.decode(String.self) == "neutral", "ambient-hue.json: not a hue")
        hue = .neutral
    }
}

struct Picture: Decodable, Sendable, CustomTestStringConvertible {
    let name: String
    let pixels: [String]
    let expected: WrittenHue

    var testDescription: String { "ambient-hue.json: picture \(name.debugDescription)" }
}

struct Name: Decodable, Sendable, CustomTestStringConvertible {
    let name: String
    let expected: Int

    var testDescription: String { "ambient-hue.json: name \(name.debugDescription)" }
}

private struct HueVectors: Decodable {
    let width: Int
    let height: Int
    let pictures: [Picture]
    let names: [Name]
}

// An empty list must fail: with no arguments a test passes.
private func hueVectors() throws -> HueVectors {
    let file = try vectors(HueVectors.self, from: "ambient-hue.json")
    guard !file.pictures.isEmpty else { throw EmptySection(file: "ambient-hue.json", section: "pictures") }
    guard !file.names.isEmpty else { throw EmptySection(file: "ambient-hue.json", section: "names") }
    return file
}

// "#rrggbb"
private func pixel(_ hex: String) throws -> SRGBPixel {
    let value = try #require(Int(hex.dropFirst(), radix: 16), "ambient-hue.json: not a color: \(hex)")
    return SRGBPixel(red: UInt8(value >> 16), green: UInt8(value >> 8 & 0xFF), blue: UInt8(value & 0xFF))
}

@Test func everySectionOfTheHueVectorsRuns() throws {
    let sections = ["$description", "height", "names", "pictures", "width"]
    #expect(try sectionNames(of: "ambient-hue.json") == sections, "ambient-hue.json: a section has no test")
}

@Test(arguments: try hueVectors().pictures)
func colorsATitleFromItsPicture(picture: Picture) throws {
    let size = try hueVectors().width * hueVectors().height
    try #require(picture.pixels.count == size, "\(picture.testDescription)")
    let hue = ambientHue(of: try picture.pixels.map(pixel))
    #expect(hue == picture.expected.hue, "\(picture.testDescription)")
}

@Test(arguments: try hueVectors().names)
func colorsATitleWithNoPictureFromItsName(name: Name) {
    #expect(ambientHue(named: name.name) == .bin(name.expected), "\(name.testDescription)")
}
