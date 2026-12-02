//
//  ProfilePresenter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct ProfilePresenter {
    let name = "Muhammad Anjar Harimurti Rahadi"
    let role = "iOS Developer"
    let email = "anjarharimurti.dev@gmail.com"
    let location = "Jakarta, Indonesia"

    var emailURL: URL? { URL(string: "mailto:" + email) }
}
