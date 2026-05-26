import CallKit
import Sentry
import CoreData

class CallDirectoryHandler: CXCallDirectoryProvider {
    struct PhoneNumberDTO: Hashable {
        var number: Int64
        var title: String

        init(_ phoneNumber: PhoneNumber) {
            self.number = phoneNumber.number
            self.title = phoneNumber.title
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(number)
        }

        static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.number == rhs.number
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
        let request = PhoneNumber.makeBaseFetchRequest([
            .init(format: "%K == false", #keyPath(PhoneNumber.isRemoved))
        ])
        let phoneNumbers = try managedObjectContext.journal.fetch(request).map(PhoneNumberDTO.init)
        var addedNumbers: Set<Int64> = []
        for phoneNumber in phoneNumbers where !addedNumbers.contains(phoneNumber.number) {
            context.addIdentificationEntry(withNextSequentialPhoneNumber: phoneNumber.number, label: phoneNumber.title)
            addedNumbers.insert(phoneNumber.number)
        }
    }

    private static func addIncrementalIdentificationPhoneNumbers(
        to context: CXCallDirectoryExtensionContext,
        managedObjectContext: NSManagedObjectContext,
        lastTimestamp: Date
    ) throws(JournalError) {
        // Retrieve any changes to the set of phone numbers to identify (and their identification labels) from data store. For optimal performance and memory usage when there are many phone numbers,
        // consider only loading a subset of numbers at a given time and using autorelease pool(s) to release objects allocated during each batch of numbers which are loaded.
        let request = PhoneNumber.makeBaseFetchRequest([
            .init(format: "%K > %@", #keyPath(PhoneNumber.edited), lastTimestamp as CVarArg),
            .init(format: "%K == false", #keyPath(PhoneNumber.isRemoved))
        ])
        let phoneNumbers = try managedObjectContext.journal.fetch(request).map(PhoneNumberDTO.init)
        var addedNumbers: Set<Int64> = []
        for phoneNumber in phoneNumbers where !addedNumbers.contains(phoneNumber.number) {
            context.removeIdentificationEntry(withPhoneNumber: phoneNumber.number)
            context.addIdentificationEntry(withNextSequentialPhoneNumber: phoneNumber.number, label: phoneNumber.title)
            addedNumbers.insert(phoneNumber.number)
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
