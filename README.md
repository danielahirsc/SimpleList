# SimpleList

A minimalist, fast, and intuitive to-do list app for iOS that supports multiple lists, archiving completed items, and Apple Sign In authentication.

## Features

### Core Functionality
- ✅ **Multiple Lists**: Create, rename, delete, and reorder lists
- ✅ **Task Management**: Add, edit, delete, reorder, and check off tasks
- ✅ **Automatic Archiving**: Completed tasks are automatically archived
- ✅ **Drag & Drop**: Reorder tasks and lists with intuitive gestures
- ✅ **Apple Sign In**: Secure authentication using Apple's identity system

### Advanced Features
- 📅 **Due Dates**: Set due dates for tasks with visual indicators
- 🎯 **Quick Add**: Natural language input (e.g., "Buy milk tomorrow")
- 📌 **Pinning**: Pin important tasks or lists to the top
- 📱 **Haptic Feedback**: Subtle tactile feedback for actions
- 📦 **Archive View**: Review and restore completed tasks
- 🎨 **Minimalist Design**: Clean, focused interface inspired by Apple Notes

### Design System
- **Fonts**: Figtree (default), Playfair Display (logo)
- **Colors**: Light Teal (#9ECAD6), Dusty Blue (#748DAE), Blush Pink (#F5CBCB), Soft Cream (#FFEAEA)
- **Design**: Polaris-inspired layout and spacing
- **Tone**: Calm, focused, and helpful

## Technical Stack

- **Platform**: iOS 16+ (iPhone only)
- **Framework**: SwiftUI
- **Database**: Core Data (local storage)
- **Authentication**: Apple Sign In
- **Architecture**: MVVM with ObservableObject pattern

## Project Structure

```
SimpleList/
├── SimpleListApp.swift          # App entry point
├── ContentView.swift            # Main navigation
├── Views/                       # UI Components
│   ├── WelcomeView.swift        # Authentication screen
│   ├── ListsView.swift          # Lists management
│   ├── TaskListView.swift       # Tasks management
│   ├── TaskRowView.swift        # Individual task row
│   ├── ListRowView.swift        # Individual list row
│   ├── QuickAddView.swift       # Natural language input
│   ├── ArchiveView.swift        # Completed tasks
│   └── ProfileView.swift        # User profile
├── Managers/                    # Business Logic
│   ├── TaskManager.swift        # Core Data operations
│   └── AuthenticationManager.swift # Apple Sign In
├── Utilities/                   # Helper Classes
│   ├── DateParser.swift         # Natural language parsing
│   └── HapticManager.swift     # Tactile feedback
└── Assets.xcassets/            # Colors and icons
```

## Installation

1. Open `SimpleList.xcodeproj` in Xcode 15+
2. Select your development team in project settings
3. Build and run on iOS 16+ device or simulator

## Usage

### Getting Started
1. Launch the app and sign in with Apple
2. Create your first list using the "+" button
3. Add tasks using the quick add feature or manual entry
4. Use natural language like "Buy milk tomorrow" for automatic due date parsing

### Task Management
- **Complete**: Tap the checkbox to mark tasks as done
- **Edit**: Swipe left or tap the pencil icon
- **Delete**: Swipe right to delete
- **Pin**: Swipe right to pin important tasks
- **Reorder**: Drag and drop to reorder

### Lists Management
- **Create**: Use the "+" button in the Lists tab
- **Edit**: Swipe left on a list to edit
- **Delete**: Swipe right to delete
- **Pin**: Swipe right to pin important lists
- **Reorder**: Drag and drop to reorder

### Archive
- View all completed tasks in the Archive tab
- Restore tasks by tapping the restore button
- Permanently delete archived tasks

## Natural Language Examples

The quick add feature supports various natural language patterns:

- "Buy milk tomorrow" → Task with tomorrow's due date
- "Call mom this weekend" → Task due this weekend
- "Finish project next week" → Task due next week
- "Pick up dry cleaning" → Task without due date
- "Meeting on Monday" → Task due next Monday
- "Dentist appointment in 2 weeks" → Task due in 2 weeks

## Privacy & Data

- **Local Storage**: All data is stored locally using Core Data
- **No Cloud Sync**: No backend or cloud synchronization
- **Apple Sign In**: Secure authentication without storing passwords
- **Offline First**: Works completely offline

## Design Philosophy

SimpleList follows a minimalist approach inspired by Apple's design principles:

- **Focus**: Clean interfaces that help users focus on their tasks
- **Efficiency**: Quick actions and natural language input
- **Privacy**: Local data storage with no cloud dependencies
- **Accessibility**: Clear typography and intuitive interactions

## Future Enhancements

Potential features for future versions:
- Widgets for quick task viewing
- Siri integration for voice commands
- Export/import functionality
- Custom themes and colors
- Recurring tasks
- Task categories and tags

## Requirements

- iOS 16.0+
- Xcode 15.0+
- iPhone device or simulator

## License

This project is created for educational and demonstration purposes.

---

Built with ❤️ using SwiftUI and Core Data 