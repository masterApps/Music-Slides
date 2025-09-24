//
//  HymnFormView.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/10/25.
//

import SwiftUI

struct HymnFormView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("Token") private var token: String?
    @AppStorage("BaseURL") private var baseURL: String = "http://127.0.0.1:8500"
    @State var errorMessage: String?
    @State var hymnal: Int
    @State var hymnals: [Hymnal] = [Hymnal(id: 4, title: "IBC Songs")]
    @State var isLoading = false
    
    @State var title: String = ""
    @State var written_by: String = ""
    @State var translation_by: String = ""
    @State var music_by: String = ""
    @State var tune_name: String = ""
    @State var hymn_number_string: String = ""
    @State var year_string: String = ""
    @State var key: CommonKeys = .Unknown
    @State var hymn_number: Int = 0
    
    @State var showAlert: Bool = false
    
    @State var ValidationError: String = ""
    @State var showValidationAlert: Bool = false
    
    init(hymnal: Int? = 1) {
        if let hymnal {
            self.hymnal = hymnal
        } else {
            self.hymnal = 1
        }
    }
    
    var body: some View {
        
        Form {
            if isLoading {
                EmptyView()
            } else {
                TextField("Hymn Title", text: $title)
                Section(header: Text("Info")) {
                    TextField("Written by", text: $written_by)
                        .textContentType(.name)
                    TextField("Translated by", text: $translation_by)
                        .textContentType(.name)
                    TextField("Music by", text: $music_by)
                        .textContentType(.name)
                    TextField("Tune Name", text: $tune_name)
                    TextField("Year:", text: $year_string)
                        .textContentType(.birthdateYear)
                    Picker("Key", selection: $key) {
                        ForEach(CommonKeys.allCases) { key in
                            Text(key.rawValue.capitalized).tag(key)
                        }
                    }
                }
                Section(header: Text("Hymnal")) {
                    Picker("Hymnal", selection: $hymnal) {
                        ForEach(hymnals) { item in
                            Text(item.title).tag(item.id as Int)
                        }
                    }
                    TextField("Hymn #:", text: $hymn_number_string)
                        .textContentType(.postalCode)
                    
                }
                Section {
                    HStack {
                        if #available(macOS 26.0, *) {
                            Button("Save", role: .confirm) {
                                if checkData() {
                                    let newHymn = generateHymnObject()
                                    Task {
                                        var createdHymn: Hymn?
                                        do {
                                            guard let token else { throw NSError(domain: "No Token", code: 0, userInfo: nil) }
                                            guard let newHymn else { throw NSError(domain: "Needs Valid Hymn Object to Save", code: 0, userInfo: nil) }
                                            createdHymn = try await HymnAPI.createHymn(baseURL: baseURL, token: token, hymn: newHymn)
                                        } catch {
                                            DispatchQueue.main.async {
                                                ValidationError = error.localizedDescription
                                                showValidationAlert = true
                                            }
                                        }
                                        if let createdHymn {
                                            print("Successfully Created Hymn: \(createdHymn)")
                                            DispatchQueue.main.async {
                                                dismiss()
                                            }
                                        }
                                    }
                                } else {
                                    showValidationAlert = true
                                }
                            }
                        } else {
                            Button("Save") {
                                // Check Data
                                // Save
                                // On Success Dismiss
                                dismiss()
                            }
                        }
                        Spacer()
                        Button("Cancel", role: .cancel) {
                            showAlert = true
                        }
                    }.padding(Edge.Set([.leading, .trailing]), 16)
                }
            }
        }
        .formStyle(.grouped)
        .alert("Alert Title", isPresented: $showAlert) {
            Button("OK") {
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to cancel without saving Hymn?")
        }
        .alert("Alert Title", isPresented: $showValidationAlert) {
            Button("OK") {}
        } message: {
            Text(ValidationError)
        }
        .task {
            await loadHymnals()
        }
        .refreshable {
            await loadHymnals()
        }
    }
    
    private func checkData() -> Bool {
        ValidationError = ""
        var isValid: Bool = true
        if year_string.count != 4 {
            ValidationError += "Year must be 4 digits;\n"
            isValid = false
        }
        if let year = Int(self.year_string) {
            if year < 1000 || year > 2100 {
                ValidationError += "Year must be between 1000 and 2100;\n"
                isValid = false
            }
        } else {
            ValidationError += "Year must be a valid number;\n"
            isValid = false
        }
        if let hymn_number = Int(self.hymn_number_string) {
            if hymn_number < 1 || hymn_number > 1500 {
                ValidationError += "Hymn # must be between 1 and 1500;\n"
                isValid = false
            }
        } else {
            ValidationError += "Hymn # must be a valid number;\n"
            isValid = false
        }
        if self.title.count < 5 || self.title.count > 200 {
            ValidationError += "Title must be between 5 and 200 characters;\n"
            isValid = false
        }
        if self.written_by.count < 5 || self.written_by.count > 200 {
            ValidationError += "Written by must be between 5 and 200 characters;\n"
            isValid = false
        }
        return isValid
    }
    
    private func generateHymnObject() -> Hymn? {
        guard let year = Int(self.year_string) else { return nil }
        guard let hymn_number = Int(self.hymn_number_string) else { return nil }
        return Hymn(id: 0,
                    title: self.title,
                    written_by: self.written_by,
                    translation_by: self.translation_by,
                    music_by: self.music_by,
                    tune_name: self.tune_name,
                    year: year,
                    key: self.key,
                    hymnal: hymnal,
                    hymn_number: hymn_number)
    }
    
    private func loadHymnals() async {
        guard let token else { return }
        isLoading = true
        errorMessage = nil
        do {
            hymnals = try await HymnalAPI.fetchHymnals(baseURL: baseURL, token: token)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    HymnFormView()
}


//var title: String
//var written_by: String?
//var translation_by: String?
//var music_by: String?
//var tune_name: String?
//var year: Int?
//var key: CommonKeys
//var title_slide: String?
//var hymnal: Int?
//var hymn_number: Int?

