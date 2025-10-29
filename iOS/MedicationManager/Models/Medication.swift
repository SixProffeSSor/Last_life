//
//  Medication.swift
//  MedicationManager
//
//  Medication data models
//

import Foundation

struct Medication: Codable, Identifiable {
    let id: Int
    let name: String
    let description: String?
    let pharmacyId: String
    let pharmacyName: String?
    let stockQuantity: Int
    let price: Double
    let deliveryMethods: String?
    let category: String?
    let requiresPrescription: Bool?
    let dosageForm: String?
    let lastUpdated: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case pharmacyId = "pharmacy_id"
        case pharmacyName = "pharmacy_name"
        case stockQuantity = "stock_quantity"
        case price
        case deliveryMethods = "delivery_methods"
        case category
        case requiresPrescription = "requires_prescription"
        case dosageForm = "dosage_form"
        case lastUpdated = "last_updated"
    }
    
    var deliveryMethodsList: [String] {
        deliveryMethods?.components(separatedBy: ",") ?? []
    }
}

struct MedicationSchedule: Codable, Identifiable {
    let id: Int
    let userId: Int
    let medicationName: String
    let dosage: String
    let frequency: String
    let times: String
    let startDate: Date
    let endDate: Date?
    let instructions: String?
    let isActive: Bool
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case medicationName = "medication_name"
        case dosage
        case frequency
        case times
        case startDate = "start_date"
        case endDate = "end_date"
        case instructions
        case isActive = "is_active"
        case createdAt = "created_at"
    }
    
    var timesList: [String] {
        times.components(separatedBy: ",")
    }
}

struct TreatmentPlanRequest: Codable {
    let conditions: [String]
    let symptoms: [String]
    let currentMedications: [String]?
    
    enum CodingKeys: String, CodingKey {
        case conditions
        case symptoms
        case currentMedications = "current_medications"
    }
}

struct TreatmentPlanResponse: Codable {
    let recommendations: [Medication]
    let treatmentPlan: TreatmentPlan?
    let message: String?
    
    enum CodingKeys: String, CodingKey {
        case recommendations
        case treatmentPlan = "treatment_plan"
        case message
    }
}

struct TreatmentPlan: Codable {
    let conditions: [String]
    let symptoms: [String]
    let suggestedSchedule: [ScheduleItem]
    
    enum CodingKeys: String, CodingKey {
        case conditions
        case symptoms
        case suggestedSchedule = "suggested_schedule"
    }
}

struct ScheduleItem: Codable, Identifiable {
    var id: String { medicationName }
    let medicationName: String
    let dosage: String
    let frequency: String
    let times: [String]
    let durationDays: Int
    let instructions: String
    
    enum CodingKeys: String, CodingKey {
        case medicationName = "medication_name"
        case dosage
        case frequency
        case times
        case durationDays = "duration_days"
        case instructions
    }
}
