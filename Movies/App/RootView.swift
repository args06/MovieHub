//
//  RootView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct RootView: View {
    @State private var router = AppRouter()

    var body: some View {
        NavigationStack(path: $router.path) {
            DashboardView(presenter: DashboardPresenter(router: router))
                .navigationDestination(for: MovieScreen.self, destination: destination)
        }
    }

    @ViewBuilder
    private func destination(_ screen: MovieScreen) -> some View {
        switch screen {
        case .genres:
            GenreListView(presenter: GenreListPresenter(router: router))
        case .movies(let genre):
            MovieListView(presenter: MovieListPresenter(genre: genre, router: router))
        case .detail(let movieID):
            MovieDetailView(presenter: MovieDetailPresenter(movieID: movieID, router: router))
        case .reviews(let movieID):
            ReviewsView(presenter: ReviewsPresenter(movieID: movieID))
        case .cast(let movieID):
            CastListView(presenter: CastListPresenter(movieID: movieID))
        case .trailer(let videoKey):
            TrailerView(presenter: TrailerPresenter(videoKey: videoKey))
        case .favorites:
            FavoritesView(presenter: FavoritesPresenter(router: router))
        case .profile:
            ProfileView(presenter: ProfilePresenter())
        }
    }
}
