//
//  Hymnal.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/8/25.
//

import Foundation

struct Hymnal: Codable, Identifiable, Hashable {
    var id: Int
    var title: String
    
    init(id: Int, title: String) {
        self.id = id
        self.title = title
    }
}
