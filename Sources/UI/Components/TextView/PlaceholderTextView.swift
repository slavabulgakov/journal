import UIKit

final class PlaceholderTextView: UITextView {
    var placeholder: String?
    var placeholderColor: UIColor = .gray
    var width: CGFloat = 0 {
        didSet {
            if width != oldValue {
                invalidateIntrinsicContentSize()
            }
        }
    }
    override var text: String! {
        didSet {
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        font = .systemFont(ofSize: 17)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(textDidChange),
            name: UITextView.textDidChangeNotification,
            object: self
        )
    }

    @objc func textDidChange(notification: Notification) {
        if let sender = notification.object as? PlaceholderTextView, sender == self {
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        nil
    }

    // Copied from https://github.com/KennethTsang/GrowingTextView
    override func draw(_ rect: CGRect) {
        super.draw(rect)

        if text.isEmpty {
            let xValue = textContainerInset.left + textContainer.lineFragmentPadding
            let yValue = textContainerInset.top
            let width = rect.size.width - xValue - textContainerInset.right
            let height = rect.size.height - yValue - textContainerInset.bottom
            let placeholderRect = CGRect(x: xValue, y: yValue, width: width, height: height)

            if let placeholder = placeholder {
                // Otherwise user placeholder and inherit `text` attributes
                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.alignment = textAlignment
                var attributes: [NSAttributedString.Key: Any] = [
                    .foregroundColor: placeholderColor,
                    .paragraphStyle: paragraphStyle
                ]
                if let font = font {
                    attributes[.font] = font
                }

                placeholder.draw(in: placeholderRect, withAttributes: attributes)
            }
        }
    }

    override var intrinsicContentSize: CGSize {
        let height = sizeThatFits(CGSize(width: width, height: .infinity)).height
        return CGSize(width: width, height: height)
    }
}
