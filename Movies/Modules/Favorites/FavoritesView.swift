//
//  FavoritesView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct FavoritesView: View {
    @State private var presenter: FavoritesPresenter

    init(presenter: FavoritesPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        StateView(state: presenter.state, emptyMessage: "No favorite movies yet", retry: presenter.load) {
            List(presenter.rows) { row in
                Button { presenter.didSelect(row.id) } label: { MovieRowView(row: row) }
                    .buttonStyle(.plain)
                    .listRowSeparator(.hidden)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) { presenter.remove(row.id) } label: {
                            Label("Remove", systemImage: "heart.slash")
                        }
                    }
            }
            .listStyle(.plain)
        }
        .navigationTitle("Favorites")
        .onAppear { presenter.load() }
        .refreshable { presenter.load() }
        .alert("Couldn't update favorites", isPresented: Binding(
            get: { presenter.errorMessage != nil },
            set: { if !$0 { presenter.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { presenter.errorMessage = nil }
        } message: {
            Text(presenter.errorMessage ?? "")
        }
    }
}
