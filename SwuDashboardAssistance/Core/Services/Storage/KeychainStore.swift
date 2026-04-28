import Foundation
import Security

public class KeychainStore {
    public static let shared = KeychainStore()
    
    private init() {}
    
    public func save(_ data: Data, forKey key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        // Delete any existing item
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    public func read(forKey key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == errSecSuccess {
            return dataTypeRef as? Data
        }
        return nil
    }
    
    public func delete(forKey key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess
    }
    
    // Helper to store struct directly
    public func saveSession(_ session: AuthSession) -> Bool {
        if let data = try? JSONEncoder().encode(session) {
            return save(data, forKey: "swu.session")
        }
        return false
    }
    
    // Helper to read struct directly
    public func readSession() -> AuthSession? {
        if let data = read(forKey: "swu.session"),
           let session = try? JSONDecoder().decode(AuthSession.self, from: data) {
            return session
        }
        return nil
    }
    
    public func clearSession() {
        _ = delete(forKey: "swu.session")
    }
}
