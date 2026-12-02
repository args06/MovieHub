//
//  Endpoint.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct Endpoint: Sendable {
    let path: String
    var query: [URLQueryItem] = []

    static let genres = Endpoint(path: "genre/movie/list", query: [.init(name: "language", value: "en")])

    static func discover(genreID: Int? = nil, page: Int) -> Endpoint {
        var query: [URLQueryItem] = [
            .init(name: "sort_by", value: "popularity.desc"),
            .init(name: "include_adult", value: "false"),
            .init(name: "page", value: String(page))
        ]
        if let genreID { query.append(.init(name: "with_genres", value: String(genreID))) }
        return Endpoint(path: "discover/movie", query: query)
    }

    static func search(query: String, page: Int) -> Endpoint {
        Endpoint(path: "search/movie", query: [
            .init(name: "query", value: query),
            .init(name: "include_adult", value: "false"),
            .init(name: "page", value: String(page)),
            .init(name: "language", value: "en-US")
        ])
    }

    static func detail(id: Int) -> Endpoint {
        Endpoint(path: "movie/\(id)", query: [.init(name: "language", value: "en-US")])
    }

    static func reviews(movieID: Int, page: Int) -> Endpoint {
        Endpoint(path: "movie/\(movieID)/reviews", query: [.init(name: "page", value: String(page)), .init(name: "language", value: "en-US")])
    }

    static func credits(movieID: Int) -> Endpoint {
        Endpoint(path: "movie/\(movieID)/credits", query: [.init(name: "language", value: "en-US")])
    }

    static func watchProviders(movieID: Int) -> Endpoint {
        Endpoint(path: "movie/\(movieID)/watch/providers")
    }

    static func recommendations(movieID: Int, page: Int) -> Endpoint {
        Endpoint(path: "movie/\(movieID)/recommendations", query: [
            .init(name: "language", value: "en-US"),
            .init(name: "page", value: String(page))
        ])
    }

    static func images(movieID: Int) -> Endpoint { Endpoint(path: "movie/\(movieID)/images") }

    static func videos(movieID: Int) -> Endpoint {
        Endpoint(path: "movie/\(movieID)/videos", query: [.init(name: "language", value: "en-US")])
    }
}
