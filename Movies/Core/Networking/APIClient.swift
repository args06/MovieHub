//
//  APIClient.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

protocol HTTPClient: Sendable {
    func send<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T
}

struct APIClient: HTTPClient {
    private let baseURL: URL
    private let token: String
    private let session: URLSession

    init(baseURL: URL = AppConfig.baseURL,
         token: String = AppConfig.accessToken,
         session: URLSession = .shared) {
        self.baseURL = baseURL
        self.token = token
        self.session = session
    }

    func send<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        guard !token.isEmpty else { throw NetworkError.missingToken }
        guard var components = URLComponents(url: baseURL.appending(path: endpoint.path),
                                             resolvingAgainstBaseURL: false) else {
            throw NetworkError.invalidURL
        }
        components.queryItems = endpoint.query.isEmpty ? nil : endpoint.query
        guard let url = components.url else { throw NetworkError.invalidURL }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError {
            throw NetworkError(urlError: error)
        }

        guard let http = response as? HTTPURLResponse else { throw NetworkError.unknown }
        switch http.statusCode {
        case 200..<300: break
        case 401: throw NetworkError.unauthorized
        case 404: throw NetworkError.notFound
        case 429: throw NetworkError.rateLimited
        default: throw NetworkError.server(http.statusCode)
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decoding
        }
    }
}
