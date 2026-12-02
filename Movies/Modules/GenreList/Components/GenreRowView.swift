//
//  GenreRowView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct GenreRowView: View {
    let genre: Genre

    var body: some View {
        HStack {
            Text(genre.name).font(.headline)
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(uiColor: .secondarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 12))
        .contentShape(Rectangle())
    }
}
