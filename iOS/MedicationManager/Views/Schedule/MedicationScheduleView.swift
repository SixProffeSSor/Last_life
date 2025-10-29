//
//  MedicationScheduleView.swift
//  MedicationManager
//
//  Medication schedule and calendar management
//

import SwiftUI

struct MedicationScheduleView: View {
    @EnvironmentObject var medicationManager: MedicationManager
    @State private var selectedDate = Date()
    @State private var schedules: [LocalScheduleItem] = []
    
    var body: some View {
        NavigationView {
            VStack {
                // Calendar View
                DatePicker(
                    "Select Date",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .padding()
                
                Divider()
                
                // Schedule List
                if schedules.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("No medications scheduled")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("Complete your medical profile to get treatment recommendations")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(schedulesForSelectedDate()) { schedule in
                            ScheduleRow(schedule: schedule)
                        }
                    }
                }
            }
            .navigationTitle("Medication Schedule")
            .onAppear {
                loadSchedules()
            }
        }
    }
    
    func loadSchedules() {
        // Load schedules from UserDefaults
        guard let data = UserDefaults.standard.data(forKey: "medicationSchedules"),
              let schedulesData = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return
        }
        
        schedules = schedulesData.compactMap { dict in
            guard let name = dict["medicationName"] as? String,
                  let dosage = dict["dosage"] as? String,
                  let frequency = dict["frequency"] as? String,
                  let times = dict["times"] as? [String],
                  let instructions = dict["instructions"] as? String else {
                return nil
            }
            
            return LocalScheduleItem(
                medicationName: name,
                dosage: dosage,
                frequency: frequency,
                times: times,
                instructions: instructions,
                startDate: Date(),
                endDate: Calendar.current.date(byAdding: .day, value: 7, to: Date())
            )
        }
    }
    
    func schedulesForSelectedDate() -> [LocalScheduleItem] {
        // In a production app, filter schedules based on selected date
        return schedules
    }
}

struct LocalScheduleItem: Identifiable {
    let id = UUID()
    let medicationName: String
    let dosage: String
    let frequency: String
    let times: [String]
    let instructions: String
    let startDate: Date
    let endDate: Date?
}

struct ScheduleRow: View {
    let schedule: LocalScheduleItem
    @State private var isTaken = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text(schedule.medicationName)
                        .font(.headline)
                    
                    Text(schedule.dosage)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: {
                    isTaken.toggle()
                }) {
                    Image(systemName: isTaken ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(isTaken ? .green : .gray)
                }
            }
            
            // Times
            HStack(spacing: 10) {
                ForEach(schedule.times, id: \.self) { time in
                    Text(time)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(8)
                }
            }
            
            // Instructions
            if !schedule.instructions.isEmpty {
                Text(schedule.instructions)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .italic()
            }
            
            // Frequency
            Text(schedule.frequency)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 5)
    }
}

#Preview {
    MedicationScheduleView()
        .environmentObject(MedicationManager())
}
