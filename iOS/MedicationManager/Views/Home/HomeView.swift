//
//  HomeView.swift
//  MedicationManager
//
//  Main home screen with treatment recommendations
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @StateObject private var medicationManager = MedicationManager()
    @State private var showMedicalProfileSetup = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Welcome Section
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Welcome back,")
                            .font(.title3)
                            .foregroundColor(.secondary)
                        
                        Text(authManager.currentUser?.fullName ?? "User")
                            .font(.title)
                            .fontWeight(.bold)
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    
                    // Medical Profile Card
                    if medicationManager.medicalConditions.isEmpty {
                        Button(action: { showMedicalProfileSetup = true }) {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Image(systemName: "heart.text.square.fill")
                                        .font(.largeTitle)
                                        .foregroundColor(.red)
                                    
                                    VStack(alignment: .leading) {
                                        Text("Complete Your Profile")
                                            .font(.headline)
                                            .foregroundColor(.primary)
                                        
                                        Text("Add your medical conditions for personalized recommendations")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(15)
                        }
                        .padding(.horizontal)
                    } else {
                        medicalProfileSummary
                    }
                    
                    // Treatment Recommendations
                    if !medicationManager.recommendations.isEmpty {
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Recommended Medications")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 15) {
                                    ForEach(medicationManager.recommendations) { medication in
                                        NavigationLink(destination: MedicationDetailView(medication: medication)) {
                                            MedicationCard(medication: medication)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    // Get Recommendations Button
                    if !medicationManager.medicalConditions.isEmpty {
                        Button(action: {
                            Task {
                                await medicationManager.getRecommendations()
                            }
                        }) {
                            HStack {
                                Image(systemName: "sparkles")
                                Text("Get Treatment Recommendations")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        .padding(.horizontal)
                    }
                    
                    // Quick Actions
                    quickActionsSection
                    
                    Spacer()
                }
            }
            .navigationTitle("Home")
            .sheet(isPresented: $showMedicalProfileSetup) {
                MedicalProfileView()
                    .environmentObject(medicationManager)
            }
        }
    }
    
    var medicalProfileSummary: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Your Medical Profile")
                    .font(.headline)
                
                Spacer()
                
                Button("Edit") {
                    showMedicalProfileSetup = true
                }
                .font(.caption)
            }
            
            if !medicationManager.medicalConditions.isEmpty {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Conditions:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(medicationManager.medicalConditions.joined(separator: ", "))
                        .font(.body)
                }
            }
            
            if !medicationManager.symptoms.isEmpty {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Symptoms:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(medicationManager.symptoms.joined(separator: ", "))
                        .font(.body)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(15)
        .padding(.horizontal)
    }
    
    var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Quick Actions")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                QuickActionCard(
                    icon: "magnifyingglass",
                    title: "Search Medications",
                    color: .blue
                )
                
                QuickActionCard(
                    icon: "calendar.badge.clock",
                    title: "View Schedule",
                    color: .green
                )
                
                QuickActionCard(
                    icon: "cart.fill",
                    title: "My Orders",
                    color: .orange
                )
                
                QuickActionCard(
                    icon: "gearshape.fill",
                    title: "Settings",
                    color: .gray
                )
            }
            .padding(.horizontal)
        }
    }
}

struct MedicationCard: View {
    let medication: Medication
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "pills.fill")
                    .foregroundColor(.blue)
                
                Spacer()
                
                Text("$\(medication.price, specifier: "%.2f")")
                    .font(.headline)
                    .foregroundColor(.green)
            }
            
            Text(medication.name)
                .font(.headline)
                .foregroundColor(.primary)
                .lineLimit(2)
            
            if let description = medication.description {
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            HStack {
                Text(medication.pharmacyName ?? "Pharmacy")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if medication.stockQuantity > 0 {
                    HStack(spacing: 3) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("In Stock")
                            .font(.caption2)
                            .foregroundColor(.green)
                    }
                }
            }
        }
        .padding()
        .frame(width: 250)
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(15)
    }
}

#Preview {
    HomeView()
        .environmentObject(AuthenticationManager())
}
