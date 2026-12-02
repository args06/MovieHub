//
//  MovieWatchAvailability.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct WatchProvider: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    let logoPath: String?
    let priority: Int
}

enum WatchProviderKind: String, CaseIterable, Identifiable, Sendable {
    case streaming = "Subscription"
    case free = "Free"
    case ads = "With ads"
    case rent = "Rent"
    case buy = "Buy"

    var id: Self { self }
}

struct WatchProviderGroup: Identifiable, Sendable {
    let kind: WatchProviderKind
    let providers: [WatchProvider]

    var id: WatchProviderKind { kind }
}

struct MovieWatchAvailability: Sendable {
    let region: String
    let link: URL?
    let groups: [WatchProviderGroup]

    var isEmpty: Bool { groups.isEmpty }
}
