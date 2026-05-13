import Foundation
import CoreData

final class PhoneNumbersManager {
    private let contextProvider: ContextProvider

    init(contextProvider: ContextProvider) {
        self.contextProvider = contextProvider
    }

    func updatePhoneNumbers(from note: Note, oldFields: [Field]) {
        let phoneNumberNote = PhoneNumber.Note(id: note.id, title: note.title)
        let numbers: Set<Int64>
        do throws(JournalError) {
            numbers = try Set(phoneNumbers(for: note.fields))
        } catch {
            log(error)
            return
        }
        let deletedNumbers = Set(phoneNumbers(for: oldFields)).subtracting(numbers)
        let backgroundContext = contextProvider.makeNewBackgroundContext()
        backgroundContext.perform {
            do throws(JournalError) {
                try Self.delete(
                    noteID: phoneNumberNote.id,
                    in: deletedNumbers,
                    backgroundContext: backgroundContext
                )
                try Self.update(
                    note: phoneNumberNote,
                    in: numbers,
                    backgroundContext: backgroundContext
                )
                try backgroundContext.journal.save()
            } catch {
                backgroundContext.rollback()
                log(error)
            }
        }
    }

    private func phoneNumbers(for fields: [Field]) -> [Int64] {
        fields.map(\.kind).compactMap { kind in
            if case .customFieldDefinition(let name, let variableValues) = kind, name == "phone number", let number = variableValues["phone"] {
                return Int64(number.filter(\.isNumber))
            }
            return nil
        }
    }

    private static func delete(noteID: UUID, in numbers: Set<Int64>, backgroundContext: NSManagedObjectContext) throws(JournalError) {
        let request = PhoneNumber.makeBaseFetchRequest(
            format: "%K IN %@",
            args: #keyPath(PhoneNumber.number), numbers
        )
        let phoneNumbers = try backgroundContext.journal.fetch(request)
        for phoneNumber in phoneNumbers {
            var notes = phoneNumber.notes
            notes.removeAll(where: { $0.id == noteID })
            phoneNumber.notes = notes
        }
    }

    private static func update(note: PhoneNumber.Note, in numbers: Set<Int64>, backgroundContext: NSManagedObjectContext) throws(JournalError) {
        let request = PhoneNumber.makeBaseFetchRequest(
            format: "%K IN %@",
            args: #keyPath(PhoneNumber.number), numbers
        )
        var phoneNumbers = try backgroundContext.journal.fetch(request)

        let newNumbers = numbers.subtracting(phoneNumbers.map(\.number))
        for number in newNumbers {
            let phoneNumber = PhoneNumber.insert(into: backgroundContext, number: number)
            phoneNumbers.append(phoneNumber)
        }

        for phoneNumber in phoneNumbers {
            var notes = phoneNumber.notes
            notes.removeAll(where: { $0.id == note.id })
            notes.append(note)
            phoneNumber.notes = notes
        }
    }

    func allPhoneNumbers() -> [(label: String, number: Int64)] {
        fatalError()
    }

    func phoneNumbersToAdd() -> [(label: String, number: Int64)] {
        fatalError()
    }

    func phoneNumbersToRemove() -> [(label: String, number: Int64)] {
        fatalError()
    }
}
