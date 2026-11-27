import SwiftUI
import CallKit
import UIKit

struct CallerIDSettingsView: View {
    @State private var isCallerIDEnabled = false
    @State private var displayHelp = false

    private struct Instruction: Identifiable {
        let id: String
        let systemImage: String
        let text: LocalizedStringKey
    }

    private let instructions = [
        Instruction(id: "settings", systemImage: "gearshape.fill", text: "Go to iPhone Settings"),
        Instruction(id: "phone", systemImage: "phone.fill", text: "Select \"Phone\""),
        Instruction(id: "blocking", systemImage: "chevron.right", text: "Then tap \"Call Blocking & Identification\""),
        Instruction(id: "toggle", systemImage: "switch.2", text: "Switch the toggle next to the app icon"),
    ]

    private var sectionHeaderTitle: LocalizedStringKey {
        isCallerIDEnabled
            ? "Caller ID is on, to turn it off go to iPhone Settings"
            : "It is very easy to turn Caller ID on, just follow these steps:"
    }

    var body: some View {
        List {
            Section {
                ForEach(instructions) { instruction in
                    HStack(alignment: .top, spacing: 16) {
                        Image(systemName: instruction.systemImage)
                            .frame(width: 32)
                            .foregroundStyle(.secondary)
                        Text(instruction.text)
                    }
                    .padding(.vertical, 8)
                }
            } header: {
                Text(sectionHeaderTitle)
            }

            Section {
                Button("Go to iPhone Settings", action: openCallBlockingSettings)
                    .frame(maxWidth: .infinity, alignment: .center)
            } footer: {
                Text("Turn on Caller ID in iPhone Settings to show caller identification from the app. The app has no access to information about incoming calls on your device.")
            }
        }
        .navigationTitle("Caller ID")
        .task {
            await updateCallerIDStatus()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIScene.willEnterForegroundNotification), perform: { _ in
            Task {
                await updateCallerIDStatus()
            }
        })
        .toolbar(content: {
            ToolbarItem(placement: .topBarTrailing) {
                HelpButton(displayHelp: $displayHelp)
            }
        })
        .sheet(isPresented: $displayHelp) {
            HelpScreen()
        }
        .environment(\.helpTag, .callerID)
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

    private func updateCallerIDStatus() async {
        isCallerIDEnabled = await CXCallDirectoryManager.sharedInstance.journal.isExtensionEnabled()
    }
}

#if DEBUG
#Preview {
    CallerIDSettingsView()
}
#endif
