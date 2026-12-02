//
//  ReviewRowView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct ReviewRowView: View {
    let row: ReviewRowData
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(row.author).font(.headline)
                Spacer()
                if let rating = row.rating { Text(rating).font(.subheadline) }
            }
            if let date = row.date {
                Text(date).font(.caption).foregroundStyle(.secondary)
            }
            Text(row.content).lineLimit(expanded ? nil : 6)
            if row.content.count > 280 {
                Button(expanded ? "Show less" : "Read more") { expanded.toggle() }
                    .font(.subheadline)
                    .buttonStyle(.borderless)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
    }
}
