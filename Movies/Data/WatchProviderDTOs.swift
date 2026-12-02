//
//  WatchProviderDTOs.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct WatchProvidersDTO: Decodable, Sendable {
    let results: [String: RegionalWatchProvidersDTO]
}

struct RegionalWatchProvidersDTO: Decodable, Sendable {
    let link: URL?
    let flatrate: [WatchProviderDTO]?
    let free: [WatchProviderDTO]?
    let ads: [WatchProviderDTO]?
    let rent: [WatchProviderDTO]?
    let buy: [WatchProviderDTO]?
}

struct WatchProviderDTO: Decodable, Sendable {
    let providerId: Int
    let providerName: String
    let logoPath: String?
    let displayPriority: Int?
}
