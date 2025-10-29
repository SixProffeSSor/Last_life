//
//  MedicationManager.swift
//  MedicationManager
//
//  Manages medication data, schedules, and treatment plans
//

import Foundation
import SwiftUI

@MainActor
class MedicationManager: ObservableObject {
    @Published var medications: [Medication] = []
    @Published var schedules: [MedicationSchedule] = []
    @Published var treatmentPlan: TreatmentPlan?
    @Published var recommendations: [Medication] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Medical profile
    @Published var medicalConditions: [String] = []
    @Published var currentMedications: [String] = []
    @Published var symptoms: [String] = []
    @Published var allergies: [String] = []
    
    private let apiService = APIService.shared
    
    init() {
        loadMedicalProfile()
    }
    
    // MARK: - Medical Profile
    
    func loadMedicalProfile() {
        if let data = UserDefaults.standard.data(forKey: "medicalProfile"),
           let profile = try? JSONDecoder().decode(MedicalProfile.self, from: data) {
            medicalConditions = profile.conditions
            currentMedications = profile.currentMedications
            symptoms = profile.symptoms
            allergies = profile.allergies
        }
    }
    
    func saveMedicalProfile() {
        let profile = MedicalProfile(
            conditions: medicalConditions,
            currentMedications: currentMedications,
            symptoms: symptoms,
            allergies: allergies
        )
        
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: "medicalProfile")
        }
    }
    
    func updateMedicalProfile(
        conditions: [String],
        medications: [String],
        symptoms: [String],
        allergies: [String]
    ) {
        self.medicalConditions = conditions
        self.currentMedications = medications
        self.symptoms = symptoms
        self.allergies = allergies
        saveMedicalProfile()
    }
    
    // MARK: - Search Medications
    
    func searchMedications(query: String) async {
        guard !query.isEmpty else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            medications = try await apiService.searchMedications(query: query)
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
    
    // MARK: - Treatment Recommendations
    
    func getRecommendations() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService.getRecommendations(
                conditions: medicalConditions,
                symptoms: symptoms
            )
            
            recommendations = response.recommendations
            treatmentPlan = response.treatmentPlan
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
    
    // MARK: - Schedule Management
    
    func createScheduleFromTreatmentPlan() {
        guard let plan = treatmentPlan else { return }
        
        // Convert treatment plan schedules to medication schedules
        // In a production app, this would create actual schedules in the database
        // For now, we'll store them locally
        
        let schedulesData = plan.suggestedSchedule.map { item in
            [
                "medicationName": item.medicationName,
                "dosage": item.dosage,
                "frequency": item.frequency,
                "times": item.times,
                "instructions": item.instructions,
                "durationDays": item.durationDays
            ] as [String : Any]
        }
        
        if let data = try? JSONSerialization.data(withJSONObject: schedulesData) {
            UserDefaults.standard.set(data, forKey: "medicationSchedules")
        }
    }
    
    func loadSchedules() {
        guard let data = UserDefaults.standard.data(forKey: "medicationSchedules"),
              let schedulesData = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return
        }
        
        // Parse and display schedules
        // In production, fetch from server
    }
}
