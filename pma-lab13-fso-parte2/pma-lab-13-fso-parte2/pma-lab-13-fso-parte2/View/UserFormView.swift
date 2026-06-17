//
//  UserFormView.swift
//  pma-lab-13-fso-parte2
//
//  Created by Tecsup on 8/06/26.
//

import SwiftUI

struct UserForm: View {
    @Environment(\.dismiss) var dismiss // Forma moderna de cerrar la vista
    
    @State var name: String
    @State var email: String
    var isEditing: Bool
    var onSubmit: (String, String) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                TextField("Nombre", text: $name)
                
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none) // Recomendado para emails
                    .disableAutocorrection(true)
            }
            .navigationTitle(isEditing ? "Editar Usuario" : "Nuevo Usuario")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        onSubmit(name, email)
                        dismiss() // Cierra la vista después de guardar
                    }
                }
            }
        }
    }
}
