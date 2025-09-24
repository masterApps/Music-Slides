//
//  RegisterionForm.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/13/25.
//

import SwiftUI

struct RegisterionForm: View {
    @EnvironmentObject var apiService: APIService
    @Environment(\.dismiss) var dismiss
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    
    var body: some View {
        Form {
            Section(header: Text("Name")) {
                TextField("Name", text: $name)
            }
            Section(header: Text("Email")) {
                TextField("Email", text: $email)
            }
            Section(header: Text("Password")) {
                TextField("Password", text: $password)
            }
            Section(header: Text("Confirm Password")) {
                TextField("Confirm Password", text: $confirmPassword)
            }
            Section {
                Button(action: {
                    guard password == confirmPassword else {
                        return
                    }
                    Task {
                        await apiService.registerUser(User(name: name, email: email, password: password))
                    }
                    dismiss()
                }) {
                    Text("Register")
                }
                Button(action: {
                    dismiss()
                }) {
                    Text("Cancel")
                }
            }
        }
    }
}
