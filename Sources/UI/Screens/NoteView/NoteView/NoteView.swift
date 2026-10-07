import SwiftUI
import CoreData

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        Content(viewModel: viewModel)
            .onAppear(perform: viewModel.trackSeenEvent)
            .navigationBarBackButtonHidden(viewModel.navigationBarBackButtonHidden)
            .toolbar(content: {
                if viewModel.isRecoverButtonShown {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Recover", systemImage: "arrow.up.trash", action: {
                            viewModel.recover()
                        })
                    }
                }
                if viewModel.isMoveButtonShown {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Move", systemImage: "folder", action: {
                            viewModel.move()
                        })
                    }
                }
                if viewModel.isDeleteButtonShown {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Delete", systemImage: "trash", action: {
                            viewModel.delete()
                        })
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if viewModel.isEditMode {
                        Button("Save", systemImage: "checkmark", action: { viewModel.save() })
                            .buttonStyle(.borderedProminent)
                    } else {
                        Button("Edit", systemImage: "pencil", action: { viewModel.edit() })
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    if viewModel.isCancelButtonShown {
                        Button("Cancel", systemImage: "xmark", action: { viewModel.cancel() })
                    }
                }
            })
            .environment(\.editMode, .constant(viewModel.isEditMode ? .active : .inactive))
            .errorAlert(error: $viewModel.error)
            .alert("This note will be deleted. This action cannot be undone.", isPresented: $viewModel.showDeleteAlert) {
                Button("Delete", role: .destructive) {
                    viewModel.deleteConfirmed()
                }
                Button("Cancel", role: .cancel, action: {})
            }
            .onChange(of: viewModel.shouldDismiss) { shouldDismiss in
                if shouldDismiss {
                    dismiss()
                }
            }
    }
}
