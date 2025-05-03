import UIKit
import SwiftUI

@MainActor
final class Presenter {
    var title: String?
    weak var source: UIViewController?
}

@MainActor
func withPresenter<T: View>(make: (Presenter) -> T) -> UIViewController {
    let presenter = Presenter()
    let view = make(presenter)
    let target = UIHostingController(rootView: view, title: presenter.title)
    presenter.source = target
    return target
}

@MainActor
func withPresenter<T: UIViewController>(make: (Presenter) -> T) -> T {
    let presenter = Presenter()
    let target = make(presenter)
    presenter.source = target
    return target
}
