import SwiftUI

struct DoctorsView: View {
    @EnvironmentObject var store: Store
    @State private var draft = Doctor()
    var body: some View {
        Form {
            Section("Add doctor") {
                TextField("Name", text: $draft.name)
                TextField("Specialty", text: $draft.specialty)
                TextField("Phone", text: $draft.phone).keyboardType(.phonePad)
                Button("Save") { store.db.doctors.append(draft); draft = Doctor() }.disabled(draft.name.isEmpty)
            }
            Section("Doctors (swipe to delete)") {
                ForEach(store.db.doctors) { d in
                    LabeledContent(d.name, value: d.specialty)
                }
                .onDelete { store.db.doctors.remove(atOffsets: $0) }
            }
        }
        .navigationTitle("Doctors")
    }
}

struct AppointmentsView: View {
    @EnvironmentObject var store: Store
    @State private var draft = Appointment()
    var body: some View {
        Form {
            Section("Book appointment") {
                Picker("Patient", selection: $draft.patient) {
                    Text("Select").tag("")
                    ForEach(store.db.patients) { Text($0.name).tag($0.name) }
                }
                Picker("Doctor", selection: $draft.doctor) {
                    Text("Select").tag("")
                    ForEach(store.db.doctors) { Text($0.name).tag($0.name) }
                }
                DatePicker("When", selection: $draft.date)
                Button("Book") { store.db.appointments.append(draft); draft = Appointment() }
                    .disabled(draft.patient.isEmpty || draft.doctor.isEmpty)
            }
            Section("Appointments (tap circle when done)") {
                ForEach($store.db.appointments) { $a in
                    Toggle(isOn: $a.done) {
                        Text("\(a.patient) with \(a.doctor)")
                        Text(a.date.formatted()).font(.caption)
                    }
                }
                .onDelete { store.db.appointments.remove(atOffsets: $0) }
            }
        }
        .navigationTitle("Appointments")
    }
}

struct PharmacyView: View {
    @EnvironmentObject var store: Store
    @State private var name = ""
    @State private var stock = ""
    @State private var price = ""
    var body: some View {
        Form {
            Section("Add medicine") {
                TextField("Name", text: $name)
                TextField("Quantity", text: $stock).keyboardType(.numberPad)
                TextField("Price (UGX)", text: $price).keyboardType(.numberPad)
                Button("Save") {
                    store.db.medicines.append(Medicine(name: name, stock: Int(stock) ?? 0, price: Int(price) ?? 0))
                    name = ""; stock = ""; price = ""
                }
                .disabled(name.isEmpty || Int(stock) == nil || Int(price) == nil)
            }
            Section("Stock") {
                ForEach($store.db.medicines) { $m in
                    Stepper(value: $m.stock, in: 0...1_000_000) {
                        Text(m.name)
                        Text("\(m.stock) in stock, UGX \(m.price)").font(.caption)
                    }
                }
                .onDelete { store.db.medicines.remove(atOffsets: $0) }
            }
        }
        .navigationTitle("Pharmacy")
    }
}

struct BillingView: View {
    @EnvironmentObject var store: Store
    @State private var patient = ""
    @State private var item = ""
    @State private var amount = ""
    var body: some View {
        Form {
            Section("New bill") {
                Picker("Patient", selection: $patient) {
                    Text("Select").tag("")
                    ForEach(store.db.patients) { Text($0.name).tag($0.name) }
                }
                TextField("Service or item", text: $item)
                TextField("Amount (UGX)", text: $amount).keyboardType(.numberPad)
                Button("Create bill") {
                    store.db.bills.append(Bill(patient: patient, item: item, amount: Int(amount) ?? 0))
                    item = ""; amount = ""
                }
                .disabled(patient.isEmpty || item.isEmpty || (Int(amount) ?? 0) <= 0)
            }
            Section("Bills (switch on when paid)") {
                ForEach($store.db.bills) { $b in
                    Toggle(isOn: $b.paid) {
                        Text("\(b.patient): UGX \(b.amount)")
                        Text(b.item).font(.caption)
                    }
                }
            }
        }
        .navigationTitle("Billing")
    }
}

struct StaffView: View {
    @EnvironmentObject var store: Store
    @State private var username = ""
    @State private var password = ""
    @State private var role = Role.receptionist
    @State private var message = ""
    var body: some View {
        Form {
            Section("Add staff account") {
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Password (8+ characters)", text: $password)
                Picker("Role", selection: $role) {
                    ForEach(Role.allCases) { Text($0.rawValue).tag($0) }
                }
                Button("Create") {
                    if let error = store.addUser(username, password, role) { message = error }
                    else { message = "Account created."; username = ""; password = "" }
                }
                if !message.isEmpty { Text(message) }
            }
            Section("Accounts") {
                ForEach(store.db.users) { LabeledContent($0.username, value: $0.role.rawValue) }
            }
        }
        .navigationTitle("Staff")
    }
}
