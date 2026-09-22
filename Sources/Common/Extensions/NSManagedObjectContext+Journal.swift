import CoreData

extension NSManagedObjectContext {
    var journal: NSManagedObjectContext.Journal { .init(context: self) }

    struct Journal {
        var context: NSManagedObjectContext

        func performAndWait<T>(_ block: @Sendable () throws(JournalError) -> T) throws(JournalError) -> T {
            let result = context.performAndWait({
                Result(catching: { () throws(JournalError) -> T in
                    try block()
                })
            })
            return try result.get()
        }

        func save(path: String = #file, line: Int = #line, function: String = #function) throws(JournalError) {
            if context.hasChanges {
                try JournalError.wrap(context.save(), path: path, line: line, function: function)
            }
        }

        func saveOrRollback(path: String = #file, line: Int = #line, function: String = #function) throws(JournalError) {
            if context.hasChanges {
                do throws(JournalError) {
                    try JournalError.wrap(context.save(), path: path, line: line, function: function)
                } catch {
                    context.rollback()
                    throw error
                }
            }
        }

        func fetch<T>(_ request: NSFetchRequest<T>, path: String = #file, line: Int = #line, function: String = #function) throws(JournalError) -> [T] where T : NSFetchRequestResult {
            try JournalError.wrap(context.fetch(request), path: path, line: line, function: function)
        }

        func perform<T>(schedule: NSManagedObjectContext.ScheduledTaskType = .immediate, _ block: @escaping @Sendable () throws(JournalError) -> T) async throws(JournalError) -> T {
            let result = await context.perform(schedule: schedule, {
                Result(catching: { () throws(JournalError) -> T in
                    try block()
                })
            })
            return try result.get()
        }

        func count<T>(for request: NSFetchRequest<T>, path: String = #file, line: Int = #line, function: String = #function) throws(JournalError) -> Int where T : NSFetchRequestResult {
            try JournalError.wrap(context.count(for: request), path: path, line: line, function: function)
        }
    }
}
