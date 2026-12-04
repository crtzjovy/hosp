import Foundation

enum Role: String, Codable, CaseIterable, Identifiable {
    case admin = "Admin", doctor = "Doctor", receptionist = "Receptionist", pharmacist = "Pharmacist", cashier = "Cashier"
    var id: String { rawValue }
}

struct User: Codable, Identifiable {
    var id = UUID()
    var username: String
    var role: Role
    var salt: String
    var passwordHash: String
}

struct Patient: Codable, Identifiable {
    var id = UUID()
    var name = ""
    var age = ""
    var gender = "Female"
    var phone = ""
    var bloodGroup = ""
    var records: [MedicalRecord] = []
}

struct MedicalRecord: Codable, Identifiable {
    var id = UUID()
    var date = Date()
    var diagnosis: String
    var treatment: String
}

struct Doctor: Codable, Identifiable {
    var id = UUID()
    var name = ""
    var specialty = ""
    var phone = ""
}

struct Appointment: Codable, Identifiable {
    var id = UUID()
    var patient = ""
    var doctor = ""
    var date = Date()
    var done = false
}

struct Medicine: Codable, Identifiable {
    var id = UUID()
    var name = ""
    var stock = 0
    var price = 0
}

struct Bill: Codable, Identifiable {
    var id = UUID()
    var patient = ""
    var item = ""
    var amount = 0
    var paid = false
    var date = Date()
}

struct Database: Codable {
    var users: [User] = []
    var patients: [Patient] = []
    var doctors: [Doctor] = []
    var appointments: [Appointment] = []
    var medicines: [Medicine] = []
    var bills: [Bill] = []
}
