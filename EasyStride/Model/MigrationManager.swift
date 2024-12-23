//
//  MigrationManager.swift
//  EasyStride
//
//  Created by Zlanny on 12/22/24.
//

import SwiftUI
import SwiftData


// MARK: - Migration Manager
struct MigrationManager {
    // MARK: Create Model Container
    static func createModelContainer() throws -> ModelContainer {
        return try ModelContainer(for: 
                                    EasyStride.self,
                                  ReminderDataModel.self,
                                  RoutineDataModel.self
        )
    }

    // MARK: Perform Migration
    func performMigration(to targetVersion: Int, context: ModelContext) throws {
        let currentVersion = UserDefaults.standard.integer(forKey: "schema_version")
        guard currentVersion < targetVersion else { return }

        // Apply migrations incrementally
        for version in (currentVersion + 1)...targetVersion {
            try migrateToVersion(version, context: context)
        }

        // Update schema version
        UserDefaults.standard.set(targetVersion, forKey: "schema_version")
    }

    // MARK: Migrate to Version
    private func migrateToVersion(_ version: Int, context: ModelContext) throws {
        switch version {
        case 2:
            try migrateToVersion2(context: context)
        case 3:
            try migrateToVersion3(context: context)
        case 4:
            try migrateToVersion4(context: context)
        default:
            break
        }
    }

    // MARK: Migration Logic for Version 2
    private func migrateToVersion2(context: ModelContext) throws {
        // Adds `isDeleted` property to EasyStride
        let items = try context.fetch(FetchDescriptor<EasyStride>())
        for item in items {
            item.isDeleted = false
        }
        try context.save()
    }

    // MARK: Migration Logic for Version 3
    private func migrateToVersion3(context: ModelContext) throws {
        // Adds `isDeleted` property to ReminderDataModel
        let items = try context.fetch(FetchDescriptor<ReminderDataModel>())
        for item in items {
            item.isDeleted = false
        }
        try context.save()
    }

    // MARK: Migration Logic for Version 4
    private func migrateToVersion4(context: ModelContext) throws {
        // Adds `isDeleted` property to RoutineDataModel
        let items = try context.fetch(FetchDescriptor<RoutineDataModel>())
        for item in items {
            item.isDeleted = false
        }
        try context.save()
    }
}
