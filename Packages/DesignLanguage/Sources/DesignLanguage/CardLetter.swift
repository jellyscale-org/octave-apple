// The letter on a card with no picture: spec/cases/README.md, "A card's letter".
// Works on code points, so nothing is normalized or case folded.
public func cardLetter(of name: String) -> String {
    withoutLeadingArticle(name.unicodeScalars[...]).first.map { String($0) } ?? ""
}

private func withoutLeadingArticle(_ name: Substring.UnicodeScalarView) -> Substring.UnicodeScalarView {
    for article in ["the", "an", "a"] {
        // Setting bit 0x20 lower-cases an ASCII letter and turns nothing else into one.
        let start = name.prefix(article.count).map { $0.value | 0x20 }
        let rest = name.dropFirst(article.count)
        guard start == article.unicodeScalars.map(\.value), rest.first?.properties.isWhitespace == true else {
            continue
        }
        let title = rest.drop { $0.properties.isWhitespace }
        return title.isEmpty ? name : title
    }
    return name
}
