//
//  SidebarView.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/18/25.
//

import SwiftUI

struct SidebarView: View {
    @AppStorage("Token") private var token: String?
    @AppStorage("BaseURL") private var baseURL: String = "http://127.0.0.1:8500"
    @EnvironmentObject var apiService: APIService
    @Binding var selectedHymnalID: Int?
    @State private var hymnals: [Hymnal] = []
    
    @State private var loading: Bool = false
    @State private var showHymnalForm = false
    @State private var errorMessage: String?
    
    var body: some View {
        Group {
            if loading {
                ProgressView()
                    .progressViewStyle(.circular)
            } else if !hymnals.isEmpty {
                List(selection: $selectedHymnalID) {
                    Text("Show All Hymns")
                        .tag(-1)
                    ForEach(hymnals) { hymnnal in
                        Text(hymnnal.title)
                            .tag(hymnnal.id)
                    }
                }
            } else if let errorMessage {
                Text(errorMessage)
            } else {
                Text("No hymnals available.")
            }
        }
        .task {
            await loadHymnals()
        }
        .refreshable {
            await loadHymnals()
        }
    }
    
    private func loadHymnals() async {
        guard let token else { return }
        loading = true
        errorMessage = nil
        
        do {
            hymnals = try await HymnalAPI.fetchHymnals(baseURL: baseURL, token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
        
        loading = false
    }
}

#Preview {
    @Previewable @State var selectedHymnalID: Int?
    SidebarView(selectedHymnalID: $selectedHymnalID)
}
