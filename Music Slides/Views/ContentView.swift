//
//  ContentView.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/8/25.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("loginRequired") private var loginRequired: Bool = false
    
    @EnvironmentObject var apiService: APIService
    
    @State private var showRegisterView = false
    @State private var showLoginView = false
    @State private var selectedHymnalID: Int? = -1
    @State private var selectedHymn: Int?
    var body: some View {
        NavigationSplitView(sidebar: {
            SidebarView(selectedHymnalID: $selectedHymnalID)
        }, content: {
            HymnVerseListView(selectedHymn: $selectedHymn, currentHymnal: $selectedHymnalID)
        }, detail: {
            HymnDetailView(hymnID: $selectedHymn)
        })
    }
}

#Preview {
    ContentView()
}
