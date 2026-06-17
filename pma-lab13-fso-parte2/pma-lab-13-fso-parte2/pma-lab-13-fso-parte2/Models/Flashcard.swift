//
//  Flashcard.swift
//  pma-lab-13-fso-parte2
//
//  Created by Tecsup on 8/06/26.
//

// Models/Flashcard.swift
import Foundation

struct FlashcardResponse: Codable {
    let cards: [Flashcard]
}

struct Flashcard: Codable, Identifiable {
    let id = UUID()
    let question: String
    let answer: String

    enum CodingKeys: String, CodingKey {
        case question, answer
    }
}
