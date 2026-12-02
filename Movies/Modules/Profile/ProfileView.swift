//
//  ProfileView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct ProfileView: View {
    let presenter: ProfilePresenter

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                ProfileHeaderView(name: presenter.name, role: presenter.role)

                VStack(alignment: .leading, spacing: 16) {
                    if let emailURL = presenter.emailURL {
                        Link(destination: emailURL) {
                            ProfileInfoRow(icon: "envelope.fill", title: "Email", value: presenter.email)
                        }
                        .buttonStyle(.plain)
                    }
                    ProfileInfoRow(icon: "location.fill", title: "Location", value: presenter.location)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(uiColor: .secondarySystemBackground),
                            in: RoundedRectangle(cornerRadius: 12))

                TMDBAttributionView()
            }
            .padding()
            .padding(.vertical, 16)
        }
        .navigationTitle("Profile")
    }
}
