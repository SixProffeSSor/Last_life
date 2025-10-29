//
//  AuthenticationManager.swift
//  MedicationManager
//
//  Manages user authentication state
//

import Foundation
import SwiftUI

@MainActor
class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    private let apiService = APIService.shared
    
    init() {
        apiService.loadAuthToken()
        checkAuthStatus()
    }
    
    func checkAuthStatus() {
        Task {
            do {
                currentUser = try await apiService.getCurrentUser()
                isAuthenticated = true
            } catch {
                isAuthenticated = false
                currentUser = nil
            }
        }
    }
    
    func register(email: String, password: String, fullName: String, phone: String?) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let userData = UserRegistration(
                email: email,
                password: password,
                fullName: fullName,
                phone: phone
            )
            
            currentUser = try await apiService.register(userData: userData)
            
            // Automatically log in after registration
            _ = try await apiService.login(email: email, password: password)
            
            isAuthenticated = true
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
    
    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            _ = try await apiService.login(email: email, password: password)
            currentUser = try await apiService.getCurrentUser()
            isAuthenticated = true
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
    
    func logout() {
        apiService.clearAuthToken()
        isAuthenticated = false
        currentUser = nil
    }
}
