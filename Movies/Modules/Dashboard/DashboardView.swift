//
//  DashboardView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct DashboardView: View {
    @State private var presenter: DashboardPresenter

    init(presenter: DashboardPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        @Bindable var presenter = presenter
        let query = presenter.normalizedQuery
        StateView(state: presenter.state, emptyMessage: presenter.emptyMessage,
                  retry: { Task { await presenter.load() } }) {
            MovieCardList(rows: presenter.rows, footer: presenter.footer,
                          onSelect: presenter.didSelect, onAppear: presenter.willDisplay,
                          onRetry: presenter.retryNextPage)
        }
        .navigationTitle("Movies")
        .searchable(text: $presenter.searchText, prompt: "Search movies...")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: presenter.didTapGenres) {
                    Label("Genres", systemImage: "square.grid.2x2")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: presenter.didTapFavorites) {
                    Label("Favorites", systemImage: "heart.fill")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: presenter.didTapProfile) {
                    Label("Profile", systemImage: "person.circle.fill")
                }
            }
        }
        .task(id: query) { await presenter.searchChanged(to: query) }
        .refreshable { await presenter.refresh() }
    }
}
