//
//  ProfileHeaderView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct ProfileHeaderView: View {
    let name: String
    let role: String

    var body: some View {
        Group {
            Image("photo")
                .resizable()
                .scaledToFill()
                .frame(width: 200, height: 200)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.accentColor, lineWidth: 4))
                .shadow(radius: 7)
                .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(name).font(.title2.bold()).multilineTextAlignment(.center)
                Text(role).font(.headline).foregroundStyle(.secondary)
            }
        }
    }
}
