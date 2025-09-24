//
//  Slide.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/20/25.
//

import Foundation

struct Slide: Codable, Identifiable, Hashable {
    var id: Int = -1
    var number: Int
    var image: String?
    var verse: Int
    var imageData: Data?
    
    enum CodingKeys: String, CodingKey {
        case id
        case number
        case image = "slide_image"
        case verse
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(Int.self, forKey: .id)
        self.number = try container.decode(Int.self, forKey: .number)
        self.image = try container.decode(String.self, forKey: .image)
        self.verse = try container.decode(Int.self, forKey: .verse)
    }
    
    init(number: Int, imageData: Data, verse: Int) {
        self.number = number
        self.imageData = imageData
        self.verse = verse
    }
    
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.number, forKey: .number)
        try container.encode(self.imageData, forKey: .image)
        try container.encode(self.verse, forKey: .verse)
    }
}

