//
//  EasyStrideData.swift
//  EasyStride
//
//  Created by Dennis Lurlay on 10/18/24.
//

import SwiftUI



extension EasyStride {

    static func currentPredicate() -> Predicate<EasyStride> {
        // Get the start and end of the current day
        let startOfDay = Calendar.current.startOfDay(for: Date.now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay

        return #Predicate<EasyStride> { day in
            day.date >= startOfDay && day.date <= endOfDay
        }
    }

    static func pastPredicate() -> Predicate<EasyStride> {
        let startOfDay = Calendar.current.startOfDay(for: Date.now)

        return #Predicate<EasyStride> { day in
            day.date < startOfDay
        }
    }
    static func deletedItemsPredicate() -> Predicate<EasyStride> {
            #Predicate<EasyStride> { item in
                item.isDeleted == true
            }
        }
}

extension ReminderDataModel {
    static func currentPredicate() -> Predicate<ReminderDataModel> {
        // Get the start and end of the current day
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? startOfDay

        return #Predicate<ReminderDataModel> { day in
            day.date >= startOfDay && day.date <= endOfDay && !day.isDeleted
        }
    }

    static func pastPredicate() -> Predicate<ReminderDataModel> {
        let startOfDay = Calendar.current.startOfDay(for: Date())

        return #Predicate<ReminderDataModel> { day in
            day.date < startOfDay && !day.isDeleted
        }
    }
    static func deletedItemsPredicate() -> Predicate<ReminderDataModel> {
            #Predicate<ReminderDataModel> { item in
                item.isDeleted == true
            }
        }
}
extension RoutineDataModel {
    static func deletedItemsPredicate() -> Predicate<RoutineDataModel> {
            #Predicate<RoutineDataModel> { item in
                item.isDeleted == true
            }
        }
}
