import Foundation

// A title's color: spec/cases/README.md, "A title's color".

public struct SRGBPixel: Sendable {
    let red: UInt8
    let green: UInt8
    let blue: UInt8

    public init(red: UInt8, green: UInt8, blue: UInt8) {
        self.red = red
        self.green = green
        self.blue = blue
    }
}

// The row of `ref.color.ambient` a title uses.
public enum AmbientHue: Equatable, Sendable {
    case bin(Int)
    case neutral
}

// The pixels of the poster, decoded at 24 by 36 in sRGB.
public func ambientHue(of pixels: [SRGBPixel]) -> AmbientHue {
    var totals = [Double](repeating: 0, count: 24)
    var counted = 0
    for pixel in pixels {
        let color = oklch(pixel)
        guard color.chroma >= 0.04, (0.12...0.95).contains(color.lightness) else { continue }
        totals[Int(color.hue / 15) % 24] += min(color.chroma, 0.2)
        counted += 1
    }
    // The first of equal totals is the lower bin.
    guard counted > 69, let largest = totals.max(), let bin = totals.firstIndex(of: largest) else {
        return .neutral
    }
    return .bin(bin)
}

// For a title with no picture.
public func ambientHue(named name: String) -> AmbientHue {
    let hue = name.unicodeScalars.reduce(0) { hash, point in (hash * 31 + Int(point.value)) % 360 }
    return .bin(hue / 15)
}

// Matrices from https://bottosson.github.io/posts/oklab/
private func oklch(_ pixel: SRGBPixel) -> (lightness: Double, chroma: Double, hue: Double) {
    let red = linear(pixel.red)
    let green = linear(pixel.green)
    let blue = linear(pixel.blue)

    let long = cbrt(0.4122214708 * red + 0.5363325363 * green + 0.0514459929 * blue)
    let medium = cbrt(0.2119034982 * red + 0.6806995451 * green + 0.1073969566 * blue)
    let short = cbrt(0.0883024619 * red + 0.2817188376 * green + 0.6299787005 * blue)

    let lightness = 0.2104542553 * long + 0.7936177850 * medium - 0.0040720468 * short
    let greenRed = 1.9779984951 * long - 2.4285922050 * medium + 0.4505937099 * short
    let blueYellow = 0.0259040371 * long + 0.7827717662 * medium - 0.8086757660 * short

    let degrees = atan2(blueYellow, greenRed) * 180 / .pi
    return (lightness, hypot(greenRed, blueYellow), degrees < 0 ? degrees + 360 : degrees)
}

private func linear(_ channel: UInt8) -> Double {
    let value = Double(channel) / 255
    guard value > 0.04045 else { return value / 12.92 }
    return pow((value + 0.055) / 1.055, 2.4)
}
