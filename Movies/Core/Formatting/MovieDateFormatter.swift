//
//  MovieDateFormatter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

enum MovieDateFormatter {
    private static let parser: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static let medium = makeFormatter(style: .medium)
    private static let long = makeFormatter(style: .long)

    static func display(_ date: String, style: DateFormatter.Style = .medium) -> String {
        guard let value = parser.date(from: date) else { return "Release date unavailable" }
        return (style == .long ? long : medium).string(from: value)
    }

    private static func makeFormatter(style: DateFormatter.Style) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateStyle = style
        return formatter
    }
}
