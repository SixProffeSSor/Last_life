//
//  OrdersView.swift
//  MedicationManager
//
//  Order history and tracking
//

import SwiftUI

struct OrdersView: View {
    @StateObject private var orderManager = OrderManager()
    @State private var selectedOrder: Order?
    @State private var showTrackingDetails = false
    
    var body: some View {
        NavigationView {
            Group {
                if orderManager.isLoading && orderManager.orders.isEmpty {
                    ProgressView()
                } else if orderManager.orders.isEmpty {
                    emptyStateView
                } else {
                    ordersList
                }
            }
            .navigationTitle("My Orders")
            .onAppear {
                Task {
                    await orderManager.loadOrders()
                }
            }
            .sheet(isPresented: $showTrackingDetails) {
                if let order = selectedOrder {
                    OrderTrackingView(order: order)
                        .environmentObject(orderManager)
                }
            }
        }
    }
    
    var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "cart")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Orders Yet")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("Your medication orders will appear here")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    var ordersList: some View {
        List {
            ForEach(orderManager.orders) { order in
                OrderRowView(order: order)
                    .onTapGesture {
                        selectedOrder = order
                        showTrackingDetails = true
                    }
            }
        }
        .refreshable {
            await orderManager.loadOrders()
        }
    }
}

struct OrderRowView: View {
    let order: Order
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Order #\(order.id)")
                    .font(.headline)
                
                Spacer()
                
                StatusBadge(status: order.status)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Quantity: \(order.quantity)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text(order.createdAt, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 5) {
                    Text("$\(order.totalAmount, specifier: "%.2f")")
                        .font(.headline)
                        .foregroundColor(.green)
                    
                    Text(order.paymentStatus.capitalized)
                        .font(.caption)
                        .foregroundColor(order.paymentStatus == "completed" ? .green : .orange)
                }
            }
            
            if let trackingNumber = order.trackingNumber {
                HStack {
                    Image(systemName: "shippingbox.fill")
                        .foregroundColor(.blue)
                    
                    Text("Tracking: \(trackingNumber)")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding(.vertical, 5)
    }
}

struct StatusBadge: View {
    let status: String
    
    var color: Color {
        switch status.lowercased() {
        case "pending": return .orange
        case "confirmed", "processing": return .blue
        case "shipped": return .purple
        case "delivered": return .green
        case "cancelled": return .red
        default: return .gray
        }
    }
    
    var body: some View {
        Text(status.capitalized)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .cornerRadius(8)
    }
}

struct OrderTrackingView: View {
    let order: Order
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var orderManager: OrderManager
    @State private var showPaymentOptions = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Order Header
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Order #\(order.id)")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            StatusBadge(status: order.status)
                        }
                        
                        Text("Placed on \(order.createdAt, style: .date)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    
                    Divider()
                    
                    // Order Details
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Order Details")
                            .font(.headline)
                        
                        DetailRow(title: "Quantity", value: "\(order.quantity)")
                        DetailRow(title: "Total Amount", value: "$\(order.totalAmount, specifier: "%.2f")")
                        DetailRow(title: "Delivery Method", value: order.deliveryMethod.capitalized)
                        DetailRow(title: "Payment Status", value: order.paymentStatus.capitalized)
                        
                        if let paymentMethod = order.paymentMethod {
                            DetailRow(title: "Payment Method", value: paymentMethod)
                        }
                    }
                    .padding()
                    
                    // Delivery Address
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Delivery Address")
                            .font(.headline)
                        
                        Text(order.deliveryAddress)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    
                    // Tracking Information
                    if let trackingNumber = order.trackingNumber {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Tracking Information")
                                .font(.headline)
                            
                            HStack {
                                Text("Tracking Number:")
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                Text(trackingNumber)
                                    .fontWeight(.semibold)
                            }
                            
                            if let deliveryStatus = order.deliveryStatus {
                                HStack {
                                    Text("Delivery Status:")
                                        .foregroundColor(.secondary)
                                    
                                    Spacer()
                                    
                                    Text(deliveryStatus.capitalized)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .padding()
                    }
                    
                    // Payment Button
                    if order.paymentStatus == "pending" {
                        Button(action: {
                            showPaymentOptions = true
                        }) {
                            HStack {
                                Image(systemName: "creditcard.fill")
                                Text("Process Payment")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        .padding()
                    }
                }
            }
            .navigationBarItems(trailing: Button("Done") {
                dismiss()
            })
            .sheet(isPresented: $showPaymentOptions) {
                PaymentOptionsView(order: order)
                    .environmentObject(orderManager)
            }
        }
    }
}

struct PaymentOptionsView: View {
    let order: Order
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var orderManager: OrderManager
    @State private var selectedMethod = "credit_card"
    
    let paymentMethods = [
        ("credit_card", "Credit Card", "creditcard.fill"),
        ("debit_card", "Debit Card", "creditcard"),
        ("paypal", "PayPal", "dollarsign.circle.fill"),
        ("apple_pay", "Apple Pay", "apple.logo")
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Select Payment Method")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding()
                
                ForEach(paymentMethods, id: \.0) { method in
                    Button(action: {
                        selectedMethod = method.0
                    }) {
                        HStack {
                            Image(systemName: method.2)
                                .font(.title2)
                                .foregroundColor(.blue)
                            
                            Text(method.1)
                                .font(.body)
                            
                            Spacer()
                            
                            if selectedMethod == method.0 {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal)
                
                Spacer()
                
                Button(action: {
                    processPayment()
                }) {
                    HStack {
                        Image(systemName: "checkmark")
                        Text("Confirm Payment - $\(order.totalAmount, specifier: "%.2f")")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .padding()
            }
            .navigationBarItems(trailing: Button("Cancel") {
                dismiss()
            })
        }
    }
    
    func processPayment() {
        Task {
            await orderManager.updatePaymentStatus(
                orderId: order.id,
                status: "completed",
                method: selectedMethod
            )
            dismiss()
        }
    }
}

#Preview {
    OrdersView()
}
