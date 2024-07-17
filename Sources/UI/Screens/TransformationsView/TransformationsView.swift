import SwiftUI

struct TransformationsView: View {
    @ObservedObject var viewModel: TransformationsViewModel

    var body: some View {
        List {
            ForEach(viewModel.variablesTransformations, id: \.variable) { transformations in
                Section(transformations.variable) {
                    ForEach(transformations.transformations, id: \.regex) { transformation in
                        Button(transformation.regex, action: {
                            viewModel.show(transformation, variable: transformations.variable)
                        })
                        .swipeActions {
                            Button("delete", action: {
                                withAnimation {
                                    viewModel.delete(transformation: transformation, variable: transformations.variable)
                                }
                            }).tint(.red)
                        }
                    }
                    Button("Add transformation", systemImage: "plus", action: {
                        viewModel.show(nil, variable: transformations.variable)
                    })
                }
            }
        }
    }
}
