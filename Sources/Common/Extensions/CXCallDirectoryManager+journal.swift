import CallKit

extension CXCallDirectoryManager {
    var journal: CXCallDirectoryManager.Journal { .init(context: self) }

    struct Journal {
        var context: CXCallDirectoryManager

        func isExtensionEnabled() async -> Bool {
            do {
                return try await context.enabledStatusForExtension(withIdentifier: Constants.callDirectoryExtensionIdentifier) == .enabled
            } catch {
                #if targetEnvironment(simulator)
                if let cxError = CXErrorCodeCallDirectoryManagerError(error: error), cxError.code == .unknown {
                    return false
                }
                #endif
                log(JournalError.unexpected(originalError: error))
                return false
            }
        }

        func reloadExtension() {
            context.reloadExtension(withIdentifier: Constants.callDirectoryExtensionIdentifier) { error in
                guard let error else { return }
                if let cxError = CXErrorCodeCallDirectoryManagerError(error: error) {
                    if cxError.code == .extensionDisabled {
                        return
                    }
                    #if targetEnvironment(simulator)
                    if cxError.code == .unknown {
                        return
                    }
                    #endif
                }
                log(JournalError.unexpected(originalError: error))
            }
        }
    }
}

extension CXErrorCodeCallDirectoryManagerError {
    init?(error: Error) {
        let nsError = error as NSError
        guard nsError.domain == Self.errorDomain else {
            return nil
        }
        self.init(_nsError: nsError)
    }
}
