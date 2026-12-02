//
//  InteractorTests.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Testing
@testable import Movies

struct InteractorTests {
    @Test func dashboardUsesPopularMoviesForEmptyQuery() async throws {
        let repository = FakeRepository()
        repository.moviePageResult = .success(Page(items: makeMovies(1...3), page: 2, totalPages: 5))
        let page = try await DashboardInteractor(repository: repository).fetchMovies(query: "", page: 2)
        #expect(repository.requestedPopularPage == 2)
        #expect(repository.requestedSearchQuery == nil)
        #expect(page.items.map(\.id) == [1, 2, 3])
    }

    @Test func dashboardSearchForwardsQueryAndPage() async throws {
        let repository = FakeRepository()
        repository.moviePageResult = .success(Page(items: makeMovies(4...5), page: 2, totalPages: 3))
        let page = try await DashboardInteractor(repository: repository).fetchMovies(query: "Heat", page: 2)
        #expect(repository.requestedSearchQuery == "Heat")
        #expect(repository.requestedSearchPage == 2)
        #expect(page.items.map(\.id) == [4, 5])
    }

    @Test func genreMoviesForwardGenreAndPage() async throws {
        let repository = FakeRepository()
        repository.moviePageResult = .success(Page(items: makeMovies(1...2), page: 3, totalPages: 4))
        let page = try await MovieListInteractor(repository: repository).fetchMovies(genreID: 28, page: 3)
        #expect(repository.requestedGenreID == 28)
        #expect(repository.requestedGenrePage == 3)
        #expect(page.items.count == 2)
    }

    @Test func reviewsForwardMovieAndPage() async throws {
        let repository = FakeRepository()
        repository.reviewsResult = .success(Page(items: [makeReview("a")], page: 2, totalPages: 3))
        let page = try await ReviewsInteractor(repository: repository).fetchReviews(movieID: 7, page: 2)
        #expect(repository.requestedReviewMovieID == 7)
        #expect(repository.requestedReviewPage == 2)
        #expect(page.items.map(\.id) == ["a"])
    }

    @Test func genreFailurePropagates() async {
        let repository = FakeRepository()
        repository.genresResult = .failure(NetworkError.offline)
        await #expect(throws: NetworkError.offline) {
            _ = try await GenreListInteractor(repository: repository).fetchGenres()
        }
    }
}
