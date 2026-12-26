import Foundation
import Security

/// Holds the private Roboflow key on this phone only.
/// For testing: before the app is published, train your own model or send the requests through your own server.
protocol MachineKeyStoring {
    func load() -> String?
    func save(_ key: String) -> Bool
}

struct KeychainMachineKeyStore: MachineKeyStoring {
    // Same names as before, so a key that is already saved keeps working.
    private func baseQuery() -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "gymdetect.roboflow",
            kSecAttrAccount as String: "api-key"
        ]
    }

    func load() -> String? {
        var search = baseQuery()
        search[kSecReturnData as String] = true
        var item: CFTypeRef?
        guard SecItemCopyMatching(search as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func save(_ key: String) -> Bool {
        SecItemDelete(baseQuery() as CFDictionary)
        var item = baseQuery()
        item[kSecValueData as String] = Data(key.utf8)
        item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(item as CFDictionary, nil) == errSecSuccess
    }
}
