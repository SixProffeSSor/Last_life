//
//  MedicalProfileView.swift
//  MedicationManager
//
//  Medical profile input and management
//

import SwiftUI

struct MedicalProfileView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var medicationManager: MedicationManager
    
    @State private var conditions: [String] = []
    @State private var currentMedications: [String] = []
    @State private var symptoms: [String] = []
    @State private var allergies: [String] = []
    
    @State private var newCondition = ""
    @State private var newMedication = ""
    @State private var newSymptom = ""
    @State private var newAllergy = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Medical Conditions")) {
                    ForEach(conditions, id: \.self) { condition in
                        Text(condition)
                    }
                    .onDelete { indexSet in
                        conditions.remove(atOffsets: indexSet)
                    }
                    
                    HStack {
                        TextField("Add condition", text: $newCondition)
                        Button("Add") {
                            if !newCondition.isEmpty {
                                conditions.append(newCondition)
                                newCondition = ""
                            }
                        }
                        .disabled(newCondition.isEmpty)
                    }
                }
                
                Section(header: Text("Current Medications")) {
                    ForEach(currentMedications, id: \.self) { medication in
                        Text(medication)
                    }
                    .onDelete { indexSet in
                        currentMedications.remove(atOffsets: indexSet)
                    }
                    
                    HStack {
                        TextField("Add medication", text: $newMedication)
                        Button("Add") {
                            if !newMedication.isEmpty {
                                currentMedications.append(newMedication)
                                newMedication = ""
                            }
                        }
                        .disabled(newMedication.isEmpty)
                    }
                }
                
                Section(header: Text("Symptoms")) {
                    ForEach(symptoms, id: \.self) { symptom in
                        Text(symptom)
                    }
                    .onDelete { indexSet in
                        symptoms.remove(atOffsets: indexSet)
                    }
                    
                    HStack {
                        TextField("Add symptom", text: $newSymptom)
                        Button("Add") {
                            if !newSymptom.isEmpty {
                                symptoms.append(newSymptom)
                                newSymptom = ""
                            }
                        }
                        .disabled(newSymptom.isEmpty)
                    }
                }
                
                Section(header: Text("Allergies")) {
                    ForEach(allergies, id: \.self) { allergy in
                        Text(allergy)
                    }
                    .onDelete { indexSet in
                        allergies.remove(atOffsets: indexSet)
                    }
                    
                    HStack {
                        TextField("Add allergy", text: $newAllergy)
                        Button("Add") {
                            if !newAllergy.isEmpty {
                                allergies.append(newAllergy)
                                newAllergy = ""
                            }
                        }
                        .disabled(newAllergy.isEmpty)
                    }
                }
            }
            .navigationTitle("Medical Profile")
            .navigationBarItems(
                leading: Button("Cancel") {
                    dismiss()
                },
                trailing: Button("Save") {
                    saveProfile()
                }
            )
        }
        .onAppear {
            loadExistingProfile()
        }
    }
    
    func loadExistingProfile() {
        conditions = medicationManager.medicalConditions
        currentMedications = medicationManager.currentMedications
        symptoms = medicationManager.symptoms
        allergies = medicationManager.allergies
    }
    
    func saveProfile() {
        medicationManager.updateMedicalProfile(
            conditions: conditions,
            medications: currentMedications,
            symptoms: symptoms,
            allergies: allergies
        )
        dismiss()
    }
}

#Preview {
    MedicalProfileView()
        .environmentObject(MedicationManager())
}
