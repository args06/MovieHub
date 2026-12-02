//
//  MovieListPresenter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation
import Observation

@MainActor @Observable
final class MovieListPresenter {
    let genre: Genre
    private var paginator: Paginator<MovieRowData>
    @ObservationIgnored @Inject private var interactor: MovieListInteracting
    private let router: any Routing

    init(genre: Genre, interactor: (any MovieListInteracting)? = nil, router: any Routing) {
        self.genre = genre
        let dependency = Inject<any MovieListInteracting>(interactor)
        _interactor = dependency
        let interactor = dependency.wrappedValue
        self.router = router
        self.paginator = Paginator { page in
            try await interactor.fetchMovies(genreID: genre.id, page: page).map(MovieRowData.init(movie:))
        }
    }

    var title: String { genre.name }
    var state: LoadState { paginator.state }
    var footer: PaginationFooter { paginator.footer }
    var rows: [MovieRowData] { paginator.items }

    func load() async { await paginator.loadFirstPage() }
    func refresh() async {
        paginator.cancel()
        let genreID = genre.id
        let interactor = interactor
        paginator = Paginator { page in
            try await interactor.fetchMovies(genreID: genreID, page: page).map(MovieRowData.init(movie:))
        }
        await paginator.loadFirstPage()
    }
    func willDisplay(_ movieID: Int) async { await paginator.loadNextIfNeeded(currentID: movieID) }
    func retryNextPage() async { await paginator.retryNextPage() }

    func didSelect(_ movieID: Int) {
        router.navigate(.screen(.detail(movieID: movieID)))
    }
}
