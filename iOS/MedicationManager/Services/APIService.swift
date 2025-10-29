//
//  APIService.swift
//  MedicationManager
//
//  API communication service for async server interaction
//

import Foundation

enum APIError: Error {
    case invalidURL
    case invalidResponse
    case networkError(Error)
    case decodingError(Error)
    case serverError(String)
    case unauthorized
}

class APIService {
    static let shared = APIService()
    
    // Change this to your server URL
    private let baseURL = "http://localhost:8000/api"
    
    private var authToken: String?
    
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
    
    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()
    
    private init() {}
    
    func setAuthToken(_ token: String) {
        self.authToken = token
        UserDefaults.standard.set(token, forKey: "authToken")
    }
    
    func clearAuthToken() {
        self.authToken = nil
        UserDefaults.standard.removeObject(forKey: "authToken")
    }
    
    func loadAuthToken() {
        self.authToken = UserDefaults.standard.string(forKey: "authToken")
    }
    
    // MARK: - Generic Request Methods
    
    private func makeRequest<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: Data? = nil,
        requiresAuth: Bool = true
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if requiresAuth, let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            request.httpBody = body
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            switch httpResponse.statusCode {
            case 200...299:
                do {
                    return try decoder.decode(T.self, from: data)
                } catch {
                    throw APIError.decodingError(error)
                }
            case 401:
                throw APIError.unauthorized
            default:
                if let errorDict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let detail = errorDict["detail"] as? String {
                    throw APIError.serverError(detail)
                }
                throw APIError.serverError("Server returned status code \(httpResponse.statusCode)")
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    // MARK: - Authentication
    
    func register(userData: UserRegistration) async throws -> User {
        let body = try encoder.encode(userData)
        return try await makeRequest(
            endpoint: "/auth/register",
            method: "POST",
            body: body,
            requiresAuth: false
        )
    }
    
    func login(email: String, password: String) async throws -> AuthToken {
        let credentials = "username=\(email)&password=\(password)"
        guard let body = credentials.data(using: .utf8) else {
            throw APIError.invalidURL
        }
        
        guard let url = URL(string: "\(baseURL)/auth/token") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw APIError.serverError("Invalid credentials")
        }
        
        let token = try decoder.decode(AuthToken.self, from: data)
        setAuthToken(token.accessToken)
        return token
    }
    
    func getCurrentUser() async throws -> User {
        return try await makeRequest(endpoint: "/auth/me")
    }
    
    // MARK: - Medications
    
    func searchMedications(query: String) async throws -> [Medication] {
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return try await makeRequest(endpoint: "/medications/search?query_text=\(encodedQuery)")
    }
    
    func getMedicationDetails(id: Int) async throws -> Medication {
        return try await makeRequest(endpoint: "/medications/\(id)")
    }
    
    func getRecommendations(conditions: [String], symptoms: [String]) async throws -> TreatmentPlanResponse {
        let request = TreatmentPlanRequest(
            conditions: conditions,
            symptoms: symptoms,
            currentMedications: []
        )
        let body = try encoder.encode(request)
        return try await makeRequest(
            endpoint: "/medications/recommendations",
            method: "POST",
            body: body
        )
    }
    
    // MARK: - Orders
    
    func createOrder(orderData: OrderCreate) async throws -> Order {
        let body = try encoder.encode(orderData)
        return try await makeRequest(
            endpoint: "/orders",
            method: "POST",
            body: body
        )
    }
    
    func getUserOrders() async throws -> [Order] {
        return try await makeRequest(endpoint: "/orders")
    }
    
    func getOrderDetails(id: Int) async throws -> Order {
        return try await makeRequest(endpoint: "/orders/\(id)")
    }
    
    func getOrderTracking(id: Int) async throws -> OrderTracking {
        return try await makeRequest(endpoint: "/orders/\(id)/tracking")
    }
    
    func updatePaymentStatus(orderId: Int, status: String, method: String) async throws {
        let body = try encoder.encode([
            "payment_status": status,
            "payment_method": method
        ])
        let _: [String: String] = try await makeRequest(
            endpoint: "/orders/\(orderId)/payment",
            method: "PUT",
            body: body
        )
    }
    
    // MARK: - Subscriptions
    
    func getMySubscription() async throws -> Subscription {
        return try await makeRequest(endpoint: "/subscriptions/my")
    }
    
    func createSubscription(planType: String, amount: Double) async throws -> Subscription {
        let body = try encoder.encode([
            "plan_type": planType,
            "amount": amount
        ])
        return try await makeRequest(
            endpoint: "/subscriptions",
            method: "POST",
            body: body
        )
    }
}
