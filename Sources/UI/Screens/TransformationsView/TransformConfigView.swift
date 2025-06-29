import SwiftUI

struct TransformConfigView: View {
    @ObservedObject var viewModel: TransformConfigViewModel

    var body: some View {
        List {
            ForEach(viewModel.transformConfigArray, id: \.variable) { variableTransforms in
                Section(variableTransforms.variable) {
                    ForEach(variableTransforms.transforms, id: \.self) { transform in
                        Button(transform.regex, action: {
                            viewModel.show(transform, variable: variableTransforms.variable)
                        })
                        .swipeActions {
                            Button("delete", action: {
                                withAnimation {
                                    viewModel.delete(transform, variable: variableTransforms.variable)
                                }
                            }).tint(.red)
                        }
                    }
                    Button("Add transform", systemImage: "plus", action: {
                        viewModel.show(nil, variable: variableTransforms.variable)
                    })
                }
            }
        }
    }
}
