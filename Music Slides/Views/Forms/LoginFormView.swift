//
//  LoginFormView.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/13/25.
//

import SwiftUI

public struct LoginFormView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var apiService: APIService
    // Username: judaheddy4christ@icloud.com password: starcrossed
    @AppStorage("username") private var username: String = ""
    @AppStorage("password") private var password: String = ""
    @AppStorage("loginRequired") private var loginRequired: Bool = false
    @State private var showPassword: Bool = false
    @State private var isError: Bool = false
    @State private var errorMessage: String = ""
    public var body: some View {
        Form {
            TextField("Email", text: $username)
            SecureField("Password", text: $password)
                .padding()
            if isError {
                Text(errorMessage)
                    .foregroundColor(.red)
            }
            Section {
                Button(action: {
                    
                    Task {
                        await apiService.loginUser(User(email: username, password: password))
                        if apiService.error == nil {
                            await MainActor.run {
                                self.loginRequired = false
                                dismiss()
                            }
                        } else {
                            
                        }
                    }
                }) {
                    Text("Login")
                }
            }
        }
    }
}
