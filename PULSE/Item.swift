//
//  Item.swift
//  PULSE
//
//  Created by Achraf Arabi on 30/4/2026.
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
