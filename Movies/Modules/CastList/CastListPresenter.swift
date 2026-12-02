//
//  CastListPresenter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Observation

@MainActor @Observable
final class CastListPresenter {
    private let movieID: Int
    @ObservationIgnored @Inject private var interactor: any MovieCreditsInteracting
    private let cast = DetailSection<[MovieCastMember]>()

    init(movieID: Int, interactor: (any MovieCreditsInteracting)? = nil) {
        self.movieID = movieID
        _interactor = Inject(interactor)
    }

    var state: LoadState { cast.state }
    var members: [MovieCastMember] { cast.value ?? [] }

    func load() async {
        await cast.load(fetch: {
            try await self.interactor.fetchCredits(movieID: self.movieID).cast
        }, isEmpty: { $0.isEmpty })
    }
}
