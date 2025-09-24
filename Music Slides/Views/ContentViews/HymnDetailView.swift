//
//  HymnDetailView.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/18/25.
//

import SwiftUI

struct HymnDetailView: View {
    @Environment(\.openWindow) var openWindow
    @AppStorage("Token") private var token: String?
    @AppStorage("BaseURL") private var baseURL: String = "http://127.0.0.1:8500"
    @Binding var hymnID: Int?
    @State var hymn: Hymn?
    @State var hymnalTitle: String?
    
    @State var isLoading: Bool = false
    @State var error: String?
    var body: some View {
        Form {
            if hymn == nil {
                Text("Loading...")
            } else if let error {
                Text(error)
            } else if let hymn {
                Section {
                    Text(hymn.title)
                        .font(Font.largeTitle.weight(.bold))
                }
                Section {
                    ImageItem(url: hymn.title_slide ?? "",
                              errorMessage: "Add Title Slide",
                              withButton: true)
                }
                
                Section("Hymn Information") {
                    if let written_by = hymn.written_by {
                        DetailListItem(title: "Written by:", text: written_by)
                    }
                    if let translation_by = hymn.translation_by {
                        DetailListItem(title: "translation_by:", text: translation_by)
                    }
                    if let music_by = hymn.music_by {
                        DetailListItem(title: "Music by:", text: music_by)
                    }
                    if let tune_name = hymn.tune_name {
                        DetailListItem(title: "tune:", text: tune_name)
                    }
                    if let year = hymn.year {
                        DetailListItem(title: "Year:", text: String(year))
                    }
                    
                    DetailListItem(title: "Key:", text: hymn.key.stringValue)
                    
                    if let title = hymnalTitle, let number = hymn.hymn_number {
                        Text(title + " \(number)")
                    }
                }
                if !hymn.verses.isEmpty {
                    Section("Lyrics") {
                        ForEach(hymn.verses, id: \.id) { verse in
                            VStack {
                                if verse.verse_number != -1 {
                                    Text("Verse \(verse.verse_number)")
                                        .font(.title2)
                                    Text(verse.text)
                                } else {
                                    Text("Chorus")
                                        .font(.title2)
                                    Text(verse.text)
                                }
                            }
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .toolbar {
            ToolbarItem {
                Button("Show Hymn Slides") {
                    if let hymnID {
                        openWindow(id: "hymn_slides", value: hymnID)
                    }
                }.disabled(hymn == nil)
            }
        }
        .task(id: hymnID) {
            await fetchHymn()
            await getHymnalTitle()
        }
        .refreshable {
            await fetchHymn()
        }
    }
    
    private func fetchHymn() async {
        error = nil
        hymn = nil
        guard let token, let hymnID else {
            return
        }
        isLoading = true
        do {
            hymn = try await HymnAPI.getHymn(baseURL: baseURL, token: token, hymnID: hymnID)
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    private func getHymnalTitle() async {
        return
    }
    
    private func fetchSlides() async {
        
    }
}

#Preview {
    @Previewable @State var hymnID:Int? = 1
    HymnDetailView(hymnID: $hymnID)
}

struct DetailListItem: View {
    @State var title: String
    @State var text: String
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(text)
        }.padding(Edge.Set([.leading, .trailing]), 16)
    }
}

struct ImageItem: View {
    @State var url: String
    @State var errorMessage: String
    @State var withButton: Bool = false
    var body: some View {
        HStack {
            Spacer()
            if let image_url = URL(string: url) {
                AsyncImage(url: image_url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 400, height: 240)
                .padding(Edge.Set([.leading, .trailing]), 8)
            } else {
                Text(errorMessage)
                if withButton {
                    Button("Add Title Slide", systemImage: "plus") {
                        
                    }
                }
            }
            Spacer()
        }
    }
}
