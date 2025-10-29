//
//  Order.swift
//  MedicationManager
//
//  Order data models
//

import Foundation

struct Order: Codable, Identifiable {
    let id: Int
    let userId: Int
    let medicationId: Int
    let quantity: Int
    let pharmacyId: String
    let pharmacyOrderId: String?
    let totalAmount: Double
    let status: String
    let paymentStatus: String
    let paymentMethod: String?
    let deliveryAddress: String
    let deliveryMethod: String
    let deliveryStatus: String?
    let trackingNumber: String?
    let createdAt: Date
    let updatedAt: Date?
    let notes: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case medicationId = "medication_id"
        case quantity
        case pharmacyId = "pharmacy_id"
        case pharmacyOrderId = "pharmacy_order_id"
        case totalAmount = "total_amount"
        case status
        case paymentStatus = "payment_status"
        case paymentMethod = "payment_method"
        case deliveryAddress = "delivery_address"
        case deliveryMethod = "delivery_method"
        case deliveryStatus = "delivery_status"
        case trackingNumber = "tracking_number"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case notes
    }
    
    var statusColor: String {
        switch status.lowercased() {
        case "pending": return "orange"
        case "confirmed", "processing": return "blue"
        case "shipped": return "purple"
        case "delivered": return "green"
        case "cancelled": return "red"
        default: return "gray"
        }
    }
}

struct OrderCreate: Codable {
    let medicationId: Int
    let quantity: Int
    let pharmacyId: String
    let totalAmount: Double
    let deliveryAddress: String
    let deliveryMethod: String
    
    enum CodingKeys: String, CodingKey {
        case medicationId = "medication_id"
        case quantity
        case pharmacyId = "pharmacy_id"
        case totalAmount = "total_amount"
        case deliveryAddress = "delivery_address"
        case deliveryMethod = "delivery_method"
    }
}

struct OrderTracking: Codable {
    let orderId: Int
    let status: String
    let deliveryStatus: String
    let estimatedDelivery: String?
    let trackingNumber: String?
    let lastUpdated: Date
    
    enum CodingKeys: String, CodingKey {
        case orderId = "order_id"
        case status
        case deliveryStatus = "delivery_status"
        case estimatedDelivery = "estimated_delivery"
        case trackingNumber = "tracking_number"
        case lastUpdated = "last_updated"
    }
}

struct Subscription: Codable, Identifiable {
    let id: Int
    let userId: Int
    let planType: String
    let status: String
    let startDate: Date
    let endDate: Date
    let amount: Double
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case planType = "plan_type"
        case status
        case startDate = "start_date"
        case endDate = "end_date"
        case amount
    }
}
