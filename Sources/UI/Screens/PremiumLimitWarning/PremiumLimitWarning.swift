import SwiftUI

struct PremiumLimitWarning: View {
    @Environment(\.dismiss) private var dismiss
    var maxFreeNotesCount: Int
    var activeNotesCount: Int
    var onUnlockButtonTap: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: "lock")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: .infinity)
                Text("Sorry, you can't add more that \(maxFreeNotesCount) notes. You already have \(activeNotesCount) notes. You can unlock this limit by subscribing to Fild+.")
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
}

#if DEBUG
#Preview {
    PremiumLimitWarning(maxFreeNotesCount: 100, activeNotesCount: 100, onUnlockButtonTap: {})
}
#endif
