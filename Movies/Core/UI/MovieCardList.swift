//
//  MovieCardList.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct MovieCardList: View {
    let rows: [MovieRowData]
    let footer: PaginationFooter
    let onSelect: @MainActor (Int) -> Void
    let onAppear: @MainActor (Int) async -> Void
    let onRetry: @MainActor () async -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(rows) { row in
                    Button { onSelect(row.id) } label: {
                        MovieRowView(row: row)
                    }
                    .buttonStyle(.plain)
                    .task { await onAppear(row.id) }
                }
                PaginationFooterView(footer: footer, onRetry: onRetry)
            }
            .padding()
        }
    }
}
