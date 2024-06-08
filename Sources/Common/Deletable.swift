import Foundation

protocol Deletable {
    var deletedByUser: Date? { get }
    func markAsDeletedByUser()
}
