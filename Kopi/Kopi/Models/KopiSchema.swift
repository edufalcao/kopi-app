import SwiftData

enum KopiSchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] { [ClipboardItem.self] }
}

enum KopiMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [KopiSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}
