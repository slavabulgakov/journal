@MainActor
protocol RecentActionsScreenCoordinator {
    func openNote(for action: RecentAction) throws(JournalError)
}
