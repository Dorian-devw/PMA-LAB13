//
//  User.swift
//  pma-lab-13-fso
//
//  Created by Tecsup on 8/06/26.
//

import Foundation

struct AppUser: Codable, Identifiable {
    let id: Int
    let name: String
    let email: String
}
