import Foundation
import CryptoKit

final class Store: ObservableObject {
    @Published var db = Database() { didSet { save() } }
    @Published var currentUser: User?
    @Published var storageError: String?
    private var canSave = true

    private let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("hospital.json")

    init() {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do {
            db = try JSONDecoder().decode(Database.self, from: Data(contentsOf: url))
        } catch {
            canSave = false
            storageError = "Saved data could not be read. It has not been overwritten."
        }
    }

    private func save() {
        guard canSave else { return }
        do {
            try JSONEncoder().encode(db).write(to: url, options: [.atomic, .completeFileProtection])
        } catch {
            storageError = "Could not save: \(error.localizedDescription)"
        }
    }

    private func hash(_ password: String, salt: String) -> String {
        var data = Data((salt + password).utf8)
        for _ in 0..<20_000 { data = Data(SHA256.hash(data: data)) }
        return data.base64EncodedString()
    }

    func addUser(_ username: String, _ password: String, _ role: Role) -> String? {
        let name = username.trimmingCharacters(in: .whitespaces).lowercased()
        if name.isEmpty { return "Enter a username." }
        if password.count < 8 { return "Password needs at least 8 characters." }
        if db.users.contains(where: { $0.username == name }) { return "Username already exists." }
        let salt = UUID().uuidString
        db.users.append(User(username: name, role: role, salt: salt, passwordHash: hash(password, salt: salt)))
        return nil
    }

    func login(_ username: String, _ password: String) -> Bool {
        let name = username.trimmingCharacters(in: .whitespaces).lowercased()
        guard let user = db.users.first(where: { $0.username == name }),
              user.passwordHash == hash(password, salt: user.salt) else { return false }
        currentUser = user
        return true
    }
}
