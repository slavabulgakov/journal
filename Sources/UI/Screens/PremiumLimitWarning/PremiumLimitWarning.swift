import SwiftUI

struct PremiumLimitWarning: View {
    @Environment(\.dismiss) private var dismiss
    var maxFreeItemsCount: Int
    var currentItemsCount: Int
    var itemType: PremiumLimitWarningItemType
    var onUnlockButtonTap: () -> Void
    var iconSystemName: String {
        itemType == .folders ?  "folder.badge.person.crop" : "document"
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .center, spacing: 16) {
                Image(systemName: iconSystemName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                HStack(spacing: 0) {
                    UnevenRoundedRectangle(topLeadingRadius: 20, bottomLeadingRadius: 20, bottomTrailingRadius: 0, topTrailingRadius: 0)
                        .fill(Color.inputBackground)
                        .overlay {
                            makeCoupleTexts(text1: "Free", text2: "\(maxFreeItemsCount)")
                        }
                    UnevenRoundedRectangle(topLeadingRadius: 0, bottomLeadingRadius: 0, bottomTrailingRadius: 20, topTrailingRadius: 20)
                        .fill(.premium)
                        .overlay {
                            makeCoupleTexts(text1: Constants.premiumSubscriptionName, text2: "∞")
                                .foregroundStyle(.white)
                        }
                }
                .frame(height: 40)
                Text(text)
                    .font(.body)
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
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark", action: { dismiss() })
                }
            }
        }
    }

    private var text: LocalizedStringKey {
        "Sorry, you can't add more than **\(maxFreeItemsCount)** \(itemType.rawValue). You already have **\(currentItemsCount)** \(itemType.rawValue). You can unlock this limit by subscribing to **Fild+**."
    }

    private func makeCoupleTexts(text1: String, text2: String) -> some View {
        HStack {
            Text(text1)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(text2)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .bold()
        .padding()
    }
}

#if DEBUG
private struct Preview: View {
    var body: some View {
        Text("Test")
        .sheet(isPresented: .constant(true)) {
            PremiumLimitWarning(maxFreeItemsCount: 100, currentItemsCount: 100, itemType: .folders, onUnlockButtonTap: {})
                .presentationDetents([.height(400)])
        }
    }
}
#Preview {
    Preview()
}
#endif
