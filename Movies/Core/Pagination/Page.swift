//
//  Page.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

struct Page<Item: Sendable>: Sendable {
    let items: [Item]
    let page: Int
    let totalPages: Int

    func map<Mapped: Sendable>(_ transform: (Item) -> Mapped) -> Page<Mapped> {
        Page<Mapped>(items: items.map(transform), page: page, totalPages: totalPages)
    }

    var hasMore: Bool { page < totalPages }
}
