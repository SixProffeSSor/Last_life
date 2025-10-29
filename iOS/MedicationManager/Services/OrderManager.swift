//
//  OrderManager.swift
//  MedicationManager
//
//  Manages medication orders and tracking
//

import Foundation
import SwiftUI

@MainActor
class OrderManager: ObservableObject {
    @Published var orders: [Order] = []
    @Published var currentTracking: OrderTracking?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiService = APIService.shared
    
    // MARK: - Load Orders
    
    func loadOrders() async {
        isLoading = true
        errorMessage = nil
        
        do {
            orders = try await apiService.getUserOrders()
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
    
    // MARK: - Create Order
    
    func createOrder(
        medication: Medication,
        quantity: Int,
        deliveryAddress: String,
        deliveryMethod: String
    ) async -> Order? {
        isLoading = true
        errorMessage = nil
        
        do {
            let orderData = OrderCreate(
                medicationId: medication.id,
                quantity: quantity,
                pharmacyId: medication.pharmacyId,
                totalAmount: medication.price * Double(quantity),
                deliveryAddress: deliveryAddress,
                deliveryMethod: deliveryMethod
            )
            
            let newOrder = try await apiService.createOrder(orderData: orderData)
            orders.insert(newOrder, at: 0)
            isLoading = false
            return newOrder
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return nil
        }
    }
    
    // MARK: - Track Order
    
    func trackOrder(id: Int) async {
        isLoading = true
        errorMessage = nil
        
        do {
            currentTracking = try await apiService.getOrderTracking(id: id)
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
    
    // MARK: - Update Payment
    
    func updatePaymentStatus(orderId: Int, status: String, method: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await apiService.updatePaymentStatus(
                orderId: orderId,
                status: status,
                method: method
            )
            
            // Refresh orders
            await loadOrders()
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
}
