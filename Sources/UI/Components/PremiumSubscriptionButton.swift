import SwiftUI
import RevenueCatUI

struct PremiumSubscriptionButton: View {
    var fontSize: CGFloat = 14
    @State private var displayPaywall = false

    var body: some View {
        Button {
            displayPaywall = true
        } label: {
            Label {
                Text(Constants.premiumSubscriptionName)
            } icon: {
                PremiumSubscriptionIcon(fontSize: fontSize)
            }
        }
        .sheet(isPresented: $displayPaywall) {
            PaywallView()
        }
    }
}

struct PremiumSubscriptionMenuButton: View {
    @Binding var displayPaywall: Bool

    var body: some View {
        Button {
            displayPaywall = true
        } label: {
            Label {
                Text(Constants.premiumSubscriptionName)
            } icon: {
                Image(.premiumSubscriptionIcon)
                    .renderingMode(.template)
                    .tint(.premium)
            }
        }
    }
}

struct PremiumSubscriptionToolbarButton: View {
    static let toolbarItemID = "PremiumSubscriptionToolbarButton"
    
    var body: some View {
        PremiumSubscriptionButton(fontSize: 20)
            .buttonStyle(.plain)
    }
}

private struct PremiumSubscriptionIcon: View {
    var fontSize: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(.premium)
            Text("F+")
                .font(.system(size: fontSize, weight: .heavy))
                .italic()
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
        }
        .frame(width: 35, height: 35)
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        List {
            Section {
                PremiumSubscriptionButton()
            }
        }
        .toolbar(content: {
            ToolbarItem(placement: .topBarTrailing) {
                PremiumSubscriptionToolbarButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu("More", systemImage: "ellipsis") {
                    PremiumSubscriptionMenuButton(displayPaywall: .constant(false))
                }
            }
        })
    }
}
#endif
