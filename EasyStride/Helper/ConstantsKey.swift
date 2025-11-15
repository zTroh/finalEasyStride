//
//  ConstantsKey.swift
//  ActivityCalendar
//
//  Created by oldManny on 8/8/24.
//

import SwiftUI
struct AppConstants {
    
    // MARK: - Colors
    struct Colors {
        static let appMain = "checkStatusColor"
        static let defaultAccentColors = [Color.red, Color.blue, Color.purple]
        static let lightDarkColor = "lightDarkColor"
        static let checkStatusColor = "checkStatusColor"
        static let neutralStatusColor = "neutralStatusColor"
        static let xmarkStatusColor = "xmarkStatusColor"
        static let notePadColor = "notePadColor"
        static let spontaneousColor = "spontaneousColor"
        static let backgroundColorScheme: DefaultColorScheme = .system
        static let textColorLight = Color.black
        static let textColorDark = Color.white
        
        static let routine = Color.green
        static let reminder = Color.purple
        
        static let shadowColor = Color.black.opacity(0.2)
    }
    struct OpacityTests {
        static let background: Double = 0.3
    }
    // MARK: - UserDefault
    struct UserDefault {
        // MARK: - Colors
        struct ColorKeys {
            static let accentColorKey = "selectedAccentColor"
            static let checkMarkColorKey = "selectedCheckMarkColor"
            static let xmarkColorKey = "selectedXmarkColor"
            static let equalColorKey = "selectedEqualColor"


            
        }
        // MARK: - Colors
        struct AppStorage {
            static let deleteOncePerDayKey = "deleteOncePerDayKey"
            static let notificationsEnabled = "notificationsEnabled"
            static let hasSeenOnboarding =  "hasSeen"
            //            static let hasSeenOnboarding =  "hasSeenOnboarding"
            static let accomplishedGoalMessages =  "accomplishedGoalMessages"
            static let incompleteGoalMessages =  "incompleteGoalMessages"
            static let partiallyAccomplishedMessages =  "partiallyAccomplishedMessages"
            static let headerMessage =  "headerMessage"
            static let currentDate =  "currentDate"
            static let currentActivities =  "currentActivities"
            static let statusActivityDictionary =  "statusActivityDictionary"
            static let complatedActivity =  "complatedActivity"
            static let removeComplatedActivitiesKey =  "removeComplatedActivitiesKey"
            static let numberOfActivity =  "numberOfActivity"
            
            static let accentColorKey = "selectedAccentColor"
            static let inAppSoundKey = "inAppSound"
            static let inAppHapticsKey = "inAppHaptics"
            static let isAutoScrollEnabled = "isAutoScrollEnabled"
            static let selectedLayoutKey = "selectedLayout"
            static let weekStartKey = "weekStartKey"
            static let selectedBackgroundColorKey = "selectedBackgroundColor"
            static let strikeThroughOnCompleteKey = "strikeThroughOnCompleteKey"
            static let colorOfTheWeekEndKey = "colorOfTheWeekEndKey"
			static let darkeCircleBackgroundKey = "darkeCircleBackgroundKey"
			static let changeBackgroundColorOnSwipeKey = "changeBackgroundColorOnSwipeKey"
			static let swipeBackgroundColorForAllViewsKey = "swipeBackgroundColorForAllViewsKey"
			static let backgroundColorfKey = "backgroundColorfKey"
			static let taskTransparencyKey = "taskTransparencyKey"

        }
        
        
    }
    // MARK: - Alert Utility
    struct AlertUtility {
        static let alertTitle: String = "Overwrite Status"
        static let alertMessage: String = "You are about to overwrite the existing status. Do you want to continue?"
        static let alertButtonMessage: String = "Update"
        static let deleteTask: String = "Are you sure you want to delete this"
        static let invalidDate: String = "Invalid Dates"
        static let dataIsOrder: String = "The selected date is older than the current date!"
        static let fieldRequired: String = "Field is required"
    }
    // MARK: - APP MESSAGE
    struct AppMessage {
        // Header Messages
        static let noteTextFieldPlaceholder = "Add notes, meeting or phone numbers..."
        static let noActivity = "No Activities"
        static let appDescription = "EasyStride offers a flexible and guilt-free approach to tracking activities."
        static let noActivityFromHomeScreen = "Add Activities from the home screen!"
        static let noNoteAdded = "No note added!"
        static let addMultipleActivities = "Add multiple activites at a once!"
        static let adsRemoval = "Say something for user to remove ads"
        static let completedActivities = "Completed Activitiess"
        static let allActvitiesCompleted = "All Activities Completed"
        static let noIncompleteActivities = "No Incomplete Activities"
        static let noIncompleteActivitiesdescription = "You don't have any incomplete activities."
        static let headerMessage = [
            "Did you crush your goal today?",
            "You knock that task out like a boss?",
            "Handle everything you set out to do?",
            "Was today another win for you?",
            "Did you level up and get it done?",
            "Turn that plan into action today?",
            "Make moves and complete that goal?",
            "You hit all your targets today?",
            "Did you stay on track and finish strong?",
            "Did you turn that to-do list into a done list?",
            "Was today a productive one for you?",
            "Did you cross that finish line today?",
            "You stack another win today?",
            "Did you turn those plans into accomplishments?",
            "Were you able to lock down your goals?",
            "Did you stay focused and finish the task?",
            "Were you on your grind and knock that out?",
            "You get through everything you aimed for today?",
            "Did you turn that ‘to do’ into a ‘done’?",
            "Was today a big win for you?",
            "Did you lock in and get everything done?",
            "You make big moves today?",
            "Did you flip that goal into an accomplishment?",
            "Were you unstoppable today?",
            "You turned your vision into reality, right?",
            "Did you cross that last thing off your list?",
            "Did you knock your task out like it was nothing?",
            "Did you handle business and get it done?",
            "Were you able to complete everything as planned?",
            "Did you dominate your to-do list today?",
            "You bring that energy and finish strong?",
            "Did you put in the work and get it done?",
            "Did you check off everything you wanted today?",
            "You turn that hustle into results today?",
            "Did you lock in and close out the day with a win?",
            "Did you stay focused and crush it?"
        ]
        static let accomplishedGoalMessages = [
            "Good Shit",
            "Look, you did that",
            "Consistency builds winners",
            "Ain’t nothing to a giant",
            "Flipped that ‘I will’ to ‘I did’",
            "Another one for the books!",
            "Stacking wins like a pro.",
            "On the road to greatness.",
            "You really out here, huh?",
            "Turned that vision into reality.",
            "You’re really about this life.",
            "That’s how you get it done!",
            "Success looks good on you.",
            "Putting in work and it shows!",
            "That’s the energy we like to see.",
            "Knocking out goals like it’s light work.",
            "Can’t stop, won’t stop!",
            "All gas, no brakes!",
            "Another dub for the squad!",
            "Big moves only!",
            "You on your boss shit.",
            "Flex on ‘em, you earned it.",
            "Real ones move different.",
            "That’s major! Keep runnin’ it up.",
            "You just turned that hustle into results.",
            "Making power moves, one step at a time.",
            "Keep stacking, you’re building an empire.",
            "Straight up? You killing it.",
            "Can’t nobody tell you nothin’!",
            "Stay on your grind, you leveling up.",
            "That’s legendary status right there.",
            "More wins, less talk.",
            "Light work for you, huh?"
        ]
        
        static let incompleteGoalMessages = [
            "The only thing you should be X’ing out is your Ex.",
            "It be like that sometimes…",
            "Life gets in the way, but we take accountability.",
            "No L’s, just lessons.",
            "Tomorrow’s a new chance.",
            "You’re still in the game.",
            "Let’s adjust and bounce back.",
            "The grind doesn’t stop, but neither do you.",
            "Progress delayed isn’t progress denied.",
            "We learn, we grow, we move.",
            "Keep your head up, you got this.",
            "Missed it today, but tomorrow’s wide open.",
            "The comeback is always stronger.",
            "One small stumble, but we’re still moving.",
            "Not every day’s a win, but every day’s a step.",
            "Stay focused, we’ll get it next time.",
            "Tomorrow’s another day to run it back.",
            "Nah, we don’t quit. We regroup.",
            "You ain’t take an L, just a little detour.",
            "Gotta dust it off and bounce back stronger.",
            "It’s all good, even Kobe missed a few shots.",
            "One miss don’t mean the game’s over.",
            "You still got next.",
            "Even Jordan had off days—just come back harder.",
            "A minor setback, but you’re built for comebacks.",
            "We ain’t stopping, we just pacing ourselves.",
            "The vision’s still clear, just keep moving."
        ]
        
        static let partiallyAccomplishedMessages = [
            "We push for full completion tomorrow.",
            "Halfway there, don’t stop now.",
            "Progress is still progress.",
            "Almost, let’s seal the deal next time.",
            "We’re building momentum.",
            "Finish line’s in sight, keep it up.",
            "Small steps, big moves.",
            "You’re halfway to greatness!",
            "Close enough to taste it, keep going.",
            "It’s in reach, let’s get that W next time.",
            "We’re on the path, let’s lock in tomorrow.",
            "Momentum’s building, don’t lose it.",
            "We’re almost there, don’t look back.",
            "Making progress, and progress is everything.",
            "You’re on your way, the finish is next.",
            "Progress is progress. Don’t sleep on that.",
            "Almost hit, but we shoot again tomorrow.",
            "We building slow, but we building solid.",
            "Finish line right there, keep going!",
            "We movin’, just gotta finish strong.",
            "You almost there, don’t stop now.",
            "Momentum’s building, don’t lose it.",
            "We close, but you know we go for the win.",
            "You set the table, now let’s eat.",
            "It’s in the bag, just gotta zip it up tomorrow.",
            "You came close—next time, it’s a wrap.",
            "Almost a full plate, but we eating soon.",
            "Keep it 100: You did most of it. Now finish strong."
        ]
        
    }
    
    // MARK: - APP TITLE AND NAME
    struct Titles {
        static let appName = "EasyStride"
        static let activity = "Activity"
        static let checkStatus = "Goal/Task was fully accomplished"
        static let xmarkStatus = "Goal/Task was not accomplished"
        static let neutralStatus = "Goal/Task was partially accomplished"
        
    }
    // MARK: - Button Title
    struct ButtonTitle {
        // Header Messages
        static let addActivity = "Add activity"
        static let showAllActivity = "All activities"
        
    }
    // MARK: - Font Sizes
    struct FontSize {
        static let maxFont: CGFloat = 35
        static let baseFont: CGFloat = 25
        static let body: CGFloat = 17
        static let caption: CGFloat = 14
    }
    
    // MARK: - Padding
    struct Padding {
        static let small: CGFloat = 8.0
        static let medium: CGFloat = 16.0
        static let large: CGFloat = 24.0
        static let larger: CGFloat = 40
    }
    // MARK: - Spacing
    struct Spacing {
        static let small: CGFloat = 10
        static let medium: CGFloat = 25
        static let large: CGFloat = 35
    }
    
    // MARK: - Default Sizes
    struct Sizes {
        static let textFieldHeight: CGFloat = 40
        static let textFieldWidth: CGFloat = 200
        static let buttonHeight: CGFloat = 25
        static let uiScreenSize = UIScreen.main.bounds.size
        static let cornerRadius: CGFloat = 10
    }
    // MARK: - Image Sizes
    struct ImageSize {
        
        
    }
    // MARK: - Icon Names
    struct IconNames {
        static let isAutoScrollOff: String = "rectangle.split.3x1"
        static let isAutoScrollOn: String = "arrow.triangle.2.circlepath"
        
        static let restore: String = "arrow.uturn.backward"
        static let Strikethrough: String = "textformat.characters.dottedunderline"
        static let urgent: String = "exclamationmark.triangle"
        static let minus: String = "minus.circle"
        static let history: String = "calendar"
        static let someWrong: String = "exclamationmark.triangle"
        static let home: String = "heart.text.clipboard.fill"
        static let settings: String = "gear.circle"
        static let edit: String = "square.and.pencil"
        static let chevronCompactLeft: String = "chevron.compact.left"
        static let chevronLeft: String = "chevron.left"
        //        static let chevronRight: String = "chevron.compact.right"
        static let check: String = "checkmark.circle.fill"
        static let xmark: String = "xmark.circle.fill"
        static let neutral: String = "equal.circle.fill"
        static let exitXmark: String = "xmark"
        static let handThumbsup: String = "hand.thumbsup.fill"
        static let currentMonth: String = "arrowshape.turn.up.left"
        static let onBoardingHome: String = "house"
        static let insights: String = "cellularbars"
        static let awards: String = "medal.fill"
        static let today: String = "figure.run"
        static let trashCan: String = "trash.fill"
        static let progressIndicator: String = "progress.indicator"
        static let CheckBoxCheckmark: String = "checkmark.circle.fill"
        static let CheckBoxXmardown: String = "x.circle.fill"
        static let CheckBoxPending: String = "circle.fill"
        static let starFill: String = "star.fill"
        static let star: String = "star"
        static let heart: String = "heart"
        static let calendar: String = "calendar"
        static let clipboard: String = "arrow.triangle.2.circlepath.doc.on.clipboard"
        static let taskComplatedTask: String = "checkmark.rectangle.stack.fill"
        static let allTasks: String = "list.clipboard"
        static let taskIncomplatedTask: String = "xmark.bin.fill"
        static let taskAllComplatedTask: String = "trophy.fill"
        static let tray: String = "tray.full"
        static let plus: String = "plus"
        static let paintbrush: String = "paintbrush"
        static let squareAndRrrow: String = "square.and.arrow.down"
        static let eraser: String = "eraser.line.dashed"
        static let pluscircle: String = "plus.circle"
        static let CreateActivitePlusIcon: String = "plus.circle.fill"
        static let chevronDown: String = "chevron.down"
        static let chevronRight: String = "chevron.right"
        static let chevronUpn: String = "chevron.up"
        static let textAppend: String = "text.append"
        static let bell: String = "bell"
        static let bellslash: String = "bell.slash"
        static let message: String = "message"
        static let musicNote: String = "music.note"
        static let questionmark: String = "questionmark.circle"
        static let iphoneRadiowaves: String = "iphone.radiowaves.left.and.right"
        static let squarAarrowUp: String = "square.and.arrow.up"
        static let bubbleExclamationmark: String = "bubble.left.and.exclamationmark.bubble.right"
        static let advanceGearshape: String = "gearshape.arrow.triangle.2.circlepath"
        static let hourglass: String = "hourglass.circle"
        static let weekends: String = "calendar.badge.clock"
		static let paintbrushPointed: String = "paintbrush.pointed.fill"
		static let rectangle: String = "rectangle.fill"
		static let rectanglePortrait: String = "rectangle.portrait"
		static let transparency: String = "circle.lefthalf.filled"
		static let rectangleSplit: String = "rectangle.split.1x2"
		static let lineHorizontalDecrease: String = "line.3.horizontal.decrease"
        // List of SF Symbols for categories
        static  let sfSymbols = [
            "airplane", "alarm", "apps.iphone", "bag", "australsign.bank.building", "banknote", "barcode", "barcode.viewfinder",
            "basketball", "battery.100", "bicycle", "bicycle.circle", "figure.flexibility", "binoculars", "bolt",
            "bolt.shield", "book", "brain", "briefcase", "briefcase.fill", "building.2", "building.columns",
            "bubble.left", "bus", "calendar", "camera", "camera.macro", "car", "cart", "chart.bar",
            "checkmark.circle", "clock", "creditcard", "crown", "cup.and.saucer", "coloncurrencysign.ring.dashed",
            "desktopcomputer.and.arrow.down", "dollarsign.circle", "dumbbell",
            "ear", "ear.badge.checkmark", "ear.fill", "figure.american.football", "figure.badminton",
            "figure.basketball", "figure.boxing", "figure.climbing", "figure.core.training", "figure.fencing", "figure.gymnastics", "figure.handball","figure.strengthtraining.traditional",
            "figure.hiking",
            "figure.martial.arts", "figure.roll", "figure.run", "figure.snowboarding", "figure.stand",
            "figure.stand.line.dotted.figure.stand", "figure.surfing",
            "figure.volleyball", "figure.walk", "flag.checkered", "folder",
            "folder.badge.person.crop", "fork.knife.circle", "frying.pan", "fuelpump", "gamecontroller", "gift", "giftcard", "globe", "graduationcap", "hammer", "hand.point.down.fill",
            "hand.point.up.braille", "hand.point.up.left", "hand.raised", "hand.tap", "hand.wave",
            "headphones", "headphones.circle", "heart", "heart.fill", "heart.text.square",
            "heart.text.square.fill", "house", "lamp.desk", "laptopcomputer",
            "leaf", "lightbulb.2", "lock.shield", "lungs.fill", "macwindow.badge.plus", "magnifyingglass",
            "map", "medal", "moon","music.mic", "music.note", "network", "opticaldisc",
            "paintbrush", "paintpalette", "pencil", "person", "person.2", "person.3", "person.3.sequence.fill",
            "person.and.arrow.left.and.arrow.right", "person.circle", "person.crop.artframe",
            "person.crop.circle", "person.fill", "person.wave.2","receipt","rosette","sailboat", "scissors", "shield.checkerboard",
            "soccerball", "sparkles", "speedometer", "sportscourt", "star", "steeringwheel", "storefront",
            "sun.max", "tag","tennis.racket", "ticket", "timer", "trash",
            "trophy", "tshirt", "tree", "volleyball", "wand.and.rays.inverse", "waveform", "waveform.path", "waveform.path.ecg", "wifi", "wrench",
        ]
        
    }
    struct LottieAnimation {
        static let confetti: String = "Confetti.json"
        static let checkMark: String = "CheckMark.json"
        static let fireworks: String = "Fireworks.json"
        static let xmarkdown: String = "xmarkdown.json"
    }
    struct Limit {
        static let emojiInput: Int = 5
    }
    
    
}

enum DefaultColorScheme {
    case system
    case light
    case dark
}
