//
//  GenreListPresenter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Observation

@MainActor @Observable
final class GenreListPresenter {
    private(set) var state: LoadState = .idle
    private(set) var genres: [Genre] = []

    @ObservationIgnored private let loadTask = ViewLoadTask()
    @ObservationIgnored @Inject private var interactor: GenreListInteracting
    private let router: any Routing

    init(interactor: (any GenreListInteracting)? = nil, router: any Routing) {
        _interactor = Inject(interactor)
        self.router = router
    }

    func load() async {
        guard state != .loaded, state != .empty else { return }
        await loadTask.run {
            self.state = .loading
            do {
                let genres = try await self.interactor.fetchGenres()
                try Task.checkCancellation()
                self.genres = genres
                self.state = genres.isEmpty ? .empty : .loaded
            } catch {
                self.state = Task.isCancelled ? .idle : .failed(error.userMessage)
            }
        }
    }

    func didSelect(_ genre: Genre) {
        router.navigate(.screen(.movies(genre: genre)))
    }
}
