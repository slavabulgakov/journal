import SwiftUI
import WebKit

struct DataExtractorView: View {
    @ObservedObject var viewModel: DataExtractorViewModel

    var body: some View {
        VStack(alignment: .leading) {
            if #available(iOS 16.0, *) {
                FieldsList(viewModel: viewModel)
                    .scrollDisabled(viewModel.foundFieldsListScrollDisabled)
            } else {
                FieldsList(viewModel: viewModel)
            }
            Button(action: { viewModel.isTextViewShown.toggle() }, label: {
                Image(systemName: viewModel.isTextViewShown ? "safari" : "text.alignleft")
            })
            if viewModel.isTextViewShown {
                TextView(text: $viewModel.fullText, selectedURL: $viewModel.currentURL)
            } else {
                WebView(url: $viewModel.currentURL)
            }
        }
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done", action: { viewModel.done() })
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: { viewModel.cancel() })
            }
        }).errorAlert(error: $viewModel.error)
    }

    struct FieldsList: View {
        @ObservedObject var viewModel: DataExtractorViewModel

        var body: some View {
            List(viewModel.foundFields) { field in
                FieldViewPickerView(field: field)
            }
            .frame(height: viewModel.foundFieldsListHeight)
            .listStyle(.plain)
        }
    }

    struct FieldViewPickerView: View {
        @ObservedObject var field: DataExtractorViewModel.FoundField

        var body: some View {
            Picker("\(field.name) (\(field.foundValues.count))", selection: $field.selectedValue) {
                ForEach(field.allValues) { value in
                    Text(value.title).tag(value)
                }
            }.pickerStyle(.menu)
        }
    }
}
