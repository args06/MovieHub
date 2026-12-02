//
//  AppConfig.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

enum AppConfig {
    static let baseURL = URL(string: "https://api.themoviedb.org/3")!
    static let watchRegion = "ID"
    static let imageBaseURL = "https://image.tmdb.org/t/p/"

    private static let placeholder = ""

    static var accessToken: String {
        let value = Bundle.main.object(forInfoDictionaryKey: "TMDB_ACCESS_TOKEN") as? String ?? ""
        return value == placeholder ? "" : value
    }
}

enum ImageURL {
    static func profile(_ path: String?) -> URL? {
        path.flatMap { URL(string: AppConfig.imageBaseURL + "w185" + $0) }
    }

    static func logo(_ path: String?) -> URL? {
        path.flatMap { URL(string: AppConfig.imageBaseURL + "w92" + $0) }
    }

    static func backdrop(_ path: String, size: String = "w780") -> URL? {
        URL(string: AppConfig.imageBaseURL + size + path)
    }

    static func poster(_ path: String?, size: String = "w342") -> URL? {
        path.flatMap { URL(string: AppConfig.imageBaseURL + size + $0) }
    }
}
