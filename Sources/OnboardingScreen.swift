import SwiftUI

struct OnboardingScreen: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Welcome to Fild")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Capture notes from text, photos, and files. Organize them with folders and custom fields, then find what you need with search. Keep your notes in sync across your devices.")
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            Button("Continue", action: onContinue)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 25)
                .padding(.vertical, 8)
                .buttonStyle(.borderedProminent)
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
    }
}

#if DEBUG
#Preview {
    OnboardingScreen(onContinue: {})
}
#endif
