//
//  NetworkError.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

enum NetworkError: Error, Equatable, LocalizedError {
    case invalidURL, missingToken, offline, timeout, unauthorized, notFound, rateLimited
    case server(Int), decoding, cancelled, unknown

    init(urlError: URLError) {
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost: self = .offline
        case .timedOut: self = .timeout
        case .cancelled: self = .cancelled
        default: self = .unknown
        }
    }

    var errorDescription: String? {
        switch self {
        case .invalidURL: "The request could not be built."
        case .missingToken: "TMDB token is missing. Set TMDB_ACCESS_TOKEN in Info.plist."
        case .offline: "You're offline. Check your connection and try again."
        case .timeout: "The request timed out. Try again."
        case .unauthorized: "TMDB rejected the access token."
        case .notFound: "We couldn't find what you asked for."
        case .rateLimited: "Too many requests. Wait a moment and try again."
        case .server(let code): "The server had a problem (\(code)). Try again later."
        case .decoding: "The server sent data we couldn't read."
        case .cancelled: "The request was cancelled."
        case .unknown: "Something went wrong. Try again."
        }
    }
}
