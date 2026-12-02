//
//  TestDoubles.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation
@testable import Movies

func makeMovies(_ ids: ClosedRange<Int>) -> [Movie] {
    ids.map { Movie(id: $0, title: "Movie \($0)", posterPath: nil, releaseDate: "2024-05-01", rating: 7.5) }
}

func makeReview(_ id: String, rating: Double? = 8) -> Review {
    Review(id: id, author: "author-\(id)", content: "Content \(id)", rating: rating, createdAt: nil)
}

func makeDetail() -> MovieDetail {
    MovieDetail(id: 1, title: "Heat", tagline: "A study in obsession", overview: "Cops and robbers.",
                posterPath: nil, releaseDate: "1995-12-15", runtimeMinutes: 170, rating: 7.9,
                voteCount: 1234, genres: [Genre(id: 28, name: "Action")])
}

func makeVideo(_ key: String, site: String = "YouTube", type: String = "Trailer", official: Bool = true) -> Video {
    Video(id: key, key: key, site: site, type: type, official: official)
}

final class FakeMoviePages: @unchecked Sendable {
    var pages: [Int: Result<Page<Movie>, Error>] = [:]
    private(set) var requestedPages: [Int] = []

    func fetch(_ page: Int) async throws -> Page<Movie> {
        requestedPages.append(page)
        guard let result = pages[page] else { throw NetworkError.notFound }
        return try result.get()
    }
}

final class FakeRepository: MovieRepository, @unchecked Sendable {
    var genresResult: Result<[Genre], Error> = .success([])
    var detailResult: Result<MovieDetail, Error> = .failure(NetworkError.unknown)
    var videosResult: Result<[Video], Error> = .success([])
    var imagesResult: Result<[MovieImage], Error> = .success([])
    var reviewsResult: Result<Page<Review>, Error> = .success(Page(items: [], page: 1, totalPages: 1))
    var creditsResult: Result<MovieCredits, Error> = .success(MovieCredits(directors: [], cast: []))
    var availabilityResult: Result<MovieWatchAvailability, Error> = .success(MovieWatchAvailability(region: "ID", link: nil, groups: []))
    var recommendationsResult: Result<Page<Movie>, Error> = .success(Page(items: [], page: 1, totalPages: 1))
    var moviePageResult: Result<Page<Movie>, Error> = .failure(NetworkError.unknown)
    private(set) var requestedWatchRegion: String?
    private(set) var requestedRecommendationPage: Int?
    private(set) var requestedReviewPage: Int?
    private(set) var requestedReviewMovieID: Int?
    private(set) var requestedPopularPage: Int?
    private(set) var requestedSearchQuery: String?
    private(set) var requestedSearchPage: Int?
    private(set) var requestedGenreID: Int?
    private(set) var requestedGenrePage: Int?

    func genres() async throws -> [Genre] { try genresResult.get() }
    func popularMovies(page: Int) async throws -> Page<Movie> {
        requestedPopularPage = page
        return try moviePageResult.get()
    }
    func searchMovies(query: String, page: Int) async throws -> Page<Movie> {
        requestedSearchQuery = query
        requestedSearchPage = page
        return try moviePageResult.get()
    }
    func movies(genreID: Int, page: Int) async throws -> Page<Movie> {
        requestedGenreID = genreID
        requestedGenrePage = page
        return try moviePageResult.get()
    }
    func detail(id: Int) async throws -> MovieDetail { try detailResult.get() }
    func reviews(movieID: Int, page: Int) async throws -> Page<Review> {
        requestedReviewMovieID = movieID
        requestedReviewPage = page
        return try reviewsResult.get()
    }
    func credits(movieID: Int) async throws -> MovieCredits { try creditsResult.get() }
    func watchProviders(movieID: Int, region: String) async throws -> MovieWatchAvailability {
        requestedWatchRegion = region
        return try availabilityResult.get()
    }
    func recommendations(movieID: Int, page: Int) async throws -> Page<Movie> {
        requestedRecommendationPage = page
        return try recommendationsResult.get()
    }
    func videos(movieID: Int) async throws -> [Video] { try videosResult.get() }
    func images(movieID: Int) async throws -> [MovieImage] { try imagesResult.get() }
}

@MainActor
final class MemoryFavoriteRepository: FavoriteMovieRepository {
    var saved: [Movie] = []
    var error: Error?
    func movies() throws -> [Movie] {
        if let error { throw error }
        return saved
    }
    func contains(id: Int) throws -> Bool { try movies().contains { $0.id == id } }
    func save(_ movie: Movie) throws {
        if try !contains(id: movie.id) { saved.append(movie) }
    }
    func remove(id: Int) throws {
        if let error { throw error }
        saved.removeAll { $0.id == id }
    }
}

actor ControlledLoad<Value: Sendable> {
    private var pending: CheckedContinuation<Value, Never>?
    private var started: CheckedContinuation<Void, Never>?
    private(set) var requests = 0

    func fetch() async -> Value {
        requests += 1
        return await withCheckedContinuation { continuation in
            pending = continuation
            started?.resume()
            started = nil
        }
    }

    func waitForRequest() async {
        guard pending == nil else { return }
        await withCheckedContinuation { started = $0 }
    }

    func finish(with value: Value) {
        pending?.resume(returning: value)
        pending = nil
    }
}
