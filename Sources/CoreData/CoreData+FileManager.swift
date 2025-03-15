import Foundation

extension CoreData {
    struct FileManager {
        let isCloudKitSyncDisabled = Constants.isCloudKitSyncDisabledByProcessArgument || UserDefaults.appGroup.bool(forKey: Constants.isCloudKitSyncDisabled)
        private let fileManager = Foundation.FileManager.default
        private var online: Bool { !isCloudKitSyncDisabled }

        var dbExist: Bool {
            fileManager.fileExists(atPath: makeStoreURL().path)
        }
        
        func makeStoreURL() -> URL {
            makeDBDirectoryURL().appendingPathComponent("\(Constants.dbName).sqlite")
        }
        
        func makeDBDirectory() throws(JournalError) {
            try JournalError.wrap(fileManager.createDirectory(at: makeDBDirectoryURL(), withIntermediateDirectories: true))
        }
        
        func makeDBDirectoryURL() -> URL {
            fileManager.containerURL(forSecurityApplicationGroupIdentifier: Constants.appGroupIdentifier)!
                .appendingPathComponent("Library")
                .appendingPathComponent("Application Support")
                .appendingPathComponent(online ? "online" : "offline")
        }
        
        func pasteDefaultDB() throws(JournalError) {
            try makeDBDirectory()
            let baseDestination = makeDBDirectoryURL()
            let defaultDataSetFolderName = "DefaultDataSet"
            let source = try Bundle.main.url(forResource: defaultDataSetFolderName, withExtension: nil).unwrap()
            let enumerator = try fileManager.enumerator(at: source, includingPropertiesForKeys: nil).unwrap()
            for case let url as URL in enumerator {
                let relativePath = url.absoluteString.removeFirstSubstring(source.absoluteString)
                let destination = try URL(string: relativePath, relativeTo: baseDestination).unwrap()
                let values = try JournalError.wrap(url.resourceValues(forKeys: [.isDirectoryKey]))
                if values.isDirectory == true {
                    try JournalError.wrap(fileManager.createDirectory(at: destination, withIntermediateDirectories: true))
                } else {
                    try JournalError.wrap(fileManager.copyItem(at: url, to: destination))
                }
            }
            
        }
        
        func removeCurrentDB() throws(JournalError) {
            try JournalError.wrap(fileManager.removeItem(at: makeDBDirectoryURL())) 
        }
    }
}
