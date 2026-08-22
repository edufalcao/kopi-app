import Foundation

/// Notification names for bridging NSPanel key events to SwiftUI views.
extension Notification.Name {
    static let panelDeleteItem = Notification.Name("panelDeleteItem")
    static let panelPasteItem = Notification.Name("panelPasteItem")
    static let panelDidShow = Notification.Name("panelDidShow")
    static let panelSelectFilter = Notification.Name("panelSelectFilter")
    static let panelTogglePin = Notification.Name("panelTogglePin")
}
