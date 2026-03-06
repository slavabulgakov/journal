import SwiftUI

extension View {
    var backports: Backports<Self> {
        .init(original: self)
    }
}

extension Backports where Original: View {
    @available(iOS, deprecated: 17, message: "Remove .backports when targeting iOS 17 or later")
    func searchable(text: Binding<String>, isPresented: Binding<Bool>) -> some View {
        original.modifier(Searchable(isPresented: isPresented, searchText: text))
    }

    private struct Searchable: ViewModifier {
        var isPresented: Binding<Bool>
        var searchText: Binding<String>

        func body(content: Content) -> some View {
            if #available(iOS 17, *) {
                content.searchable(text: searchText, isPresented: isPresented)
            } else {
                content.searchable(text: searchText)
            }
        }
    }

    @available(iOS, deprecated: 17, message: "Remove .backports when targeting iOS 17 or later")
    func contentMargins(_ edges: Edge.Set, _ length: CGFloat?) -> some View {
        original.modifier(ContentMargins(edges: edges, length: length))
    }

    private struct ContentMargins: ViewModifier {
        var edges: Edge.Set
        var length: CGFloat?

        func body(content: Content) -> some View {
            if #available(iOS 17, *) {
                content.contentMargins(edges, length)
            } else {
                content
            }
        }
    }
}
