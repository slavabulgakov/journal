import Foundation

extension CoreData {
    struct FileManager {
        private let fileManager = Foundation.FileManager.default
        private let online: Bool
        
        init(online: Bool) {
            self.online = online
        }
        
        var dbExist: Bool {
            fileManager.fileExists(atPath: makeStoreURL().path)
        }
        
        func makeStoreURL() -> URL {
            makeDBDirectoryURL().appendingPathComponent("\(Constants.dbName).sqlite")
        }
        
        func makeDBDirectory() throws {
            try fileManager.createDirectory(at: makeDBDirectoryURL(), withIntermediateDirectories: true)
        }
        
        func makeDBDirectoryURL() -> URL {
            fileManager.containerURL(forSecurityApplicationGroupIdentifier: Constants.appGroupIdentifier)!
                .appendingPathComponent("Library")
                .appendingPathComponent("Application Support")
                .appendingPathComponent(online ? "online" : "offline")
        }
        
        func pasteDefaultDB() throws {
            try makeDBDirectory()
            let baseDestination = makeDBDirectoryURL()
            let defaultDataSetFolderName = "DefaultDataSet"
            let source = try Bundle.main.url(forResource: defaultDataSetFolderName, withExtension: nil).unwrap()
            let enumerator = try fileManager.enumerator(at: source, includingPropertiesForKeys: nil).unwrap()
            for case let url as URL in enumerator {
                let relativePath = url.absoluteString.removeFirstSubstring(source.absoluteString)
                let destination = try URL(string: relativePath, relativeTo: baseDestination).unwrap()
                if try url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory == true {
                    try fileManager.createDirectory(at: destination, withIntermediateDirectories: true)
                } else {
                    try fileManager.copyItem(at: url, to: destination)
                }
            }
            
        }
        
        func removeCurrentDB() throws {
            try fileManager.removeItem(at: makeDBDirectoryURL())
        }
    }
}

extension String {
    func removeFirstSubstring(_ substring: String) -> String {
        var string = self
        guard let range = string.range(of: substring) else { return string }
        string.removeSubrange(range)
        return string
    }
}
