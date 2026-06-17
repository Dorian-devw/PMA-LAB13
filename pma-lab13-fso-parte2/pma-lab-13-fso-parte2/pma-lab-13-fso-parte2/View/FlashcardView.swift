//
//  FlashcardView.swift
//  pma-lab-13-fso-parte2
//
//  Created by Tecsup on 8/06/26.
//

import SwiftUI

struct FlashcardView: View {
    @StateObject var viewModel = FlashcardViewModel() // Conectamos con el cerebro
    @State private var topic: String = ""
    @State private var isFlipped: Bool = false // Controla si la tarjeta muestra pregunta o respuesta
    @State private var currentIndex: Int = 0 // Para saber qué tarjeta estamos viendo
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                
                // --- SECCIÓN DE ENTRADA ---
                HStack {
                    TextField("¿Qué quieres estudiar hoy?", text: $topic)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                    
                    Button {
                        Task {
                            await viewModel.generateFlashcards(from: topic)
                            isFlipped = false // Resetear giro al cargar nuevas
                            currentIndex = 0
                        }
                    } label: {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .padding(10)
                            .background(Color.blue.opacity(0.2))
                            .clipShape(Circle())
                    }
                    .disabled(viewModel.isLoading || topic.isEmpty)
                }
                .padding(.top)

                // --- ESTADO DE CARGA ---
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("La IA está pensando...")
                        .font(.headline)
                    Spacer()
                }
                // --- ERROR ---
                else if let error = viewModel.errorMessage {
                    Spacer()
                    Text(error)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                }
                // --- LISTA DE TARJETAS (Si hay tarjetas) ---
                else if !viewModel.cards.isEmpty {
                    
                    let currentCard = viewModel.cards[currentIndex]
                    
                    Spacer()
                    
                    // LA TARJETA CON EFECTO 3D
                    // LA TARJETA CON EFECTO 3D
                    ZStack {

                        // Frente (Pregunta)
                        CardView(
                            text: currentCard.question,
                            color: .white
                        )
                        .opacity(isFlipped ? 0 : 1)

                        // Reverso (Respuesta)
                        CardView(
                            text: currentCard.answer,
                            color: .blue
                        )
                        .rotation3DEffect(
                            .degrees(180),
                            axis: (x: 0, y: 1, z: 0)
                        )
                        .opacity(isFlipped ? 1 : 0)
                    }
                    .frame(height: 350)
                    .padding(.horizontal, 30)
                    .rotation3DEffect(
                        .degrees(isFlipped ? 180 : 0),
                        axis: (x: 0, y: 1, z: 0)
                    )
                    .animation(.easeInOut(duration: 0.6), value: isFlipped)
                    .onTapGesture {
                        isFlipped.toggle()
                    }
                    
                    // CONTROLES DE NAVEGACIÓN
                    HStack(spacing: 50) {
                        Button(action: {
                            if currentIndex > 0 {
                                currentIndex -= 1
                                isFlipped = false
                            }
                        }) {
                            Image(systemName: "arrow.left.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(currentIndex == 0 ? .gray : .blue)
                        }
                        .disabled(currentIndex == 0)

                        Text("\(currentIndex + 1) / \(viewModel.cards.count)")
                            .font(.headline)

                        Button(action: {
                            if currentIndex < viewModel.cards.count - 1 {
                                currentIndex += 1
                                isFlipped = false
                            }
                        }) {
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(currentIndex == viewModel.cards.count - 1 ? .gray : .blue)
                        }
                        .disabled(currentIndex == viewModel.cards.count - 1)
                    }
                    .padding(.bottom, 30)
                    
                    Spacer()
                    
                } else {
                    // ESTADO VACÍO
                    Spacer()
                    VStack(spacing: 10) {
                        Image(systemName: "book.closed")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("Escribe un tema para generar tus tarjetas")
                            .foregroundColor(.gray)
                    }
                    Spacer()
                }
            }
            .navigationTitle("Flashcard AI ✨")
        }
    }
}

// Subvista para que el código sea limpio
struct CardView: View {
    let text: String
    let color: Color
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25)
                .fill(color)
                .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
            
            Text(text)
                .font(.title2)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .padding(30)
        }
    }
}

#Preview {
    FlashcardView()
}
