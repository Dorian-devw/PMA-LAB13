//
//  FlashcardViewModel.swift
//  pma-lab-13-fso-parte2
//
//  Created by Tecsup on 8/06/26.
//

import Foundation
import Combine

@MainActor
class FlashcardViewModel: ObservableObject {
    
    // 1. Propiedades observables para la Vista
    @Published var cards: [Flashcard] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    // 2. Configuración de la API (Usa tu Key aquí)
    private let apiKey = "sk-d966237d45a44c12810515f6c59ec935"
    private let apiUrl = "http://192.168.17.11:3000/api/chat/completions"
    
    // 3. Función principal para generar las tarjetas
    func generateFlashcards(from topic: String) async {
        isLoading = true
        errorMessage = nil
        cards = [] // Limpiamos tarjetas anteriores
        
        // El "Prompt Maestro" que obliga a la IA a responder en JSON
        let systemPrompt = """
        Actúa como un experto pedagogo. El usuario te proporcionará un tema o un texto. 
        Tu tarea es generar un conjunto de flashcards de estudio de alta calidad. 
        Debes responder ÚNICAMENTE con un objeto JSON que contenga un array llamado 'cards'. 
        Cada objeto dentro del array debe tener 'question' (la pregunta) y 'answer' (la respuesta). 
        No incluyas texto introductorio, ni explicaciones, ni bloques de código markdown (```json). 
        Solo el JSON puro. 
        Formato esperado: { "cards": [ {"question": "...", "answer": "..."}, ... ] }
        """
        
        // Construcción del cuerpo de la petición (Cuerpo típico de una API de LLM)
        let body: [String: Any] = [
            "model": "google/gemma-4-26B-A4B-it", // Nombre exacto del modelo en Open WebUI
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": "Genera flashcards sobre: \(topic)"]
            ],
            "temperature": 0.7
        ]
        
        guard let url = URL(string: apiUrl) else {
            errorMessage = "Error de URL"
            isLoading = false
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Verificamos si la respuesta del servidor es correcta
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NSError(domain: "API Error", code: 0, userInfo: [NSLocalizedDescriptionKey: "No es una respuesta HTTP válida"])
            }

            print("---> CÓDIGO DE ESTADO HTTP DEL SERVIDOR: \(httpResponse.statusCode)")

            // Si no es un estado 200, lanzamos error inmediatamente
            guard httpResponse.statusCode == 200 else {
                throw NSError(domain: "API Error", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "Error en la respuesta del servidor"])
            }
            
            // 4. El proceso de decodificación
            try decodificarRespuestaDeIA(data: data)
            
        } catch {
            print("Error en FlashcardViewModel: \(error)")
            errorMessage = "No se pudieron generar las tarjetas. Inténtalo de nuevo."
        }
        
        isLoading = false
    }
    
    // Función auxiliar para manejar la respuesta estructurada de Open WebUI
    // Función auxiliar para manejar la respuesta estructurada de Open WebUI
    private func decodificarRespuestaDeIA(data: Data) throws {
        let decoder = JSONDecoder()
        
        // Estructura oficial compatible con la respuesta JSON de Open WebUI / OpenAI
        struct APIResponse: Codable {
            struct Choice: Codable {
                struct Message: Codable {
                    let role: String
                    let content: String
                }
                let message: Message
                let finish_reason: String?
            }
            let choices: [Choice]
        }
        
        // Paso A: Decodificar la respuesta de Open WebUI
        let apiResult = try decoder.decode(APIResponse.self, from: data)
        
        guard let rawContent = apiResult.choices.first?.message.content else {
            throw NSError(
                domain: "DecodingError",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "No se encontró contenido en la respuesta"]
            )
        }
        
        print("---> TEXTO DEVUELTO POR LA IA:")
        print(rawContent)
        
        // Paso B: Limpiar markdown si existe
        var cleanJSON = rawContent.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if cleanJSON.hasPrefix("```json") {
            cleanJSON = cleanJSON.replacingOccurrences(of: "```json", with: "")
        }
        
        if cleanJSON.hasPrefix("```") {
            cleanJSON = cleanJSON.replacingOccurrences(of: "```", with: "")
        }
        
        if cleanJSON.hasSuffix("```") {
            cleanJSON = cleanJSON.replacingOccurrences(of: "```", with: "")
        }
        
        cleanJSON = cleanJSON.trimmingCharacters(in: .whitespacesAndNewlines)
        
        print("---> JSON LIMPIO:")
        print(cleanJSON)
        
        // Paso C: Convertir String -> Data
        guard let jsonData = cleanJSON.data(using: .utf8) else {
            throw NSError(
                domain: "DecodingError",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "No se pudo convertir el JSON a Data"]
            )
        }
        
        // Paso D: Decodificar las flashcards
        let flashcardResponse = try decoder.decode(
            FlashcardResponse.self,
            from: jsonData
        )
        
        // Paso E: Actualizar la UI
        self.cards = flashcardResponse.cards
        
        if self.cards.isEmpty {
            throw NSError(
                domain: "DecodingError",
                code: 3,
                userInfo: [NSLocalizedDescriptionKey: "La IA no devolvió tarjetas"]
            )
        }
        
        print("---> TARJETAS GENERADAS: \(self.cards.count)")
    }
}
