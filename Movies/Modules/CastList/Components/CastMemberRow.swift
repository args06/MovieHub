//
//  CastMemberRow.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct CastMemberRow: View {
    let member: MovieCastMember

    var body: some View {
        HStack(spacing: 16) {
            MediaImage(url: ImageURL.profile(member.person.profilePath), placeholderSymbol: "person.fill")
                .frame(width: 64, height: 85)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(member.person.name).font(.headline)
                if !member.character.isEmpty {
                    Text(member.character).font(.subheadline).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
        .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}
