//
//  HymnVerseListView.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/23/25.
//

import SwiftUI

struct HymnVerseListView: View {
    @AppStorage("Token") private var token: String?
    @AppStorage("BaseURL") private var baseURL: String = "http://127.0.0.1:8500"
    @State var hymns: [Hymn] = []
    @State private var isLoading: Bool = false
    @State private var error: String?
    @Binding var selectedHymn: Int?
    @Binding var currentHymnal: Int?
    
    @State private var showNewHymnForm: Bool = false
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView()
                    .progressViewStyle(.circular)
            } else if !hymns.isEmpty {
                List(selection: $selectedHymn) {
                    ForEach(hymns) { hymn in
                        Section(hymn.title) {
                            HStack {
                                if let url = URL(string: hymn.title_slide ?? "") {
                                    AsyncImage(url: url) { image in
                                        image
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                    } placeholder: {
                                        ProgressView()
                                    }
                                    .frame(width: 200, height: 120)
                                    .padding(Edge.Set([.leading, .trailing]), 8)
                                }
                                VStack {
                                    Text(hymn.written_by ?? "")
                                }
                            }
                            ForEach(hymn.verses) { verse in
                                if verse.verse_number > 0 {
                                    Text("Verse: \(verse.verse_number)")
                                        .tag(0)
                                } else {
                                    Text("Chorus")
                                        .tag(0)
                                }
                            }
                        }
                    }
                }
                .listStyle(.sidebar)
                .toolbar {
                    ToolbarItem {
                        Button("New Hymn", systemImage: "plus") {
                            showNewHymnForm = true
                        }
                    }
                }
            } else if let error {
                Text(error)
            } else {
                Text("No hymns available.")
                Button("Add New Hymn", systemImage: "plus") {
                    showNewHymnForm = true
                }
            }
        }
        .sheet(isPresented: $showNewHymnForm) {
            HymnFormView(hymnal: currentHymnal)
        }
        .task(id: currentHymnal) {
            await loadHymns()
        }
        .refreshable {
            await loadHymns()
        }
    }
    
    private func loadHymns() async {
        guard let token else { return }
        isLoading = true
        do {
            hymns = try await HymnAPI.getHymns(baseURL: baseURL, token: token, hymnalID: currentHymnal)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    @Previewable @State var hymns: [Hymn] = []
    @Previewable @State var selectedHymn: Int?
    @Previewable @State var currentHymnal: Int?
    HymnVerseListView(hymns: hymns,
                 selectedHymn: $selectedHymn,
                 currentHymnal: $currentHymnal)
}
