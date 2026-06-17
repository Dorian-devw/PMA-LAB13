//
//  Item.swift
//  pma-lab-13-fso-parte2
//
//  Created by Tecsup on 8/06/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
