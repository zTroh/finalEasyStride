//
//  MigrationManager.swift
//  EasyStride
//
//  Created by Zlanny on 12/22/24.
//


import SwiftUI
import SwiftData

// MARK: - MigrationManager
/// A manager responsible for handling data migrations across different schema versions.
struct MigrationManager {
    
    // MARK: - Create Model Container
    /// Creates a `ModelContainer` for managing the app's data models.
    static func createModelContainer() throws -> ModelContainer {
        return try ModelContainer(for: 
                                    EasyStride.self,
                                  ReminderDataModel.self,
                                  RoutineDataModel.self,
                                  CategoryModel.self
        )
    }
    
    // MARK: - Perform Migration
    /// Executes the migration process to bring the schema up to the target version.
    /// - Parameters:
    ///   - targetVersion: The schema version to migrate to.
    ///   - context: The current `ModelContext` for performing migrations.
    func performMigration(to targetVersion: Int, context: ModelContext) throws {
        let currentVersion = UserDefaults.standard.integer(forKey: "schema_version")
        
        // Skip migration if already at or beyond the target version.
        guard currentVersion < targetVersion else { return }
        
        // Incrementally apply migrations for each version.
        for version in (currentVersion + 1)...targetVersion {
            try migrateToVersion(version, context: context)
        }
        
        // Update the stored schema version.
        UserDefaults.standard.set(targetVersion, forKey: "schema_version")
    }
    
    // MARK: - Migrate to Version
    /// Routes the migration logic to the appropriate version-specific method.
    /// - Parameters:
    ///   - version: The schema version to migrate to.
    ///   - context: The current `ModelContext` for performing migrations.
    private func migrateToVersion(_ version: Int, context: ModelContext) throws {
        switch version {
        case 2:
            try migrateToVersion2(context: context)
        default:
            break // No migrations defined for this version.
        }
    }
    
    // MARK: - Migration Logic for Version 2
    /// Migration logic for version 2: Adds the `isDeleted` property to all models.
    /// - Parameter context: The current `ModelContext` for performing migrations.
    private func migrateToVersion2(context: ModelContext) throws {
//        // Update `EasyStride` model
//        try EasyStride.migrateToVersion2(context: context)
//        
//        // Update `ReminderDataModel` model
//        try ReminderDataModel.migrateToVersion2(context: context)
//        
//        // Update `RoutineDataModel` model
//        try RoutineDataModel.migrateToVersion2(context: context)
//        
//        // Save all changes
        try context.save()
    }
}

//// MARK: - EasyStride Migration
//extension EasyStride {
//    static func migrateToVersion2(context: ModelContext) throws {
//        let items = try context.fetch(FetchDescriptor<EasyStride>())
//        for item in items {
//            item.isDeleted = false
//        }
//    }
//}
//
//// MARK: - ReminderDataModel Migration
//extension ReminderDataModel {
//    static func migrateToVersion2(context: ModelContext) throws {
//        let items = try context.fetch(FetchDescriptor<ReminderDataModel>())
//        for item in items {
//            item.isDeleted = false
//        }
//    }
//}
//
//// MARK: - RoutineDataModel Migration
//extension RoutineDataModel {
//    static func migrateToVersion2(context: ModelContext) throws {
//        let items = try context.fetch(FetchDescriptor<RoutineDataModel>())
//        for item in items {
//            item.isDeleted = false
//        }
//    }
//}
