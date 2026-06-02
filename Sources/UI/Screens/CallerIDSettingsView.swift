import SwiftUI
import CallKit

struct CallerIDSettingsView: View {
    private struct Instruction: Identifiable {
        let id: String
        let systemImage: String
        let text: String
    }

    private let instructions = [
        Instruction(id: "settings", systemImage: "gearshape.fill", text: "Go to iPhone Settings"),
        Instruction(id: "phone", systemImage: "phone.fill", text: "Select \"Phone\""),
        Instruction(id: "blocking", systemImage: "list.bullet.rectangle.portrait.fill", text: "Then tap \"Call Blocking & Identification\""),
        Instruction(id: "toggle", systemImage: "switch.2", text: "Switch the toggle next to the app icon"),
    ]

    var body: some View {
        List {
            Section {
                Text("Turn on Caller ID in iPhone Settings to show caller identification from the app.")
                Text("The app has no access to information about incoming calls on your device.")
                Text("IT IS VERY EASY TO TURN CALLER ID ON, JUST FOLLOW THESE STEPS:")
                    .textCase(.uppercase)
                    .foregroundStyle(.secondary)
                ForEach(instructions) { instruction in
                    HStack(alignment: .top, spacing: 16) {
                        Image(systemName: instruction.systemImage)
                            .frame(width: 32)
                            .foregroundStyle(.secondary)
                        Text(instruction.text)
                    }
                    .padding(.vertical, 8)
                }
            }

            Section {
                Button("Go to iPhone settings", action: openCallBlockingSettings)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .navigationTitle("Caller ID")
    }

    private func openCallBlockingSettings() {
        Task {
            do {
                try await CXCallDirectoryManager.sharedInstance.openSettings()
            } catch {
                log(JournalError.unexpected(originalError: error))
            }
        }
    }
}
