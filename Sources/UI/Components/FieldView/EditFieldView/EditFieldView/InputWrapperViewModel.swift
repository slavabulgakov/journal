import Foundation

protocol InputWrapperViewModel: ObservableObject {
    associatedtype T
    var value: T { get set }
}
