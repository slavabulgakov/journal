import SwiftUI

struct LoadableContent<Value, Content: View>: View {
    private enum LoadState {
        case loading
        case loaded(Value)
        case failed(JournalError)
    }

    var isEmpty: (Value) -> Bool = { _ in false }
    let load: () async throws -> Value
    @ViewBuilder let content: (Value) -> Content

    @State private var state: LoadState = .loading

    var body: some View {
        Group {
            switch state {
            case .loading:
                ProgressView()
                    .controlSize(.large)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .failed(let error):
                ContentUnavailableView(
                    "Unable to Load Content",
                    systemImage: "exclamationmark.triangle",
                    description: Text(error.localizedDescription)
                )
            case .loaded(let value):
                if isEmpty(value) {
                    ContentUnavailableView("No Content", systemImage: "questionmark.circle")
                } else {
                    content(value)
                }
            }
        }
        .task { await run() }
    }

    private func run() async {
        do {
            let value = try await load()
            state = .loaded(value)
        } catch is CancellationError {
        } catch let urlError as URLError where urlError.code == .cancelled {
        } catch let error as JournalError {
            log(error)
            state = .failed(error)
        } catch {
            let error = JournalError.unexpected(originalError: error)
            log(error)
            state = .failed(error)
        }
    }
}
