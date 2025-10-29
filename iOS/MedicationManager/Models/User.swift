//
//  User.swift
//  MedicationManager
//
//  User data models
//

import Foundation

struct User: Codable, Identifiable {
    let id: Int
    let email: String
    let fullName: String
    let phone: String?
    let isActive: Bool
    let permissions: String?
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case fullName = "full_name"
        case phone
        case isActive = "is_active"
        case permissions
        case createdAt = "created_at"
    }
}

struct UserRegistration: Codable {
    let email: String
    let password: String
    let fullName: String
    let phone: String?
    
    enum CodingKeys: String, CodingKey {
        case email
        case password
        case fullName = "full_name"
        case phone
    }
}

struct UserCredentials: Codable {
    let username: String
    let password: String
}

struct AuthToken: Codable {
    let accessToken: String
    let tokenType: String
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
    }
}

struct MedicalProfile: Codable {
    var conditions: [String]
    var currentMedications: [String]
    var symptoms: [String]
    var allergies: [String]
    
    enum CodingKeys: String, CodingKey {
        case conditions
        case currentMedications = "current_medications"
        case symptoms
        case allergies
    }
}
