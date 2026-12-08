import SwiftUI

struct OnboardingScreen: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Welcome to")
                .font(.system(size: 50))
                .fontWeight(.heavy)
            Text(Constants.appName)
                .font(.system(size: 50))
                .fontWeight(.heavy)
                .foregroundStyle(.accent)
                .padding(.bottom, 20)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("One note for every contact and place, always in sync with your iCloud.")

                    HStack(alignment: .center) {
                        Image(.oneNote)
                            .padding(.trailing, 10)
                        Text("**Keep it all in one note**\nSave locations, phone numbers, emails, usernames, files, and photos. No more cluttering your iPhone contacts.")
                    }

                    HStack(alignment: .center) {
                        Image(.repeat)
                            .padding(.trailing, 10)
                        Text("**Act from any field**\nGet directions in Apple Maps, Google Maps, or Waze, call, message in Telegram, or write an email.")
                    }

                    HStack(alignment: .center) {
                        Image(.actions)
                            .padding(.trailing, 10)
                        Text("**Save and repeat in a tap**\nShare places from other apps, and rerun past actions from the Actions screen without opening notes.")
                    }
                }
            }
            .scrollIndicators(.hidden)
            .padding(.bottom, 20)

            Spacer(minLength: 0)

            Button(action: onContinue) {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 25)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(40)
    }
}

#if DEBUG
#Preview {
    OnboardingScreen(onContinue: {})
}
#endif
