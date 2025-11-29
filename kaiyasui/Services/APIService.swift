import Foundation

enum APIError: Error {
    case invalidURL
    case invalidResponse
    case decodingError
    case serverError(String)
}

class APIService {
    static let shared = APIService()
    private let baseURL = "http://127.0.0.1:8080/api/v1"
    
    private init() {}
    
    private var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        // Dart backend likely returns ISO8601 strings
        decoder.dateDecodingStrategy = .iso8601 
        return decoder
    }
    
    private var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return encoder
    }
    
    // MARK: - Inventory
    
    func fetchInventory() async throws -> [Inventory] {
        guard let url = URL(string: "\(baseURL)/inventory/") else {
            throw APIError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }
        
        do {
            return try decoder.decode([Inventory].self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }
    
    // MARK: - Subscriptions
    
    func createSubscription(userId: String, inventoryId: String, threshold: Int) async throws {
        guard let url = URL(string: "\(baseURL)/subscriptions/") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "user_id": userId,
            "inventory_id": inventoryId,
            "alert_threshold": threshold
        ] as [String : Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }
    }
    
    func fetchSubscriptions(for userId: String) async throws -> [Subscription] {
        guard let url = URL(string: "\(baseURL)/subscriptions/user/\(userId)") else {
            throw APIError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }
        
        do {
            return try decoder.decode([Subscription].self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }

    func deleteSubscription(id: String) async throws {
        guard let url = URL(string: "\(baseURL)/subscriptions/\(id)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }
    }
    
    // MARK: - User Creation (Sync with Backend)
    
    func createUserInBackend(email: String, id: String) async throws {
        guard let url = URL(string: "\(baseURL)/users/") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["email": email, "id": id]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
             // If 409 conflict (already exists), that's fine, but ideally check status
             if response.mimeType == "text/plain" {
                 // handle text error response
             }
             throw APIError.invalidResponse
        }
    }
}
