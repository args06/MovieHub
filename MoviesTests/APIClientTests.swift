//
//  APIClientTests.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation
import Testing
@testable import Movies

final class StubURLProtocol: URLProtocol {
    nonisolated(unsafe) static var handler: (@Sendable (URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = Self.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

private final class HeaderBox: @unchecked Sendable { var authorization: String? }

@Suite(.serialized)
struct APIClientTests {
    private func makeClient(token: String = "secret") -> APIClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubURLProtocol.self]
        return APIClient(baseURL: URL(string: "https://example.test/3")!, token: token,
                         session: URLSession(configuration: config))
    }

    private func respond(_ status: Int, json: String = "{}") {
        StubURLProtocol.handler = { request in
            (HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!,
             Data(json.utf8))
        }
    }

    @Test func decodesSuccessfulResponse() async throws {
        respond(200, json: #"{"genres":[{"id":28,"name":"Action"}]}"#)
        let dto: GenresDTO = try await makeClient().send(.genres)
        #expect(dto.genres.first?.name == "Action")
    }

    @Test func sendsBearerTokenAndQuery() async throws {
        let box = HeaderBox()
        StubURLProtocol.handler = { request in
            box.authorization = request.value(forHTTPHeaderField: "Authorization")
            #expect(request.url?.absoluteString.contains("page=2") == true)
            return (HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!,
                    Data(#"{"page":2,"results":[],"total_pages":3}"#.utf8))
        }
        let dto: PagedDTO<MovieDTO> = try await makeClient().send(.discover(genreID: 28, page: 2))
        #expect(box.authorization == "Bearer secret")
        #expect(dto.totalPages == 3)
    }

    @Test func searchEncodesQueryAndPage() async throws {
        StubURLProtocol.handler = { request in
            let components = URLComponents(url: request.url!, resolvingAgainstBaseURL: false)
            #expect(components?.path == "/3/search/movie")
            #expect(components?.queryItems?.first(where: { $0.name == "query" })?.value == "Café & Film")
            #expect(components?.queryItems?.first(where: { $0.name == "page" })?.value == "2")
            return (HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!,
                    Data(#"{"page":2,"results":[],"total_pages":2}"#.utf8))
        }
        let dto: PagedDTO<MovieDTO> = try await makeClient().send(.search(query: "Café & Film", page: 2))
        #expect(dto.page == 2)
    }

    @Test func creditsDecodeCastAndDirector() async throws {
        respond(200, json: #"{"cast":[{"id":7,"name":"Actor","character":"Hero","order":0,"profile_path":"/actor.jpg"}],"crew":[{"id":8,"name":"Director","job":"Director","profile_path":null},{"id":9,"name":"Producer","job":"Producer"}]}"#)
        let repository = TMDBMovieRepository(client: makeClient())
        let credits = try await repository.credits(movieID: 42)
        #expect(credits.directors.map(\.name) == ["Director"])
        #expect(credits.cast.first?.character == "Hero")
        #expect(credits.cast.first?.person.profilePath == "/actor.jpg")
    }

    @Test func watchProvidersDecodeOnlyRequestedRegion() async throws {
        respond(200, json: #"{"id":42,"results":{"ID":{"link":"https://www.themoviedb.org/movie/42/watch?locale=ID","flatrate":[{"provider_id":8,"provider_name":"Netflix","logo_path":"/logo.jpg","display_priority":1}],"rent":[{"provider_id":2,"provider_name":"Apple TV","display_priority":2}]},"US":{"flatrate":[{"provider_id":1,"provider_name":"US Only"}]}}}"#)
        let repository = TMDBMovieRepository(client: makeClient())
        let result = try await repository.watchProviders(movieID: 42, region: "ID")
        #expect(result.groups.map(\.kind) == [.streaming, .rent])
        #expect(result.groups.first?.providers.first?.name == "Netflix")
        #expect(result.link?.host == "www.themoviedb.org")
        let unavailable = try await repository.watchProviders(movieID: 42, region: "SG")
        #expect(unavailable.isEmpty)
    }

    @Test func recommendationsDecodeAndExcludeAdultResults() async throws {
        respond(200, json: #"{"page":1,"results":[{"id":7,"title":"Recommended","adult":false,"poster_path":"/poster.jpg"},{"id":8,"title":"Adult","adult":true}],"total_pages":1}"#)
        let repository = TMDBMovieRepository(client: makeClient())
        let page = try await repository.recommendations(movieID: 42, page: 1)
        #expect(page.items.map(\.id) == [7])
    }

    @Test(arguments: [(401, NetworkError.unauthorized), (404, NetworkError.notFound),
                      (429, NetworkError.rateLimited), (500, NetworkError.server(500))])
    func mapsHTTPStatusCodes(status: Int, expected: NetworkError) async {
        respond(status)
        await #expect(throws: expected) {
            let _: GenresDTO = try await makeClient().send(.genres)
        }
    }

    @Test func malformedJSONThrowsDecoding() async {
        respond(200, json: "not json")
        await #expect(throws: NetworkError.decoding) {
            let _: GenresDTO = try await makeClient().send(.genres)
        }
    }

    @Test func offlineMapsToOffline() async {
        StubURLProtocol.handler = { _ in throw URLError(.notConnectedToInternet) }
        await #expect(throws: NetworkError.offline) {
            let _: GenresDTO = try await makeClient().send(.genres)
        }
    }

    @Test func reportsTimeoutWhenTransportReturnsTimeout() async {
        StubURLProtocol.handler = { _ in throw URLError(.timedOut) }
        await #expect(throws: NetworkError.timeout) {
            let _: GenresDTO = try await makeClient().send(.genres)
        }
    }

    @Test func missingTokenFailsBeforeAnyRequest() async {
        StubURLProtocol.handler = { _ in Issue.record("no request expected"); throw URLError(.unknown) }
        await #expect(throws: NetworkError.missingToken) {
            let _: GenresDTO = try await makeClient(token: "").send(.genres)
        }
    }
}
