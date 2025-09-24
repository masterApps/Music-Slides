//
//  HymnSlidesView.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/21/25.
//

import SwiftUI

struct HymnSlidesView: View {
    @AppStorage("Token") private var token: String?
    @AppStorage("BaseURL") private var baseURL: String = "http://127.0.0.1:8500"
    @State var verses: [Verse] = []
    @State var slides: [Int:[Slide]] = [:]
    @State var hymnID: Int?
    @State var hymn: Hymn?
    @State var isLoading: Bool = false
    @State var error: String?
    var body: some View {
        List {
            ForEach(verses, id: \.id) { verse in
                if verse.verse_number > 0 {
                    Section("Verse \(verse.verse_number)") {
                        let s = slides[verse.verse_number] ?? []
                        ForEach(s, id: \.id) { slide in
                            if let image_url = URL(string: slide.image ?? "") {
                                AsyncImage(url: image_url) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 300, height: 180)
                                .padding(Edge.Set([.leading, .trailing]), 8)
                            } else {
                                Text("No Slide Found")
                            }
                        }
                    }
                    if let s = slides[-1] {
                        ForEach(s, id: \.id) { slide in
                            if let image_url = URL(string: slide.image ?? "") {
                                AsyncImage(url: image_url) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 300, height: 180)
                                .padding(Edge.Set([.leading, .trailing]), 8)
                            } else {
                                Text("No Slide Found")
                            }
                        }
                    }
                }
            }
        }.navigationTitle(hymn?.title ?? "Loading...")
        .task {
            await fetchHymn()
            await getVerses(hymnID: hymnID ?? 0)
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
    
    private func getVerses(hymnID: Int) async {
        self.verses = []
        self.error = nil
        guard let token else {
            return
        }

        do {
            verses = try await HymnAPI.fetchVerses(baseURL: baseURL, token: token, hymnID: hymnID)
            for verse in verses {
                await getSlides(verse: verse)
            }
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    private func getSlides(verse: Verse) async {
        var verseSlides: [Slide] = []
        guard let token else {
            return
        }
        
        do {
            verseSlides = try await HymnAPI.fetchSlides(baseURL: baseURL, token: token, verseID: verse.id)
            slides[verse.verse_number] = verseSlides
        } catch {
            self.error = error.localizedDescription
        }
    }
}

#Preview {
    HymnSlidesView()
}
