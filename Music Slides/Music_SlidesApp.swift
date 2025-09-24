//
//  Music_SlidesApp.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/8/25.
//
import Foundation
import SwiftUI

@main
struct Music_SlidesApp: App {
    @StateObject var apiHelper = APIService()
    var body: some Scene {
        WindowGroup {
            ContentView()
        }.environmentObject(apiHelper)
        
        WindowGroup(id: "hymn_slides", for: Int.self) { $hymnID in
            if let hymnID = hymnID {
                HymnSlidesView(hymnID: hymnID)
            } else {
                Text("No Hymn Selected")
                    .frame(minWidth: 300, minHeight: 200)
            }
        }
        .handlesExternalEvents(matching: ["hymn_slides"])
        
        WindowGroup(id: "song_presentation") {
            
        }
    }
}
