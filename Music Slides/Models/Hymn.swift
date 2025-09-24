//
//  Hymn.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/8/25.
//

import Foundation

struct Hymn: Codable, Identifiable, Hashable {
    static func == (lhs: Hymn, rhs: Hymn) -> Bool {
        lhs.id == rhs.id
    }

    var id: Int
    var title: String
    var written_by: String?
    var translation_by: String?
    var music_by: String?
    var tune_name: String?
    var year: Int?
    var key: CommonKeys
    var title_slide: String?
    var hymnal: Int?
    var hymn_number: Int?
    var verses: [Verse] = []
    
    init(id: Int,
         title: String = "Uknown Hymn",
         written_by: String = "Some Person",
         translation_by: String = "",
         music_by: String = "",
         tune_name: String = "",
         year: Int? = nil,
         key: CommonKeys = .C,
         title_image_url: String? = nil,
         hymnal: Int = 0,
         hymn_number: Int = 1) {
        self.title = title
        self.written_by = written_by
        if translation_by.isEmpty { self.translation_by = nil }
        else { self.translation_by = translation_by }
        if music_by.isEmpty { self.music_by = nil }
        else { self.music_by = music_by }
        if tune_name.isEmpty { self.tune_name = nil }
        else { self.tune_name = tune_name }
        self.year = year
        self.key = key
        self.title_slide = title_image_url
        self.hymnal = hymnal
        self.hymn_number = hymn_number
        self.id = id
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case written_by
        case translation_by
        case music_by = "tune_by"
        case tune_name
        case year
        case key
        case title_slide
        case hymn_number = "song_number"
        case hymnal
        case verses
    }
    
    init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(Int.self, forKey: .id)
        title = try values.decode(String.self, forKey: .title)
        written_by = try values.decode(String.self, forKey: .written_by)
        translation_by = try values.decodeIfPresent(String.self, forKey: .translation_by)
        music_by = try values.decodeIfPresent(String.self, forKey: .music_by)
        tune_name = try values.decodeIfPresent(String.self, forKey: .tune_name)
        year = try values.decodeIfPresent(Int.self, forKey: .year)
        key = try values.decodeIfPresent(CommonKeys.self, forKey: .key) ?? .Unknown
        title_slide = try values.decodeIfPresent(String.self, forKey: .title_slide)
        hymn_number = try values.decodeIfPresent(Int.self, forKey: .hymn_number)
        hymnal = try values.decodeIfPresent(Int.self, forKey: .hymnal)
        verses = try values.decodeIfPresent([Verse].self, forKey: .verses) ?? []
    }
    
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(title, forKey: .title)
        try container.encodeIfPresent(written_by, forKey: .written_by)
        try container.encodeIfPresent(translation_by, forKey: .translation_by)
        try container.encodeIfPresent(music_by, forKey: .music_by)
        try container.encodeIfPresent(tune_name, forKey: .tune_name)
        try container.encodeIfPresent(year, forKey: .year)
        try container.encode(key, forKey: .key)
        try container.encode(hymn_number, forKey: .hymn_number)
        try container.encode(hymnal, forKey: .hymnal)
    }
}

enum CommonKeys: String, CodingKey, Codable, Identifiable, CaseIterable {
    var id: String { rawValue }
    
    case Unknown = "Unknown"

    case C = "C"
    case D = "D"
    case E = "E"
    case F = "F"
    case G = "G"
    case A = "A"
    case B = "B"
    case B_Flat = "Bb"
    case F_Sharp = "F#"
    case C_Sharp = "C#"
    case A_Flat = "Ab"
    case E_Flat = "Eb"
    
    case C_Minor = "C Minor"
    case D_Minor = "D Minor"
    case E_Minor = "E Minor"
    case F_Minor = "F Minor"
    case G_Minor = "G Minor"
    case A_Minor = "A Minor"
    case B_Minor = "B Minor"
    case B_Flat_Minor = "Bb Minor"
    case F_Sharp_Minor = "F# Minor"
    case C_Sharp_Minor = "C# Minor"
    case A_Flat_Minor = "Ab Minor"
    case E_Flat_Minor = "Eb Minor"
    
}

struct titleSlide: Codable {
    let id: Int
    let imageData: Data
    
    enum CodingKeys: String, CodingKey {
        case id
        case imageData
    }
    
    init(id: Int, imageData: Data) {
        self.id = id
        self.imageData = imageData
    }
}
