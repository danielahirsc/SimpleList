# SimpleList 📝

A minimalist, fast, and intuitive to-do list app for iOS built with SwiftUI and Core Data.

## ✨ Features

### 🎯 **Core Functionality**
- **Multiple Lists**: Organize tasks into different categories
- **Task Management**: Add, edit, delete, reorder, and check off tasks
- **Quick Add**: Natural language input with smart date parsing
- **Due Dates**: Set and track task deadlines
- **Pinning**: Pin important lists and tasks
- **Archive**: View and restore completed tasks

### 🎨 **Design & UX**
- **Polaris Design System**: Clean, focused interface
- **Custom Color Palette**: Light Teal, Dusty Blue, Blush Pink, Soft Cream
- **Custom Fonts**: Figtree (body) and Playfair Display (logo)
- **Haptic Feedback**: Tactile responses for interactions
- **Swipe Gestures**: Intuitive swipe actions for editing/deleting

### 🔐 **Authentication**
- **Apple Sign In**: Secure authentication with Apple ID
- **Local Data**: All data stored locally on device
- **Privacy Focused**: No cloud sync, complete privacy

### 📱 **Technical Features**
- **SwiftUI**: Modern iOS UI framework
- **Core Data**: Local persistence with automatic archiving
- **MVVM Architecture**: Clean separation of concerns
- **Natural Language Processing**: Smart date parsing from text input

## 🚀 Getting Started

### Prerequisites
- Xcode 15.0+
- iOS 17.0+
- Apple Developer Account (for Apple Sign In)

### Installation
1. Clone the repository
```bash
git clone https://github.com/yourusername/SimpleList.git
```

2. Open `SimpleList.xcodeproj` in Xcode

3. Configure Apple Sign In:
   - Select your project in Xcode
   - Go to "Signing & Capabilities"
   - Add "Sign in with Apple" capability

4. Build and run on iOS Simulator or device

## 🎨 Design System

### Colors
- **Light Teal**: `#7FD1C7` - Primary actions
- **Dusty Blue**: `#6B7C93` - Secondary elements
- **Blush Pink**: `#F4A6CD` - Accent highlights
- **Soft Cream**: `#F7F1F2` - Background (neutral cream)

### Typography
- **Logo**: Playfair Display (36pt, medium weight)
- **Body**: Figtree (16pt, regular weight)
- **Captions**: Figtree (14pt, regular weight)

## 📁 Project Structure

```
SimpleList/
├── SimpleListApp.swift          # App entry point
├── ContentView.swift            # Root view with authentication
├── Managers/
│   ├── AuthenticationManager.swift
│   └── TaskManager.swift
├── Utilities/
│   ├── DateParser.swift
│   └── HapticManager.swift
├── Views/
│   ├── WelcomeView.swift
│   ├── ListsView.swift
│   ├── TaskListView.swift
│   ├── ArchiveView.swift
│   ├── ProfileView.swift
│   ├── ListRowView.swift
│   ├── TaskRowView.swift
│   └── QuickAddView.swift
└── Assets.xcassets/
    └── Colors and Icons
```

## 🔧 Core Data Model

### List Entity
- `id`: UUID
- `name`: String
- `createdAt`: Date
- `isPinned`: Boolean
- `order`: Integer
- `tasks`: Relationship to Task

### Task Entity
- `id`: UUID
- `title`: String
- `isCompleted`: Boolean
- `dueDate`: Date (optional)
- `completedAt`: Date (optional)
- `isPinned`: Boolean
- `order`: Integer
- `list`: Relationship to List

## 🎯 Usage Examples

### Natural Language Input
- "Buy milk tomorrow" → Task: "Buy milk", Due: Tomorrow
- "Call mom this weekend" → Task: "Call mom", Due: This weekend
- "Finish project next week" → Task: "Finish project", Due: Next week

### Swipe Actions
- **Swipe Left**: Edit list/task
- **Swipe Right**: Delete or pin list/task

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Shopify Polaris** for design system inspiration
- **Apple** for SwiftUI and Core Data frameworks
- **Google Fonts** for Figtree and Playfair Display fonts

---

Built with ❤️ using SwiftUI and Core Data 