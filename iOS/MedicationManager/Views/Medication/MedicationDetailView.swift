//
//  MedicationDetailView.swift
//  MedicationManager
//
//  Detailed medication information and ordering
//

import SwiftUI

struct MedicationDetailView: View {
    let medication: Medication
    @StateObject private var orderManager = OrderManager()
    @State private var quantity = 1
    @State private var selectedDeliveryMethod = "standard"
    @State private var deliveryAddress = ""
    @State private var showOrderConfirmation = false
    @State private var showAddressInput = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: "pills.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            Text("$\(medication.price, specifier: "%.2f")")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                            
                            if medication.stockQuantity > 0 {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text("\(medication.stockQuantity) in stock")
                                        .font(.caption)
                                }
                            } else {
                                HStack {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.red)
                                    Text("Out of stock")
                                        .font(.caption)
                                }
                            }
                        }
                    }
                    
                    Text(medication.name)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text(medication.pharmacyName ?? "Pharmacy")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                
                Divider()
                
                // Description
                if let description = medication.description {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Description")
                            .font(.headline)
                        
                        Text(description)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                }
                
                // Details
                VStack(alignment: .leading, spacing: 15) {
                    Text("Details")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    VStack(spacing: 10) {
                        DetailRow(title: "Category", value: medication.category ?? "N/A")
                        DetailRow(title: "Dosage Form", value: medication.dosageForm ?? "N/A")
                        DetailRow(
                            title: "Prescription Required",
                            value: (medication.requiresPrescription ?? false) ? "Yes" : "No"
                        )
                        DetailRow(
                            title: "Delivery Methods",
                            value: medication.deliveryMethodsList.joined(separator: ", ")
                        )
                    }
                    .padding(.horizontal)
                }
                
                Divider()
                
                // Order Section
                if medication.stockQuantity > 0 {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Place Order")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        VStack(spacing: 15) {
                            // Quantity Selector
                            HStack {
                                Text("Quantity:")
                                    .font(.body)
                                
                                Spacer()
                                
                                Button(action: {
                                    if quantity > 1 {
                                        quantity -= 1
                                    }
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.blue)
                                }
                                
                                Text("\(quantity)")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .frame(width: 50)
                                
                                Button(action: {
                                    if quantity < medication.stockQuantity {
                                        quantity += 1
                                    }
                                }) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                            
                            // Delivery Method
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Delivery Method:")
                                    .font(.body)
                                
                                ForEach(medication.deliveryMethodsList, id: \.self) { method in
                                    Button(action: {
                                        selectedDeliveryMethod = method
                                    }) {
                                        HStack {
                                            Image(systemName: selectedDeliveryMethod == method ? "checkmark.circle.fill" : "circle")
                                            Text(method.capitalized)
                                            Spacer()
                                        }
                                        .foregroundColor(selectedDeliveryMethod == method ? .blue : .primary)
                                        .padding()
                                        .background(Color(.systemGray6))
                                        .cornerRadius(10)
                                    }
                                }
                            }
                            
                            // Total
                            HStack {
                                Text("Total:")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                
                                Spacer()
                                
                                Text("$\(medication.price * Double(quantity), specifier: "%.2f")")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                            
                            // Order Button
                            Button(action: {
                                showAddressInput = true
                            }) {
                                HStack {
                                    Image(systemName: "cart.fill")
                                    Text("Place Order")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                Spacer()
            }
        }
        .navigationTitle("Medication Details")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddressInput) {
            AddressInputView(
                deliveryAddress: $deliveryAddress,
                onConfirm: placeOrder
            )
        }
        .alert("Order Placed", isPresented: $showOrderConfirmation) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your order has been placed successfully!")
        }
    }
    
    func placeOrder() {
        guard !deliveryAddress.isEmpty else { return }
        
        Task {
            let order = await orderManager.createOrder(
                medication: medication,
                quantity: quantity,
                deliveryAddress: deliveryAddress,
                deliveryMethod: selectedDeliveryMethod
            )
            
            if order != nil {
                showOrderConfirmation = true
            }
        }
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.body)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .fontWeight(.medium)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct AddressInputView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var deliveryAddress: String
    let onConfirm: () -> Void
    
    @State private var street = ""
    @State private var city = ""
    @State private var state = ""
    @State private var zipCode = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Delivery Address")) {
                    TextField("Street Address", text: $street)
                    TextField("City", text: $city)
                    TextField("State", text: $state)
                    TextField("ZIP Code", text: $zipCode)
                        .keyboardType(.numberPad)
                }
            }
            .navigationTitle("Delivery Address")
            .navigationBarItems(
                leading: Button("Cancel") {
                    dismiss()
                },
                trailing: Button("Confirm") {
                    deliveryAddress = "\(street), \(city), \(state) \(zipCode)"
                    onConfirm()
                    dismiss()
                }
                .disabled(street.isEmpty || city.isEmpty || state.isEmpty || zipCode.isEmpty)
            )
        }
    }
}

#Preview {
    NavigationView {
        MedicationDetailView(
            medication: Medication(
                id: 1,
                name: "Ibuprofen 200mg",
                description: "Pain reliever and fever reducer",
                pharmacyId: "pharmacy_001",
                pharmacyName: "HealthPlus Pharmacy",
                stockQuantity: 100,
                price: 12.99,
                deliveryMethods: "standard,express",
                category: "Pain Relief",
                requiresPrescription: false,
                dosageForm: "tablet",
                lastUpdated: Date()
            )
        )
    }
}
