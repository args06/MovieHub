//
//  FavoritesPresenter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Observation

@MainActor @Observable
final class FavoritesPresenter {
    private(set) var state: LoadState = .idle
    private(set) var rows: [MovieRowData] = []
    var errorMessage: String?
    @ObservationIgnored @Inject private var interactor: any FavoritesInteracting
    private let router: any Routing

    init(interactor: (any FavoritesInteracting)? = nil, router: any Routing) {
        _interactor = Inject(interactor)
        self.router = router
    }

    func load() {
        do {
            rows = try interactor.fetchFavorites().map(MovieRowData.init(movie:))
            state = rows.isEmpty ? .empty : .loaded
        } catch {
            state = .failed(error.userMessage)
        }
    }

    func remove(_ id: Int) {
        do {
            try interactor.removeFavorite(id: id)
            rows.removeAll { $0.id == id }
            state = rows.isEmpty ? .empty : .loaded
        } catch {
            errorMessage = error.userMessage
        }
    }

    func didSelect(_ id: Int) {
        router.navigate(.screen(.detail(movieID: id)))
    }
}
