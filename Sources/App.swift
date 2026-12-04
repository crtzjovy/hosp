import SwiftUI

@main
struct HospitalApp: App {
    @StateObject private var store = Store()
    var body: some Scene {
        WindowGroup {
            Group {
                if store.currentUser == nil { LoginView() } else { HomeView() }
            }
            .environmentObject(store)
        }
    }
}

struct LoginView: View {
    @EnvironmentObject var store: Store
    @State private var username = ""
    @State private var password = ""
    @State private var message = ""
    var firstRun: Bool { store.db.users.isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section(firstRun ? "Create the administrator account" : "Sign in") {
                    TextField("Username", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Password", text: $password)
                    Button(firstRun ? "Create account" : "Log in") { submit() }
                }
                if !message.isEmpty { Text(message).foregroundColor(.red) }
                if let error = store.storageError { Text(error).foregroundColor(.red) }
            }
            .navigationTitle("Hospital Manager")
        }
    }

    func submit() {
        if firstRun {
            if let error = store.addUser(username, password, .admin) { message = error; return }
        }
        if !store.login(username, password) { message = "Wrong username or password." }
        password = ""
    }
}

struct HomeView: View {
    @EnvironmentObject var store: Store

    func allowed(_ roles: [Role]) -> Bool {
        guard let role = store.currentUser?.role else { return false }
        return role == .admin || roles.contains(role)
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Dashboard") {
                    LabeledContent("Patients", value: "\(store.db.patients.count)")
                    LabeledContent("Pending appointments", value: "\(store.db.appointments.filter { !$0.done }.count)")
                    LabeledContent("Low stock medicines", value: "\(store.db.medicines.filter { $0.stock < 10 }.count)")
                    if allowed([.cashier]) {
                        LabeledContent("Unpaid (UGX)", value: "\(store.db.bills.filter { !$0.paid }.reduce(0) { $0 + $1.amount })")
                    }
                }
                Section("Modules") {
                    if allowed([.doctor, .receptionist]) { NavigationLink("Patients") { PatientsView() } }
                    if allowed([.receptionist]) { NavigationLink("Doctors") { DoctorsView() } }
                    if allowed([.doctor, .receptionist]) { NavigationLink("Appointments") { AppointmentsView() } }
                    if allowed([.pharmacist]) { NavigationLink("Pharmacy") { PharmacyView() } }
                    if allowed([.cashier]) { NavigationLink("Billing") { BillingView() } }
                    if allowed([]) { NavigationLink("Staff accounts") { StaffView() } }
                }
                if let error = store.storageError { Text(error).foregroundColor(.red) }
                Button("Log out", role: .destructive) { store.currentUser = nil }
            }
            .navigationTitle(store.currentUser?.role.rawValue ?? "")
        }
    }
}
