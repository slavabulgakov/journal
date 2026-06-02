import CallKit

extension CXCallDirectoryManager {
    func journalIsExtensionEnabled(withIdentifier identifier: String) async -> Bool {
        do {
            return try await enabledStatusForExtension(withIdentifier: identifier) == .enabled
        } catch {
            log(JournalError.unexpected(originalError: error))
            return false
        }
    }
}
