//
//  ApiHelper.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/8/25.
//

import Foundation
import SwiftUI

class APIService: ObservableObject, @unchecked Sendable {
    private let baseURL: String
    private let apiURL: String = "/api/v1/"
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    // Username: judaheddy4christ@icloud.com password: starcrossed
    @AppStorage("Token") private var token: String?
    @AppStorage("loginRequired") private var loginRequired: Bool?
    @AppStorage("username") private var username: String?
    @AppStorage("password") private var password: String?
    
    @Published var hymnals: [Hymnal] = []
    @Published var allHymns: [Hymn] = []
    @Published var isLoading: Bool = false
    @Published var error: Error?
    @Published var showAlert: Bool = false
    @Published var loadingHymnals: Bool = true
    
    init(baseURL: String = "http://127.0.0.1:8500") {
        self.baseURL = baseURL
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()
        
//        Task {
//            print("Fetching Data")
//            sleep(3)
//            print("Sleep Over")
//            await fetchHymnalData()
//            await fetchAllHymnsData()
//        }
    }
    
    func getUsername() -> String {
        if let username {
            return username
        } else {
            return "NO USERNAME"
        }
    }
    
    func logout() {
        token = nil
        loginRequired = true
        username = nil
        password = nil
    }
    
    private func publishError(_ error: Error) {
        DispatchQueue.main.async {
            self.error = error
            self.showAlert = true
        }
    }
    
    func getError() -> LocalizedError {
        if let error = error as? LocalizedError {
            return error
        } else {
            let newError = NSError(domain: "No Error", code: 0, userInfo: nil)
            let localizedError: LocalizedError = newError as! LocalizedError
            return localizedError
        }
    }
    
    
    @MainActor
    func createHymnal(_ hymnal: Hymnal) async {
        guard let token = token else {
            print("No token found")
            loginRequired = true
            return
        }
        let hymnalURL = "/api/hymns/hymnal/"
        isLoading = true
        error = nil
        
        do {
            let payload = try encoder.encode(hymnal)
            if let url = URL(string: "\(baseURL)\(hymnalURL)") {
                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
                
                request.httpBody = payload
                let task = URLSession.shared.dataTask(with: request) { data, response, error in
                    if let error = error {
                        print("Error: \(error)")
                        return
                    }
                    
                    guard let httpResponse = response as? HTTPURLResponse else {
                        print("Invalid response")
                        return
                    }
                    
                    if httpResponse.statusCode != 200 {
                        print("Status code: \(httpResponse.statusCode)")
                    }
                    if let data = data {
                        print(String(data: data, encoding: .utf8) ?? "No data")
                    }
                }
                task.resume()
            } else {
                print ("Invalid URL")
            }
        } catch {
            DispatchQueue.main.async {
                self.error = error
            }
        }
        isLoading = false
    }
    
    @MainActor
    func registerUser(_ user: User) async {
        let user_url = "/api/user/create/"
        isLoading = true
        error = nil
        
        do {
            let payload = try encoder.encode(user)
            if let url = URL(string: "\(baseURL)\(user_url)") {
                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                
                request.httpBody = payload
                let task = URLSession.shared.dataTask(with: request) { data, response, error in
                    if let error = error {
                        print("Error: \(error)")
                        return
                    }
                    
                    guard let httpResponse = response as? HTTPURLResponse else {
                        print("Invalid response")
                        return
                    }
                    
                    if httpResponse.statusCode != 200 {
                        print("Status code: \(httpResponse.statusCode)")
                    }
                    if let data = data {
                        print(String(data: data, encoding: .utf8) ?? "No data")
                    }
                }
                task.resume()
            } else {
                print ("Invalid URL")
            }
        } catch {
            DispatchQueue.main.async {
                self.error = error
            }
        }
        isLoading = false
    }
    
    @MainActor
    func loginUser(_ user: User) async {
        let user_url = "/api/user/token/"
        isLoading = true
        error = nil
        
        do {
            let payload = try encoder.encode(user)
            if let url = URL(string: "\(baseURL)\(user_url)") {
                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                
                request.httpBody = payload
                let task = URLSession.shared.dataTask(with: request) { data, response, error in
                    if let error = error {
                        print("Error: \(error)")
                        return
                    }
                    
                    guard let httpResponse = response as? HTTPURLResponse else {
                        print("Invalid response")
                        return
                    }
                    
                    if httpResponse.statusCode != 200 {
                        print("Status code: \(httpResponse.statusCode)")
                    }
                    if let data = data {
                        do {
                            let response = try self.decoder.decode(TokenResponse.self, from: data)
                            DispatchQueue.main.async {
                                self.token = response.token
                            }
                            print(String(data: data, encoding: .utf8) ?? "No data")
                        } catch {
                            print(error)
                        }
                    }
                }
                task.resume()
            }
        } catch {
            DispatchQueue.main.async {
                self.error = error
            }
        }
    }
    
    @MainActor
    func fetchHymnalData() async {
        guard let url = URL(string: "\(baseURL)/api/hymnals/") else {
            DispatchQueue.main.async {
                self.error = APIError.invalidURL
            }
            return
        }
        guard let token = token else {
            DispatchQueue.main.async {
                self.error = APIError.invalidToken
            }
            return
        }
        isLoading = true
        error = nil
        var request = URLRequest(url: url)
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        URLSession.shared.dataTask(with: request) { data, response, _ in
//            print(response)
            if let httpResponse = response as? HTTPURLResponse {
                do {
                    if httpResponse.statusCode == 200 {
                        if let data = data {
                            print(data)
                            let hymnalsDecoded = try JSONDecoder().decode([Hymnal].self, from: data)
                            DispatchQueue.main.async {
                                print(hymnalsDecoded)
                                self.hymnals = hymnalsDecoded
                                self.loadingHymnals = false
                            }
                        }
                    } else if httpResponse.statusCode == 401 {
                        throw APIError.invalidToken
                    }
                } catch {
                    DispatchQueue.main.async {
                        self.error = error
                    }
                }
            }
        }.resume()
        isLoading = false
    }
    
    @MainActor
    func fetchAllHymnsData() async {
        
    }
    
    @MainActor
    func createPresentation() async {

    }
}

// MARK: - Error Handling
enum APIError: Error, LocalizedError {
    case invalidToken
    case invalidURL
    case invalidResponse
    case serverError(Int)
    case decodingError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidToken:
            return "Invalid Token"
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response"
        case .serverError(let code):
            return "Server error with code: \(code)"
        case .decodingError(let message):
            return "Decoding error: \(message)"
        }
    }
}

struct TokenResponse: Decodable {
    let token: String
}
