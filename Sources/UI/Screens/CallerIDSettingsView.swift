import SwiftUI
import CallKit
import UIKit

struct CallerIDSettingsView: View {
    @State private var isCallerIDEnabled = false

    private struct Instruction: Identifiable {
        let id: String
        let systemImage: String
        let text: String
    }

    private let instructions = [
        Instruction(id: "settings", systemImage: "gearshape.fill", text: String(localized: .callerIdInstructionSettings)),
        Instruction(id: "phone", systemImage: "phone.fill", text: String(localized: .callerIdInstructionPhone)),
        Instruction(id: "blocking", systemImage: "chevron.right", text: String(localized: .callerIdInstructionBlocking)),
        Instruction(id: "toggle", systemImage: "switch.2", text: String(localized: .callerIdInstructionToggle)),
    ]

    private var sectionHeaderTitle: String {
        isCallerIDEnabled
            ? String(localized: .callerIdStatusOn)
            : String(localized: .callerIdStatusOff)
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
                Button(String(localized: .callerIdOpenSettingsButton), action: openCallBlockingSettings)
                    .frame(maxWidth: .infinity, alignment: .center)
            } footer: {
                Text(String(localized: .callerIdFooterText))
            }
        }
        .navigationTitle(String(localized: .callerIdTitle))
        .task {
            await updateCallerIDStatus()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIScene.willEnterForegroundNotification), perform: { _ in
            Task {
                await updateCallerIDStatus()
            }
        })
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
