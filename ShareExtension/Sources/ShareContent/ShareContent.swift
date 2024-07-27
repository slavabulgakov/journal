@MainActor
var shareContent: ShareContent?

protocol ShareContent {
    var text: String { get }
}
