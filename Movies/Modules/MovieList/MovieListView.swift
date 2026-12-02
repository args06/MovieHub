//
//  MovieListView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct MovieListView: View {
    @State private var presenter: MovieListPresenter

    init(presenter: MovieListPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        StateView(state: presenter.state,
                  emptyMessage: "No movies in this genre",
                  retry: { Task { await presenter.load() } }) {
            MovieCardList(rows: presenter.rows, footer: presenter.footer,
                          onSelect: presenter.didSelect, onAppear: presenter.willDisplay,
                          onRetry: presenter.retryNextPage)
        }
        .navigationTitle(presenter.title)
        .navigationBarTitleDisplayMode(.inline)
        .task { await presenter.load() }
        .refreshable { await presenter.refresh() }
    }
}
