//
//  MovieDetailTests.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Testing
@testable import Movies

struct MovieDetailInteractorTests {
    @Test func prefersOfficialYouTubeTrailer() {
        let videos = [
            makeVideo("vimeo11111", site: "Vimeo"),
            makeVideo("teaser1111", type: "Teaser"),
            makeVideo("fan1111111", official: false),
            makeVideo("official11")
        ]
        #expect(MovieDetailInteractor.bestTrailerKey(in: videos) == "official11")
    }

    @Test func fallsBackToTeaserThenNil() {
        #expect(MovieDetailInteractor.bestTrailerKey(in: [makeVideo("teaser1111", type: "Teaser")]) == "teaser1111")
        #expect(MovieDetailInteractor.bestTrailerKey(in: [makeVideo("clip1111111", type: "Clip")]) == nil)
        #expect(MovieDetailInteractor.bestTrailerKey(in: []) == nil)
    }

    @Test func videoFailureStillReturnsDetail() async throws {
        let repo = FakeRepository()
        repo.detailResult = .success(makeDetail())
        repo.videosResult = .failure(NetworkError.offline)
        let info = try await MovieDetailInteractor(repository: repo).fetchInfo(movieID: 1)
        #expect(info.detail.title == "Heat")
        #expect(info.trailerKey == nil)
    }

    @Test func imageFailureStillReturnsTrailerAndDetail() async throws {
        let repo = FakeRepository()
        repo.detailResult = .success(makeDetail())
        repo.videosResult = .success([makeVideo("official11")])
        repo.imagesResult = .failure(NetworkError.offline)
        let info = try await MovieDetailInteractor(repository: repo).fetchInfo(movieID: 1)
        #expect(info.detail.title == "Heat")
        #expect(info.trailerKey == "official11")
        #expect(info.images.isEmpty)
    }

    @Test func previewFetchesFirstFiveUniqueReviewsInAPIOrder() async throws {
        let repo = FakeRepository()
        repo.reviewsResult = .success(Page(items: ["1", "1", "2", "3", "4", "5", "6"].map { makeReview($0) }, page: 1, totalPages: 3))
        let reviews = try await MovieDetailInteractor(repository: repo).fetchPreviewReviews(movieID: 1)
        #expect(repo.requestedReviewPage == 1)
        #expect(reviews.map(\.id) == ["1", "2", "3", "4", "5"])
    }

    @Test func creditsUseBillingOrderAndKeepAllCast() async throws {
        let repo = FakeRepository()
        let person = MoviePerson(id: 1, name: "Director", profilePath: nil)
        let cast = (1...12).reversed().map { id in
            MovieCastMember(person: MoviePerson(id: id, name: "Actor \(id)", profilePath: nil), character: "", order: id)
        }
        repo.creditsResult = .success(MovieCredits(directors: [person, person], cast: cast + [cast.last!]))
        let result = try await MovieDetailInteractor(repository: repo).fetchCredits(movieID: 1)
        #expect(result.directors.count == 1)
        #expect(result.cast.map(\.id) == Array(1...12))
    }

    @Test func recommendationsExcludeCurrentMovieAndDuplicates() async throws {
        let repo = FakeRepository()
        repo.recommendationsResult = .success(Page(items: makeMovies(1...15) + makeMovies(2...3), page: 1, totalPages: 2))
        let result = try await MovieDetailInteractor(repository: repo).fetchRecommendations(movieID: 1)
        #expect(repo.requestedRecommendationPage == 1)
        #expect(result.map(\.id) == Array(2...13))
    }

    @Test func watchAvailabilityUsesIndonesiaAndProviderPriority() async throws {
        let repo = FakeRepository()
        let lowPriority = WatchProvider(id: 2, name: "Second", logoPath: nil, priority: 2)
        let highPriority = WatchProvider(id: 1, name: "First", logoPath: nil, priority: 1)
        repo.availabilityResult = .success(MovieWatchAvailability(region: "ID", link: nil, groups: [
            WatchProviderGroup(kind: .streaming, providers: [lowPriority, highPriority, highPriority])
        ]))
        let result = try await MovieDetailInteractor(repository: repo).fetchWatchAvailability(movieID: 1)
        #expect(repo.requestedWatchRegion == "ID")
        #expect(result.groups.first?.providers.map(\.id) == [1, 2])
    }

    @Test func detailFailureThrows() async {
        let repo = FakeRepository()
        repo.detailResult = .failure(NetworkError.notFound)
        await #expect(throws: NetworkError.notFound) {
            _ = try await MovieDetailInteractor(repository: repo).fetchInfo(movieID: 1)
        }
    }

    @Test func genresAreSortedByName() async throws {
        let repo = FakeRepository()
        repo.genresResult = .success([Genre(id: 2, name: "Western"), Genre(id: 1, name: "Action")])
        let genres = try await GenreListInteractor(repository: repo).fetchGenres()
        #expect(genres.map(\.name) == ["Action", "Western"])
    }
}
