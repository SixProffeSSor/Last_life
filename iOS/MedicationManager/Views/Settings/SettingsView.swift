//
//  SettingsView.swift
//  MedicationManager
//
//  User settings and preferences
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var medicationManager: MedicationManager
    @State private var showMedicalProfile = false
    @State private var showSubscription = false
    @State private var showLogoutConfirmation = false
    
    var body: some View {
        NavigationView {
            Form {
                // User Profile Section
                Section(header: Text("Profile")) {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text(authManager.currentUser?.fullName ?? "User")
                                .font(.headline)
                            
                            Text(authManager.currentUser?.email ?? "")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.leading, 10)
                    }
                    .padding(.vertical, 5)
                }
                
                // Medical Information
                Section(header: Text("Medical Information")) {
                    Button(action: {
                        showMedicalProfile = true
                    }) {
                        HStack {
                            Image(systemName: "heart.text.square")
                                .foregroundColor(.red)
                            
                            Text("Medical Profile")
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    NavigationLink(destination: Text("Medication History")) {
                        HStack {
                            Image(systemName: "clock.arrow.circlepath")
                                .foregroundColor(.blue)
                            
                            Text("Medication History")
                        }
                    }
                }
                
                // Subscription
                Section(header: Text("Subscription")) {
                    Button(action: {
                        showSubscription = true
                    }) {
                        HStack {
                            Image(systemName: "star.circle.fill")
                                .foregroundColor(.yellow)
                            
                            Text("Manage Subscription")
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                // Preferences
                Section(header: Text("Preferences")) {
                    NavigationLink(destination: Text("Notifications")) {
                        HStack {
                            Image(systemName: "bell.fill")
                                .foregroundColor(.orange)
                            
                            Text("Notifications")
                        }
                    }
                    
                    NavigationLink(destination: Text("Reminders")) {
                        HStack {
                            Image(systemName: "alarm.fill")
                                .foregroundColor(.purple)
                            
                            Text("Medication Reminders")
                        }
                    }
                }
                
                // Support
                Section(header: Text("Support")) {
                    NavigationLink(destination: Text("Help & FAQ")) {
                        HStack {
                            Image(systemName: "questionmark.circle")
                                .foregroundColor(.blue)
                            
                            Text("Help & FAQ")
                        }
                    }
                    
                    NavigationLink(destination: Text("Contact Support")) {
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.green)
                            
                            Text("Contact Support")
                        }
                    }
                    
                    NavigationLink(destination: Text("Privacy Policy")) {
                        HStack {
                            Image(systemName: "lock.shield.fill")
                                .foregroundColor(.gray)
                            
                            Text("Privacy Policy")
                        }
                    }
                }
                
                // Logout
                Section {
                    Button(action: {
                        showLogoutConfirmation = true
                    }) {
                        HStack {
                            Spacer()
                            Image(systemName: "arrow.right.square")
                            Text("Log Out")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showMedicalProfile) {
                MedicalProfileView()
                    .environmentObject(medicationManager)
            }
            .sheet(isPresented: $showSubscription) {
                SubscriptionView()
            }
            .confirmationDialog(
                "Log Out",
                isPresented: $showLogoutConfirmation,
                titleVisibility: .visible
            ) {
                Button("Log Out", role: .destructive) {
                    authManager.logout()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Are you sure you want to log out?")
            }
        }
    }
}

struct SubscriptionView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = SubscriptionViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    Text("Premium Subscription")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.top, 30)
                    
                    Text("Unlock all features")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    // Features
                    VStack(alignment: .leading, spacing: 15) {
                        FeatureRow(icon: "checkmark.circle.fill", text: "Unlimited medication tracking")
                        FeatureRow(icon: "checkmark.circle.fill", text: "Smart treatment recommendations")
                        FeatureRow(icon: "checkmark.circle.fill", text: "Automated scheduling")
                        FeatureRow(icon: "checkmark.circle.fill", text: "Priority customer support")
                        FeatureRow(icon: "checkmark.circle.fill", text: "Advanced analytics")
                    }
                    .padding()
                    
                    // Plans
                    VStack(spacing: 15) {
                        SubscriptionPlanCard(
                            title: "Monthly",
                            price: "$9.99",
                            period: "per month",
                            isSelected: viewModel.selectedPlan == "monthly",
                            action: { viewModel.selectPlan("monthly", amount: 9.99) }
                        )
                        
                        SubscriptionPlanCard(
                            title: "Yearly",
                            price: "$99.99",
                            period: "per year",
                            savings: "Save 17%",
                            isSelected: viewModel.selectedPlan == "yearly",
                            action: { viewModel.selectPlan("yearly", amount: 99.99) }
                        )
                    }
                    .padding()
                    
                    Button(action: {
                        Task {
                            await viewModel.subscribe()
                            if viewModel.subscriptionActive {
                                dismiss()
                            }
                        }
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Subscribe Now")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(viewModel.selectedPlan.isEmpty || viewModel.isLoading)
                    .padding()
                    
                    Spacer()
                }
            }
            .navigationBarItems(trailing: Button("Done") {
                dismiss()
            })
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .foregroundColor(.green)
            
            Text(text)
                .font(.body)
        }
    }
}

struct SubscriptionPlanCard: View {
    let title: String
    let price: String
    let period: String
    var savings: String?
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(title)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        HStack(alignment: .firstTextBaseline, spacing: 5) {
                            Text(price)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            
                            Text(period)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    if let savings = savings {
                        Text(savings)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.green.opacity(0.2))
                            .foregroundColor(.green)
                            .cornerRadius(8)
                    }
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.blue)
                            .font(.title2)
                    }
                }
            }
            .padding()
            .background(isSelected ? Color.blue.opacity(0.1) : Color(.systemGray6))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

@MainActor
class SubscriptionViewModel: ObservableObject {
    @Published var selectedPlan = ""
    @Published var selectedAmount = 0.0
    @Published var isLoading = false
    @Published var subscriptionActive = false
    
    private let apiService = APIService.shared
    
    func selectPlan(_ plan: String, amount: Double) {
        selectedPlan = plan
        selectedAmount = amount
    }
    
    func subscribe() async {
        isLoading = true
        
        do {
            _ = try await apiService.createSubscription(planType: selectedPlan, amount: selectedAmount)
            subscriptionActive = true
            isLoading = false
        } catch {
            print("Subscription error: \(error)")
            isLoading = false
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthenticationManager())
        .environmentObject(MedicationManager())
}
