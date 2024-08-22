import UIKit

final class PasteboardExternalContent: ExternalContent {
    var providers: [NSItemProvider] { UIPasteboard.general.itemProviders }
}
