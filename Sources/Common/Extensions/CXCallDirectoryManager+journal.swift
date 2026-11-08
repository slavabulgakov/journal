import CallKit

extension CXCallDirectoryManager {
    var journal: CXCallDirectoryManager.Journal { .init(context: self) }

    struct Journal {
        var context: CXCallDirectoryManager

        func isExtensionEnabled() async -> Bool {
            do {
                return try await context.enabledStatusForExtension(withIdentifier: Constants.callDirectoryExtensionIdentifier) == .enabled
            } catch {
                if Self.shouldIgnore(error) {
                    return false
                }
                log(JournalError.unexpected(originalError: error))
                return false
            }
        }

        func reloadExtension() {
            context.reloadExtension(withIdentifier: Constants.callDirectoryExtensionIdentifier) { error in
                guard let error else { return }
                if Self.shouldIgnore(error) {
                    return
                }
                log(JournalError.unexpected(originalError: error))
            }
        }

        private static func shouldIgnore(_ error: Error) -> Bool {
            if let cxError = CXErrorCodeCallDirectoryManagerError(error: error), cxError.code == .extensionDisabled {
                return true
            }
            #if targetEnvironment(simulator)
            if let cxError = CXErrorCodeCallDirectoryManagerError(error: error), cxError.code == .unknown {
                return true
            }
            #endif
            return (error as NSError).isCallDirectoryServiceInvalidated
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

private extension NSError {
    var isCallDirectoryServiceInvalidated: Bool {
        guard domain == NSCocoaErrorDomain, code == 4099 else {
            return false
        }
        let debugDescription = userInfo[NSDebugDescriptionErrorKey] as? String
        return debugDescription?.contains("com.apple.CallKit.CallDirectory") == true
    }
}
