import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = UserViewModel()
    @State private var showingForm = false
    @State private var editingUser: AppUser? = nil
    
    // Estado para controlar la navegación a la IA
    @State private var showingFlashcards = false

    var body: some View {
        NavigationView {
            VStack {
                // Campo de búsqueda
                TextField("Buscar usuario por nombre", text: $viewModel.searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()

                // Lista de usuarios
                List(viewModel.filteredUsers) { user in
                    VStack(alignment: .leading) {
                        Text(user.name)
                            .font(.headline)
                        Text(user.email)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .swipeActions(edge: .trailing) {
                        // Botón para eliminar
                        Button(role: .destructive) {
                            Task {
                                await viewModel.deleteUser(id: user.id)
                            }
                        } label: {
                            Label("Eliminar", systemImage: "trash")
                        }

                        // Botón para editar
                        Button {
                            editingUser = user
                            showingForm = true
                        } label: {
                            Label("Editar", systemImage: "pencil")
                        }
                        .tint(.blue)
                    }
                }

                // Botón para agregar nuevo usuario
                Button("+ Agregar Usuario") {
                    editingUser = nil
                    showingForm = true
                }
                .padding()
            }
            .navigationTitle("Usuarios")
            // Toolbar para el botón de la IA
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingFlashcards.toggle()
                    } label: {
                        Image(systemName: "sparkles")
                            .font(.title3)
                    }
                }
            }
            // Abrir la pantalla de Flashcards
            .sheet(isPresented: $showingFlashcards) {
                FlashcardView()
            }
            .onAppear {
                Task {
                    await viewModel.fetchUsers()
                }
            }
            // Formulario para crear/editar
            .sheet(isPresented: $showingForm) {
                if let user = editingUser {
                    UserForm(name: user.name, email: user.email, isEditing: true) { name, email in
                        let updatedUser = AppUser(id: user.id, name: name, email: email)
                        Task {
                            await viewModel.updateUser(user: updatedUser)
                        }
                    }
                } else {
                    UserForm(name: "", email: "", isEditing: false) { name, email in
                        Task {
                            await viewModel.createUser(name: name, email: email)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
