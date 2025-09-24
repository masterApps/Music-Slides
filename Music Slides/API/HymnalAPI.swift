//
//  HymnalAPI.swift
//  Music Slides
//
//  Created by Judah Eddy on 9/19/25.
//

import Foundation

class HymnalAPI {
    
    static func fetchHymnals(baseURL: String, token: String) async throws -> [Hymnal] {
        guard let url = URL(string: "\(baseURL)/api/hymnals/") else {
            print("URL Invalid")
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        if let httpResponse = response as? HTTPURLResponse {
            if httpResponse.statusCode == 200 {
                return try JSONDecoder().decode([Hymnal].self, from: data)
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
    
    static func createHymanl(baseURL: String, token: String, title: String) async throws -> Hymnal {
        guard let url = URL(string: "\(baseURL)/api/hymnals/") else {
            print("URL Invalid")
            throw URLError(.badURL)
        }
        let payload = try JSONEncoder().encode("""
        {
          "title": {
            "value": "\(title)",
            "errors": []
          }
        }
        """)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        request.setValue(String("application/json"), forHTTPHeaderField: "Content-Type")
        
        request.httpBody = payload
        
        let (data, response) = try await URLSession.shared.data(for: request)
        if let httpResponse = response as? HTTPURLResponse {
            if httpResponse.statusCode == 201 {
                return try JSONDecoder().decode(Hymnal.self, from: data)
            } else {
                let errorDescription = "HTTP Status Code: \(httpResponse.statusCode)"
                let error: Error = URLError(.badServerResponse)
                throw error
            }
        }
        throw URLError(.badServerResponse)
    }
}
