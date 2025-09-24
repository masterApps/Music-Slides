//
//  HymnAPI.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/20/25.
//

import Foundation
import AppKit

class HymnAPI {
    
    static func getHymns(baseURL: String,
                         token: String,
                         hymnalID: Int?) async throws -> [Hymn] {
        let api = "/api/hymns/"
        var url: URL?
        if let hymnalID {
            if hymnalID > 0 {
                url = URL(string: "\(baseURL)\(api)?hymnal=\(hymnalID)")
            } else {
                url = URL(string: baseURL + api)
            }
        } else {
            url = URL(string: baseURL + api)
        }
        guard let validURL = url else {
            fatalError("Invalid URL")
        }
        print(validURL)
        var request = URLRequest(url: validURL)
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        if let httpResponse = response as? HTTPURLResponse {
            if httpResponse.statusCode == 200 {
                print(String(data: data, encoding: .utf8) ?? "")
                return try JSONDecoder().decode([Hymn].self, from: data)
            } else {
                var errorDescription = "HTTP Status Code: \(httpResponse.statusCode)"
                var error: Error = URLError(.badServerResponse)
                if let dataString = String(data: data, encoding: .utf8) {
                    errorDescription += " - \(dataString)"
                }
                error = NSError(domain: "HymnalAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorDescription])
                throw error
            }
            
        }
        return []
    }
    
    static func getHymn(baseURL: String,
                        token: String,
                        hymnID: Int) async throws -> Hymn {
        let api = "/api/hymns/"
        guard let validURL = URL(string: "\(baseURL)\(api)\(hymnID)/") else {
            fatalError("Invalid URL")
        }
        print(validURL)
        var request = URLRequest(url: validURL)
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        if let httpResponse = response as? HTTPURLResponse {
            if httpResponse.statusCode == 200 {
                return try JSONDecoder().decode(Hymn.self, from: data)
            } else {
                var errorDescription = "HTTP Status Code: \(httpResponse.statusCode)"
                var error: Error = URLError(.badServerResponse)
                if let dataString = String(data: data, encoding: .utf8) {
                    errorDescription += " - \(dataString)"
                }
                error = NSError(domain: "HymnalAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorDescription])
                throw error
            }
            
        }
        throw URLError(.badServerResponse)
    }
    
    static func createHymn(baseURL: String,
                           token: String,
                           hymn: Hymn) async throws -> Hymn {
        let api = "/api/hymns/"
        guard let validURL = URL(string: "\(baseURL)\(api)") else {
            fatalError("Invalid URL")
        }
        print(validURL)
        let payload = try JSONEncoder().encode(hymn)
        var request = URLRequest(url: validURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        
        request.httpBody = payload
        
        let (data, responce) = try await URLSession.shared.data(for: request)
        if let httpResponse = responce as? HTTPURLResponse {
            if httpResponse.statusCode == 201 {
                return try JSONDecoder().decode(Hymn.self, from: data)
            } else {
                var errorDescription = "HTTP Status Code: \(httpResponse.statusCode)"
                var error: Error = URLError(.badServerResponse)
                if let dataString = String(data: data, encoding: .utf8) {
                    errorDescription += " - \(dataString)"
                    error = NSError(domain: "", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorDescription])
                }
                throw error
            }
        }
        throw URLError(.badServerResponse)
    }
    
    static func updateHymn(baseURL: String,
                           token: String,
                           hymn: Hymn) async throws -> Hymn {
        fatalError("Not implemented")
    }
    
    static func deleteHymn(baseURL: String,
                           token: String,
                           hymnID: Int) async throws {
        fatalError("Not implemented")
    }
    
    static func fetchVerses(baseURL: String,
                            token: String,
                            hymnID: Int) async throws -> [Verse] {
        let api = "/api/verses/"
        guard let validURL = URL(string: "\(baseURL)\(api)?hymn=\(hymnID)") else {
            fatalError("Invalid URL")
        }
        print(validURL)
        var request = URLRequest(url: validURL)
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        if let httpResponse = response as? HTTPURLResponse {
            if httpResponse.statusCode == 200 {
                return try JSONDecoder().decode([Verse].self, from: data)
            } else {
                var errorDescription = "HTTP Status Code: \(httpResponse.statusCode)"
                var error: Error = URLError(.badServerResponse)
                if let dataString = String(data: data, encoding: .utf8) {
                    errorDescription += " - \(dataString)"
                }
                error = NSError(domain: "HymnalAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorDescription])
                throw error
            }
        }
        throw URLError(.badServerResponse)
    }
    
    static func addVerse(baseURL: String,
                         token: String,
                         hymnID: Int,
                         verse: Verse) async throws -> Verse {
        fatalError("Not implemented")
    }
    
    static func deleteVerse(baseURL: String,
                            token: String,
                            hymnID: Int,
                            verseID: Int) async throws {
        fatalError("Not implemented")
    }
    
    static func updateVerse(baseURL: String,
                            token: String,
                            hymnID: Int,
                            verseID: Int,
                            verse: Verse) async throws -> Verse {
        fatalError("Not implemented")
    }
    
    static func fetchSlides(baseURL: String,
                            token: String,
                            verseID: Int) async throws -> [Slide] {
        let api = "/api/slides/"
        guard let validURL = URL(string: "\(baseURL)\(api)?verse=\(verseID)") else {
            fatalError("Invalid URL")
        }
        print(validURL)
        var request = URLRequest(url: validURL)
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        if let httpResponse = response as? HTTPURLResponse {
            if httpResponse.statusCode == 200 {
                return try JSONDecoder().decode([Slide].self, from: data)
            } else {
                var errorDescription = "HTTP Status Code: \(httpResponse.statusCode)"
                var error: Error = URLError(.badServerResponse)
                if let dataString = String(data: data, encoding: .utf8) {
                    errorDescription += " - \(dataString)"
                }
                error = NSError(domain: "HymnalAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorDescription])
                throw error
            }
        }
        throw URLError(.badServerResponse)
    }
    
    static func addSlide(baseURL: String,
                         token: String,
                         hymnID: Int,
                         verseID: Int,
                         slide: NSImage,
                         slideNumber: Int = -1) async throws {
        fatalError("Not implemented")
    }
}
