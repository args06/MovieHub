//
//  MovieDetailView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct MovieDetailView: View {
    @State private var presenter: MovieDetailPresenter

    init(presenter: MovieDetailPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        StateView(state: presenter.state, emptyMessage: "Movie not found",
                  retry: { Task { await presenter.load() } }, loadingKind: .detail) {
            if let data = presenter.viewData { MovieDetailContentView(data: data, presenter: presenter) }
        }
        .navigationTitle(presenter.viewData?.title ?? "Movie")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: presenter.toggleFavorite) {
                    Image(systemName: presenter.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(presenter.isFavorite ? Color.red : Color.secondary)
                }
                .accessibilityLabel(presenter.isFavorite ? "Remove from favorites" : "Add to favorites")
                .disabled(presenter.state != .loaded)
            }
        }
        .task { await presenter.load() }
        .onAppear { presenter.refreshFavorite() }
        .alert("Couldn't update favorites", isPresented: Binding(
            get: { presenter.favoriteError != nil },
            set: { if !$0 { presenter.favoriteError = nil } }
        )) {
            Button("OK", role: .cancel) { presenter.favoriteError = nil }
        } message: {
            Text(presenter.favoriteError ?? "")
        }
    }
}
