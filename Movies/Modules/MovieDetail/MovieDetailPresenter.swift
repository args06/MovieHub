//
//  MovieDetailPresenter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation
import Observation

@MainActor @Observable
final class MovieDetailPresenter {
    private(set) var state: LoadState = .idle
    private(set) var viewData: MovieDetailViewData?

    @ObservationIgnored private let loadTask = ViewLoadTask()
    private let movieID: Int
    @ObservationIgnored @Inject private var interactor: MovieDetailInteracting
    private let router: any Routing
    @ObservationIgnored @Inject private var favorites: any FavoritesInteracting
    private var favoriteMovie: Movie?
    private(set) var isFavorite = false
    var favoriteError: String?
    @ObservationIgnored private let makeTrailer: @MainActor (String) -> TrailerPresenter

    private(set) var inlineTrailer: TrailerPresenter?
    private let reviewPreview = DetailSection<[ReviewRowData]>()
    var reviewsState: LoadState { reviewPreview.state }
    var previewReviews: [ReviewRowData] { reviewPreview.value ?? [] }
    let credits = DetailSection<MovieCredits>()
    private static let castPreviewLimit = 10
    var previewCast: [MovieCastMember] {
        Array((credits.value?.cast ?? []).prefix(Self.castPreviewLimit))
    }
    var hasMoreCast: Bool {
        (credits.value?.cast.count ?? 0) > Self.castPreviewLimit
    }
    let watchAvailability = DetailSection<MovieWatchAvailability>()
    let recommendations = DetailSection<[MovieRowData]>()

    init(movieID: Int, interactor: (any MovieDetailInteracting)? = nil, router: any Routing,
         favorites: (any FavoritesInteracting)? = nil,
         makeTrailer: @escaping @MainActor (String) -> TrailerPresenter = { TrailerPresenter(videoKey: $0) }) {
        self.movieID = movieID
        _interactor = Inject(interactor)
        self.router = router
        _favorites = Inject(favorites)
        self.makeTrailer = makeTrailer
    }

    func load() async {
        guard state != .loaded else { return }
        await loadTask.run {
            self.state = .loading
            do {
                let info = try await self.interactor.fetchInfo(movieID: self.movieID)
                try Task.checkCancellation()
                let detail = info.detail
                self.favoriteMovie = Movie(id: detail.id, title: detail.title, posterPath: detail.posterPath,
                                           releaseDate: detail.releaseDate, rating: detail.rating, backdropPath: detail.backdropPath, voteCount: detail.voteCount)
                self.inlineTrailer = info.trailerKey.map(self.makeTrailer)
                self.viewData = MovieDetailViewData.make(info)
                self.state = .loaded
                self.refreshFavorite()
            } catch {
                self.state = Task.isCancelled ? .idle : .failed(error.userMessage)
            }
        }
    }

    func refreshFavorite() {
        do {
            isFavorite = try favorites.isFavorite(id: movieID)
        } catch {
            favoriteError = error.userMessage
        }
    }

    func toggleFavorite() {
        guard let movie = favoriteMovie else { return }
        do {
            let next = try !favorites.isFavorite(id: movieID)
            try favorites.setFavorite(next, movie: movie)
            isFavorite = next
        } catch {
            favoriteError = error.userMessage
        }
    }

    func didSelectGenre(_ genre: Genre) {
        inlineTrailer?.reset()
        router.navigate(.screen(.movies(genre: genre)))
    }

    func didTapReviews() {
        inlineTrailer?.reset()
        router.navigate(.screen(.reviews(movieID: movieID)))
    }

    func didTapAllCast() {
        guard hasMoreCast else { return }
        inlineTrailer?.reset()
        router.navigate(.screen(.cast(movieID: movieID)))
    }

    func loadCredits() async {
        await credits.load(fetch: { try await self.interactor.fetchCredits(movieID: self.movieID) },
                           isEmpty: { $0.isEmpty })
    }

    func loadWatchAvailability() async {
        await watchAvailability.load(fetch: { try await self.interactor.fetchWatchAvailability(movieID: self.movieID) },
                                     isEmpty: { $0.isEmpty })
    }

    func loadRecommendations() async {
        await recommendations.load(fetch: {
            try await self.interactor.fetchRecommendations(movieID: self.movieID).map(MovieRowData.init(movie:))
        }, isEmpty: { $0.isEmpty })
    }

    func didSelectRecommendation(_ id: Int) {
        inlineTrailer?.reset()
        router.navigate(.screen(.detail(movieID: id)))
    }

    func loadPreviewReviews() async {
        await reviewPreview.load(fetch: {
            try await self.interactor.fetchPreviewReviews(movieID: self.movieID).map(ReviewRowData.init(review:))
        }, isEmpty: { $0.isEmpty })
    }
}
