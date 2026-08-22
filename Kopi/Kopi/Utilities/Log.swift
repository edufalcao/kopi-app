import Foundation
import os

enum Log {
    static let app = Logger(subsystem: "com.kopi.Kopi", category: "app")
    static let store = Logger(subsystem: "com.kopi.Kopi", category: "store")
    static let monitor = Logger(subsystem: "com.kopi.Kopi", category: "monitor")
    static let paste = Logger(subsystem: "com.kopi.Kopi", category: "paste")
}
