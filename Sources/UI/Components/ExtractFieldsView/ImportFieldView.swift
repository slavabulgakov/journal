import SwiftUI

struct ImportFieldView: View {
    @ObservedObject var field: ImportFieldViewModel
    
    var body: some View {
        HStack {
            if field.selected {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.blue)
            } else {
                Image(systemName: "circle").foregroundStyle(.gray)
            }
            Button {
                field.selected.toggle()
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    Text(field.title)
                        .foregroundStyle(.secondary)
                    Text(field.value)
                        .frame(maxHeight: 44)
                        .foregroundStyle(.primary)

                }
                .font(.subheadline)
            }
            .tint(.primary)
        }
    }
}
