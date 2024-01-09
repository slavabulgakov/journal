import Foundation

extension CoreData {
    struct FileManager {
        private let fileManager = Foundation.FileManager.default
        private let online: Bool
        
        init(online: Bool) {
            self.online = online
        }
        
        var dbExist: Bool {
            !fileManager.fileExists(atPath: makeStoreURL().path)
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
            let destination = makeStoreURL()
            guard let source = Bundle.main.url(forResource: "DefaultDataSet", withExtension: "sqlite") else { return }
            try makeDBDirectory()
            try fileManager.copyItem(at: source, to: destination)
        }
        
        func removeCurrentDB() throws {
            try fileManager.removeItem(at: makeDBDirectoryURL())
        }
    }
}
