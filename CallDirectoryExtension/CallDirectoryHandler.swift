import CallKit
import Sentry
import CoreData

class CallDirectoryHandler: CXCallDirectoryProvider {
    struct PhoneNumberDTO {
        var number: Int64
        var title: String

        init(_ dictionary: NSDictionary) throws(JournalError) {
            guard let number = dictionary[#keyPath(PhoneNumber.number)] as? Int64, let title = dictionary[#keyPath(PhoneNumber.title)] as? String else {
                throw JournalError.unexpected()
            }
            self.number = number
            self.title = title
        }
    }

    override func beginRequest(with context: CXCallDirectoryExtensionContext) {
        SentrySDK.start()
        context.delegate = self

        nonisolated(unsafe) let unsafeContext = context
        let managedObjectContext = makeBackgroundContext()
        managedObjectContext.perform {
            let requestStart = Date()
            let timestampManager = TimestampManager()
            let timestampKey = Constants.lastHandledPhoneNumberTimestampKey
            timestampManager.registerKey(timestampKey)

            do throws(JournalError) {
                if unsafeContext.isIncremental {
                    let lastTimestamp = timestampManager.lastTimestamp(for: timestampKey) ?? .distantPast
                    try Self.addIncrementalIdentificationPhoneNumbers(
                        to: unsafeContext,
                        managedObjectContext: managedObjectContext,
                        lastTimestamp: lastTimestamp
                    )
                    try Self.removeIncrementalIdentificationPhoneNumbers(
                        to: unsafeContext,
                        managedObjectContext: managedObjectContext,
                        lastTimestamp: lastTimestamp
                    )
                } else {
                    try Self.addAllIdentificationPhoneNumbers(
                        to: unsafeContext,
                        managedObjectContext: managedObjectContext
                    )
                }

                // Record the most-recently loaded set of identification entries in data store for the next incremental load...
                timestampManager.updateLastTimestamp(for: timestampKey, to: requestStart)
            } catch {
                log(error)
            }
            unsafeContext.completeRequest()
        }
    }

    private func makeBackgroundContext() -> NSManagedObjectContext {
        let fileManager = JournalFileManager()
        let persistentContainer = NSPersistentContainer(name: Constants.dbName)
        let description = NSPersistentStoreDescription(url: fileManager.makeStoreURL())
        description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        persistentContainer.persistentStoreDescriptions = [description]
        persistentContainer.loadPersistentStores()
        return persistentContainer.newBackgroundContext()
    }

    private static func addAllIdentificationPhoneNumbers(
        to context: CXCallDirectoryExtensionContext,
        managedObjectContext: NSManagedObjectContext
    ) throws(JournalError) {
        // Retrieve phone numbers to identify and their identification labels from data store. For optimal performance and memory usage when there are many phone numbers,
        // consider only loading a subset of numbers at a given time and using autorelease pool(s) to release objects allocated during each batch of numbers which are loaded.
        //
        // Numbers must be provided in numerically ascending order.
        let request = PhoneNumber.makeDictionaryDistinctFetchRequest(
            propertiesToFetch: [#keyPath(PhoneNumber.number), #keyPath(PhoneNumber.title)],
            sortDescriptors: [.init(key: #keyPath(PhoneNumber.number), ascending: true)],
            predicates: [.init(format: "%K == false", #keyPath(PhoneNumber.isRemoved))])
        let phoneNumbers = try managedObjectContext.journal.fetch(request).map(PhoneNumberDTO.init)
        for phoneNumber in phoneNumbers {
            context.addIdentificationEntry(withNextSequentialPhoneNumber: phoneNumber.number, label: phoneNumber.title)
        }
    }

    private static func addIncrementalIdentificationPhoneNumbers(
        to context: CXCallDirectoryExtensionContext,
        managedObjectContext: NSManagedObjectContext,
        lastTimestamp: Date
    ) throws(JournalError) {
        // Retrieve any changes to the set of phone numbers to identify (and their identification labels) from data store. For optimal performance and memory usage when there are many phone numbers,
        // consider only loading a subset of numbers at a given time and using autorelease pool(s) to release objects allocated during each batch of numbers which are loaded.
        let request = PhoneNumber.makeDictionaryDistinctFetchRequest(
            propertiesToFetch: [#keyPath(PhoneNumber.number), #keyPath(PhoneNumber.title)],
            sortDescriptors: [.init(key: #keyPath(PhoneNumber.number), ascending: true)],
            predicates: [
                .init(format: "%K > %@", #keyPath(PhoneNumber.edited), lastTimestamp as CVarArg),
                .init(format: "%K == false", #keyPath(PhoneNumber.isRemoved))
            ]
        )

        let phoneNumbers = try managedObjectContext.journal.fetch(request).map(PhoneNumberDTO.init)
        for phoneNumber in phoneNumbers {
            context.removeIdentificationEntry(withPhoneNumber: phoneNumber.number)
            context.addIdentificationEntry(withNextSequentialPhoneNumber: phoneNumber.number, label: phoneNumber.title)
        }
    }

    private static func removeIncrementalIdentificationPhoneNumbers(
        to context: CXCallDirectoryExtensionContext,
        managedObjectContext: NSManagedObjectContext,
        lastTimestamp: Date
    ) throws(JournalError) {
        let request = PhoneNumber.makeBaseFetchRequest([
            .init(format: "%K > %@", #keyPath(PhoneNumber.edited), lastTimestamp as CVarArg),
            .init(format: "%K == true", #keyPath(PhoneNumber.isRemoved))
        ])
        let phoneNumbers = try managedObjectContext.journal.fetch(request)
        for phoneNumber in phoneNumbers {
            context.removeIdentificationEntry(withPhoneNumber: phoneNumber.number)
        }
    }
}

extension CallDirectoryHandler: CXCallDirectoryExtensionContextDelegate {
    func requestFailed(for extensionContext: CXCallDirectoryExtensionContext, withError error: Error) {
        // An error occurred while adding blocking or identification entries, check the NSError for details.
        // For Call Directory error codes, see the CXErrorCodeCallDirectoryManagerError enum in <CallKit/CXError.h>.
        //
        // This may be used to store the error details in a location accessible by the extension's containing app, so that the
        // app may be notified about errors which occurred while loading data even if the request to load data was initiated by
        // the user in Settings instead of via the app itself.
        log(JournalError.unexpected(originalError: error))
    }
}
