//
//  UserViewModel.swift
//  pma-lab-13-fso
//
//  Created by Tecsup on 8/06/26.
//

import Foundation
import Combine

class UserViewModel: ObservableObject {
    
    @Published var users: [AppUser] = []
    @Published var searchText: String = "" // <--- NUEVO
    
    // NUEVA PROPIEDAD COMPUTADA
    var filteredUsers: [AppUser] {
        if searchText.isEmpty {
            return users
        } else {
            return users.filter { user in
                user.name.lowercased().contains(searchText.lowercased())
            }
        }
    }
    
    func fetchUsers() {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/users") else {
            print("URL inválida")
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let data = data {
                do {
                    let decodedUsers = try JSONDecoder().decode([AppUser].self, from: data)
                    DispatchQueue.main.async {
                        self.users = decodedUsers
                    }
                } catch {
                    print("Error al decodificar: \(error)")
                }
            } else if let error = error {
                print("Error de red: \(error)")
            }
        }.resume()
    }
}

struct User: Codable, Identifiable {
    let id: Int
    let name: String
}
