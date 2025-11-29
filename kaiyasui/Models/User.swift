import Foundation

struct User: Codable, Identifiable {
    let id: String // In Dart this might be generated or from Firebase
    let email: String
    let createdAt: Date?
    
    // Mapping snake_case from backend if necessary, but standard Codable handles camelCase <-> snake_case via decoder strategy
}

// NOTE: Ensure the decoder uses .convertFromSnakeCase strategy
