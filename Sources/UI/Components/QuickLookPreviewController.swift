@preconcurrency import QuickLook

final class QuickLookPreviewController: QLPreviewController, QLPreviewControllerDataSource {
    private final class PreviewItem: NSObject, QLPreviewItem {
        var previewItemURL: URL?
        var previewItemTitle: String?

        init(url: URL? = nil) {
            previewItemURL = url
            previewItemTitle = url?.lastPathComponent
        }
    }

    let previewDocumentItem: QLPreviewItem

    init(url: URL) {
        previewDocumentItem = PreviewItem(url: url)
        super.init(nibName: nil, bundle: nil)
        dataSource = self
    }

    required init?(coder aDecoder: NSCoder) {
        previewDocumentItem = PreviewItem()
        super.init(coder: aDecoder)
    }

    nonisolated func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        1
    }

    nonisolated func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        previewDocumentItem
    }
}
