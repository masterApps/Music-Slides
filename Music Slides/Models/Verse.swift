//
//  Verse.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/8/25.
//

import Foundation

struct Verse: Codable, Hashable, Identifiable {
    var id: Int
    var verse_number: Int = 0 // Use -1 for Chorus/Refrain
    var text: String
    var hymn: Int
    
    var active: Bool = true
    
    enum CodingKeys: String, CodingKey {
        case id
        case verse_number = "verse"
        case text
        case hymn
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(Int.self, forKey: .id)
        self.verse_number = try container.decode(Int.self, forKey: .verse_number)
        self.text = try container.decodeIfPresent(String.self, forKey: .text) ?? ""
        self.hymn = try container.decodeIfPresent(Int.self, forKey: .hymn) ?? -1
    }
}

enum VerseType: Int, Codable {
    case VERSE = 0
    case CHORUS = -1
    case BRIDGE = -2
    case REFRAIN = -3
    
}
