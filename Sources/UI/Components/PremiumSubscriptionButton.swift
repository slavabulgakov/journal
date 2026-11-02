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
                Text("Fild Plus")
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
    @State private var displayPaywall = false

    var body: some View {
        Button {
            displayPaywall = true
        } label: {
            Label {
                Text("Fild Plus")
            } icon: {
                Image(.premiumSubscriptionIcon)
                    .renderingMode(.template)
                    .tint(.indigo)
            }
        }
        .sheet(isPresented: $displayPaywall) {
            PaywallView()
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
                .fill(.indigo)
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
                    PremiumSubscriptionMenuButton()
                }
            }
        })
    }
}
#endif
