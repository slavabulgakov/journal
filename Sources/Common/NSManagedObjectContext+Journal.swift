import CoreData

extension NSManagedObjectContext {
    var journal: NSManagedObjectContext.Journal { .init(context: self) }

    struct Journal {
        var context: NSManagedObjectContext

        func performAndWait<T>(_ block: () throws(JournalError) -> T) throws(JournalError) -> T {
            let result = context.performAndWait({
                Result(catching: { () throws(JournalError) -> T in
                    try block()
                })
            })
            return try result.get()
        }

        func saveIfNeeded(path: String = #file, line: Int = #line, function: String = #function) throws(JournalError) {
            if context.hasChanges {
                try JournalError.wrap(context.save(), path: path, line: line, function: function)
            }
        }

        func fetch<T>(_ request: NSFetchRequest<T>, path: String = #file, line: Int = #line, function: String = #function) throws(JournalError) -> [T] where T : NSFetchRequestResult {
            try JournalError.wrap(context.fetch(request), path: path, line: line, function: function)
        }
    }
}
