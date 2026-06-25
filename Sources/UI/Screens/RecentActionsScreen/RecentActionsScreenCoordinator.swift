@MainActor
protocol RecentActionsScreenCoordinator {
    func openNote(for action: ActionEntry) throws(JournalError)
}
