import Foundation
import CallKit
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
                var hasPhoneNumbersChanged = false
                if !deletedNumbers.isEmpty {
                    let phoneNumbers = try Self.fetch(numbers: numbers, createMissing: false, in: backgroundContext)
                    for phoneNumber in phoneNumbers {
                        var notes = phoneNumber.notes
                        notes.removeAll(where: { $0.id == phoneNumberNote.id })
                        hasPhoneNumbersChanged = hasPhoneNumbersChanged || phoneNumber.updateNotes(notes)
                    }
                }
                if !numbers.isEmpty {
                    let phoneNumbers = try Self.fetch(numbers: numbers, createMissing: true, in: backgroundContext)
                    for phoneNumber in phoneNumbers {
                        var notes = phoneNumber.notes
                        notes.removeAll(where: { $0.id == phoneNumberNote.id })
                        notes.append(phoneNumberNote)
                        hasPhoneNumbersChanged = hasPhoneNumbersChanged || phoneNumber.updateNotes(notes)
                    }
                }
                try backgroundContext.journal.save()
                if hasPhoneNumbersChanged {
                    CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: "com.slavabulgakov.fild.CallDirectoryExtension")
                }
            } catch {
                backgroundContext.rollback()
                log(error)
            }
        }
    }

    private func phoneNumbers(for fields: [Field]) -> [Int64] {
        fields.map(\.kind).compactMap { kind in
            if case .customFieldDefinition(let name, let variableValues) = kind, name == "Phone number", let number = variableValues["phone"] {
                return Int64(number.filter(\.isNumber))
            }
            return nil
        }
    }

    private static func fetch(numbers: Set<Int64>, createMissing: Bool, in backgroundContext: NSManagedObjectContext) throws(JournalError) -> [PhoneNumber] {
        let request = PhoneNumber.makeBaseFetchRequest(
            format: "%K IN %@",
            args: #keyPath(PhoneNumber.number), numbers
        )
        var phoneNumbers = try backgroundContext.journal.fetch(request)

        if createMissing {
            let newNumbers = numbers.subtracting(phoneNumbers.map(\.number))
            for number in newNumbers {
                let phoneNumber = PhoneNumber.insert(into: backgroundContext, number: number)
                phoneNumbers.append(phoneNumber)
            }
        }
        return phoneNumbers
    }
}
