//
//  HymnalFormView.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/10/25.
//

import SwiftUI

struct HymnalFormView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var apiService: APIService
    @State private var title = ""
    var body: some View {
        Form {
            Section("Hymnal Form") {
                TextField("Hymnal Form", text: $title)
            }
            Section {
                Button("Submit") {
                    let hymnal = Hymnal(id: -1, title: title)
                    Task {
                        await apiService.createHymnal(hymnal)
                    }
                    dismiss()
                }
                Button("Cancel") {
                    dismiss()
                }
            }
        }.formStyle(.columns)
    }
}

#Preview {
    HymnalFormView()
}
