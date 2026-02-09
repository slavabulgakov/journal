import SwiftUI
import Photos

extension View {
    func requestGalleryAuthorizationIfNeeded() async -> Bool {
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .authorized, .limited:
            return true
        case .notDetermined:
            let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
            switch status {
            case .authorized, .limited:
                return true
            case .notDetermined, .restricted, .denied:
                break
            @unknown default:
                break
            }
        case .denied, .restricted:
            return false
        @unknown default:
            break
        }
        return false
    }
}
