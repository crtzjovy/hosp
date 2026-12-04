import SwiftUI

struct PatientsView: View {
    @EnvironmentObject var store: Store
    @State private var search = ""
    @State private var draft = Patient()
    @State private var adding = false

    var body: some View {
        List {
            ForEach($store.db.patients) { $p in
                if search.isEmpty || p.name.localizedCaseInsensitiveContains(search) {
                    NavigationLink { PatientDetail(patient: $p) } label: {
                        VStack(alignment: .leading) {
                            Text(p.name)
                            Text("\(p.gender), \(p.age) yrs  \(p.phone)").font(.caption)
                        }
                    }
                }
            }
        }
        .searchable(text: $search)
        .navigationTitle("Patients")
        .toolbar { Button("Add") { draft = Patient(); adding = true } }
        .sheet(isPresented: $adding) {
            NavigationStack {
                Form { PatientFields(patient: $draft) }
                    .navigationTitle("New patient")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button("Cancel") { adding = false } }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") { store.db.patients.append(draft); adding = false }
                                .disabled(draft.name.isEmpty)
                        }
                    }
            }
        }
    }
}

struct PatientFields: View {
    @Binding var patient: Patient
    var body: some View {
        TextField("Full name", text: $patient.name)
        TextField("Age", text: $patient.age).keyboardType(.numberPad)
        Picker("Gender", selection: $patient.gender) {
            Text("Female").tag("Female")
            Text("Male").tag("Male")
        }
        TextField("Phone", text: $patient.phone).keyboardType(.phonePad)
        TextField("Blood group", text: $patient.bloodGroup)
    }
}

struct PatientDetail: View {
    @EnvironmentObject var store: Store
    @Binding var patient: Patient
    @State private var diagnosis = ""
    @State private var treatment = ""

    var body: some View {
        Form {
            Section("Details") { PatientFields(patient: $patient) }
            if store.currentUser?.role == .doctor || store.currentUser?.role == .admin {
                Section("New medical record") {
                    TextField("Diagnosis", text: $diagnosis)
                    TextField("Treatment / prescription", text: $treatment)
                    Button("Add record") {
                        patient.records.insert(MedicalRecord(diagnosis: diagnosis, treatment: treatment), at: 0)
                        diagnosis = ""; treatment = ""
                    }
                    .disabled(diagnosis.isEmpty)
                }
                Section("History") {
                    ForEach(patient.records) { r in
                        VStack(alignment: .leading) {
                            Text(r.diagnosis).bold()
                            Text(r.treatment)
                            Text(r.date, style: .date).font(.caption)
                        }
                    }
                }
            }
        }
        .navigationTitle(patient.name)
    }
}
