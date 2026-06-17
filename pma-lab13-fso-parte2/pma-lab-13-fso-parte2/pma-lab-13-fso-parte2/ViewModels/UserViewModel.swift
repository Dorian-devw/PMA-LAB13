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
    @Published var searchText: String = ""

    // Propiedad computada para el filtrado
    var filteredUsers: [AppUser] {
        if searchText.isEmpty {
            return users
        } else {
            return users.filter { user in
                user.name.lowercased().contains(searchText.lowercased())
            }
        }
    }

    // GET: Obtener todos los usuarios
    func fetchUsers() async {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/users") else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decodedUsers = try JSONDecoder().decode([AppUser].self, from: data)
            
            await MainActor.run {
                self.users = decodedUsers
            }
        } catch {
            print("Error fetching users: \(error)")
        }
    }

    // POST: Crear un nuevo usuario
    func createUser(name: String, email: String) async {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/users") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let newUser = AppUser(id: 0, name: name, email: email) // El id 0 lo ignora el servidor
        
        do {
            request.httpBody = try JSONEncoder().encode(newUser)
            let (data, _) = try await URLSession.shared.data(for: request)
            let createdUser = try JSONDecoder().decode(AppUser.self, from: data)
            
            await MainActor.run {
                self.users.append(createdUser)
            }
        } catch {
            print("Error creating user: \(error)")
        }
    }

    // UPDATE
    func updateUser(user: AppUser) async {
        // 1. Asegurar que la URL es válida
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/users/\(user.id)") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            // 2. Codificar el usuario
            request.httpBody = try JSONEncoder().encode(user)
            
            // 3. Realizar la petición
            let (_, _) = try await URLSession.shared.data(for: request)
            
            // 4. Actualizar la UI en el hilo principal
            await MainActor.run {
                if let index = self.users.firstIndex(where: { $0.id == user.id }) {
                    self.users[index] = user
                    print("Usuario actualizado localmente.")
                } else {
                    print("Usuario no encontrado para actualizar.")
                }
            }
        } catch {
            print("Error updating user: \(error)")
        }
    }

    // DELETE
    func deleteUser(id: Int) async {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/users/\(id)") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        do {
            let (_, _) = try await URLSession.shared.data(for: request)
            
            await MainActor.run {
                // Asegúrate de que el ID del usuario sea String para que esto no falle
                self.users.removeAll { $0.id == id }
                print("Usuario eliminado localmente (simulado)")
            }
        } catch {
            print("Error deleting user: \(error)")
        }
    }
}
