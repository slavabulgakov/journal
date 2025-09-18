import Foundation

struct SecurityScopedURL {
    let original: URL

    func access<T>(_ block: (URL) throws -> T) rethrows -> T {
        if original.startAccessingSecurityScopedResource() {
            let result = try block(original)
            original.stopAccessingSecurityScopedResource()
            return result
        } else {
            return try block(original)
        }
    }

    func resourceValues(forKeys keys: Set<URLResourceKey>) throws -> URLResourceValues {
        try access { url in
            try url.resourceValues(forKeys: keys)
        }
    }
}

extension URL {
    var secure: SecurityScopedURL {
        SecurityScopedURL(original: self)
    }
}
