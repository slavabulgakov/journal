import SwiftUI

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
}
