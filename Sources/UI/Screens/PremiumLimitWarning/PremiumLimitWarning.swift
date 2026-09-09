import SwiftUI

struct PremiumLimitWarning: View {
    @Environment(\.dismiss) private var dismiss
    var maxFreeItemsCount: Int
    var currentItemsCount: Int
    var itemType: PremiumLimitWarningItemType
    var onUnlockButtonTap: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: "lock")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: .infinity)
                Text("\(text) You can unlock this limit by subscribing to Fild+.")
                    .font(.body)
                Spacer()
                Button(action: onUnlockButtonTap) {
                    Text("Unlock Limit")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 25)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("Limit Reached")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Close", systemImage: "xmark", action: { dismiss() })
                }
            }
        }
    }

    private var text: String {
        "Sorry, you can't add more that \(maxFreeItemsCount) \(itemType). You already have \(currentItemsCount) \(itemType)."
    }
}

#if DEBUG
#Preview {
    PremiumLimitWarning(maxFreeItemsCount: 100, currentItemsCount: 100, itemType: .notes, onUnlockButtonTap: {})
}
#endif
