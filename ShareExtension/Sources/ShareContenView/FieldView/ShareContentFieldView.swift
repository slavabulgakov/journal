import SwiftUI

struct ShareContentFieldView: View {
    @ObservedObject var field: ShareContentFieldViewModel
    
    var body: some View {
        HStack {
            if field.selected {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.blue)
            } else {
                Image(systemName: "circle").foregroundStyle(.gray)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(field.title)
                Button(action: { field.selected.toggle() }) {
                    Text(field.value).frame(maxHeight: 44)
                }
            }
        }
    }
}
