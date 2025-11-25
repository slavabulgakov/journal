import Foundation

struct SecurityScopedURL {
    let original: URL

    func access<T>(_ block: (URL) throws(JournalError) -> T) throws(JournalError) -> T {
        if original.startAccessingSecurityScopedResource() {
            let result = try block(original)
            original.stopAccessingSecurityScopedResource()
            return result
        } else {
            return try block(original)
        }
    }

    func resourceValues(forKeys keys: Set<URLResourceKey>) throws(JournalError) -> URLResourceValues {
        try access { url throws(JournalError) -> URLResourceValues in
            try JournalError.wrap(url.resourceValues(forKeys: keys))
        }
    }
}

extension URL {
    var secure: SecurityScopedURL {
        SecurityScopedURL(original: self)
    }
}
