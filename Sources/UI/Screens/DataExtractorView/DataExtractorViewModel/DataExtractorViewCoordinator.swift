@MainActor
protocol DataExtractorViewCoordinator: AnyObject {
    func dismissAndReturn(_ result: [String: String])
}
