//
//  ActivityCellView.swift
//  EasyStride
//
//  Created by Zlanny on 1/3/25.
//

import SwiftUI
import SwiftData

/// A reusable view that represents a completed activity (reminder or routine) for today.
/// Provides details like title, time, notes, category, and allows unchecking (marking as pending).
struct ToDayComplatedActivityCellView: View {
    // MARK: - Environment & State
    @State var settingVModel: SettingViewModel
    @Environment(MainViewModel.self) private var mainVModel: MainViewModel
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    let activity: ActivityTaskModel
    let activities: [ActivityTaskModel]
    var modelContext: ModelContext
    @Binding var presentationMode: PresentationMode
    @State private var isExpanded: Bool = true
    @State private var checkBoxSize: CGSize = .zero
    @State private var alert: AppAlert?
    // MARK: - View Body
    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading) {
                HStack(alignment: .top) {
                    // Left status indicator (only for reminders/routines)
                    StatusIndicatorView(
                        color: indicatorColor(
                            activityType: activity.taskType ?? .today
                        )
                    )
                    // Main details column
                    VStack(alignment: .leading) {
                        VStack(alignment: .leading, spacing: 0) {
                            ActivityMainTextView(
                                title: activity.activityText,
                                color: getTextColor(for: resolvedColor(for: activity.colorHex))
                            )
                            if let notes = activity.notes, !notes.isEmpty {
                                SmallImageView(iconName: AppConstants.IconNames.textAppend, color: getTextColor(for: resolvedColor(for: activity.colorHex)))
                            }
                        }
                        .padding(.bottom, AppConstants.Spacing.small)
                        
                        // Subtext: Dates and Days
                        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
                            if activity.taskType == .routine, let daysOfWeek = activity.daysOfWeek {
                                SubTextView(
                                    title: "\(daysOfWeek.count > 1 ? "Days:" : "Day:") \(sortedAndFormattedSelectedDays(daysOfWeek))",
                                    color: getTextColor(for: resolvedColor(for: activity.colorHex))
                                )
                            }
                                SubTextView(
                                    title: "Completed: \(dayOfWeek(from: activity.startDate)) - \(getTime(from: activity.complationTime ?? Date()))",
                                    color: getTextColor(for: resolvedColor(for: activity.colorHex))
                                )
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    // Right completion checkbox

                        CheckBoxIconView(iconName: .complete)
                            .frame(maxHeight: .infinity)
                            .onTapGesture {
                             withAnimation {
								 if activity.taskType != .today {
									 if userDefaultsDateIsToday(){
										 toggleCompletion()
									 } else {
										 let userDefaults = UserDefaults.standard
										 let currentDate = Date()
										 mainVModel.fetchCurrentDayActivity(modelContext: modelContext)
										 userDefaults.set(currentDate, forKey: AppConstants.UserDefault.AppStorage.currentDate)
									 }
								 }

								}
                            }
                }
				if let counter = activity.counter, counter > 0 {
					HStack {
						let valueBinding = Binding<Int>(
							get: { activity.counterAmount ?? 0 },
							set: { newValue in
								// Clamp to allowed range 0...counter
								let clamped = min(max(newValue, 0), counter)
								activity.counterAmount = clamped
								attemptSaveContext(context: modelContext) { alert = $0 }
							}
						)
						HStack() {
							let amount = activity.counterAmount ?? 0
							ForEach(0..<counter, id: \.self) { index in
								let isActive = index < amount
								MainIconView(
									iconName: isActive ? AppConstants.IconNames.check : AppConstants.IconNames.xmark,
									color: isActive ? Color(AppConstants.Colors.checkStatusColor) : Color.gray
								)
								.animation(.easeInOut(duration: 0.2), value: amount)
							}
						}
						if activity.taskType != .today {
							Stepper("", value: valueBinding, in: 0...counter)
								.onChange(of: valueBinding.wrappedValue) { oldValue, newValue in
									// Respond to counter changes if needed
									if isSameDate(firstDate: activity.startDate) {
											withAnimation {
													activity.isComplete = .pending
													activity.isCompleteString = false
													activity.complationTime = nil
													removeNotification(for: activity.id)
													if settingVModel.inAppHaptics {
														triggerVibration(for: .impactOccurred)
													}
												updateOrCreateCurrentDay()
												attemptSaveContext(context: modelContext) { alert = $0 }
											}

									}
								}
						}
					}
					.frame(maxWidth: .infinity, alignment: .leading)
					.padding(AppConstants.Spacing.small)
					.background(Color.black.opacity(0.1))
					.cornerRadius(AppConstants.Sizes.cornerRadius)
				}
				Divider()
                // Category list if available
                if let category = activity.category, !category.isEmpty {
                    CateroyListView(categoryList: category)
                }
            }
            
            // Expanded notes
            if let notes = activity.notes, !notes.isEmpty, isExpanded {
                Divider()
                SubTextView(title: notes, color: getTextColor(for: resolvedColor(for: activity.colorHex)))
            }
        }
        .padding(AppConstants.Padding.small)
        .background(resolvedColor(for: activity.colorHex))
        .cornerRadius(AppConstants.Sizes.cornerRadius)
        .onTapGesture {
            withAnimation {
                if settingVModel.inAppHaptics {
                    triggerVibration(for: .impactOccurred)
                }
                
                isExpanded.toggle()
            }
        }
        
    }
    
    // MARK: - Actions
    
    /// Toggles activity completion back to pending and updates status model.
    private func toggleCompletion() {
        withAnimation {
            if settingVModel.inAppHaptics {
                triggerVibration(for: .impactOccurred)
            }
            
            activity.isComplete = .pending
            activity.isCompleteString = false
            activity.complationTime = nil
			removeNotification(for: activity.id)

            attemptSaveContext(context: modelContext) {  generatedAlert in
                alert = generatedAlert
            }
            updateOrCreateCurrentDay()
        }
    }
    private func updateOrCreateCurrentDay() {
        guard let _ = mainVModel.dayStatus else {
			createNewCurrentDay(activities: activities, modelContext: modelContext) { newEasyDay in
				mainVModel.dayStatus = newEasyDay
			}
			return
		}
		let status = evaluateCompletionStatus(for: activities)
		mainVModel.dayStatus?.status = status
		mainVModel.dayStatus?.stateString = status == .none ? "None" : status.rawValue.capitalized

        attemptSaveContext(context: modelContext) {  generatedAlert in
            alert = generatedAlert
        }
    }

    
    // MARK: - UI Helpers

}

