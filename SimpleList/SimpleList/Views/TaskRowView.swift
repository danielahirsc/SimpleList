import SwiftUI
import CoreData

struct TaskRowView: View {
    let task: Task
    let onEdit: () -> Void
    let onDelete: () -> Void
    @EnvironmentObject private var taskManager: TaskManager
    
    var body: some View {
        HStack(spacing: 16) {
            // Checkbox
            Button(action: {
                taskManager.toggleTaskCompletion(task)
            }) {
                ZStack {
                    Circle()
                        .stroke(task.isCompleted ? Color("LightTeal") : Color.gray.opacity(0.3), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if task.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color("LightTeal"))
                    }
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // Task Content
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(task.title ?? "Untitled Task")
                        .font(.custom("Figtree", size: 16, relativeTo: .body))
                        .fontWeight(.medium)
                        .foregroundColor(task.isCompleted ? .gray : .black)
                        .strikethrough(task.isCompleted)
                    
                    if task.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 10))
                            .foregroundColor(Color("BlushPink"))
                    }
                }
                
                if let dueDate = task.dueDate {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 10))
                            .foregroundColor(dueDateColor(dueDate))
                        
                        Text(DateParser.shared.formatDueDate(dueDate))
                            .font(.custom("Figtree", size: 12, relativeTo: .caption))
                            .foregroundColor(dueDateColor(dueDate))
                    }
                }
            }
            
            Spacer()
            
            // Edit Button
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.03), radius: 1, x: 0, y: 1)
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
            
            Button {
                taskManager.toggleTaskPin(task)
            } label: {
                Label(
                    task.isPinned ? "Unpin" : "Pin",
                    systemImage: task.isPinned ? "pin.slash" : "pin"
                )
            }
            .tint(task.isPinned ? .orange : Color("DustyBlue"))
        }
        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            Button {
                onEdit()
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(Color("LightTeal"))
        }
    }
    
    private func dueDateColor(_ date: Date) -> Color {
        if DateParser.shared.isOverdue(date) {
            return .red
        } else if DateParser.shared.isDueToday(date) {
            return Color("BlushPink")
        } else {
            return .gray
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        TaskRowView(
            task: {
                let context = PersistenceController.shared.container.viewContext
                let task = Task(context: context)
                task.id = UUID()
                task.title = "Sample Task"
                task.createdAt = Date()
                task.isCompleted = false
                task.isPinned = false
                task.dueDate = Date().addingTimeInterval(86400) // Tomorrow
                return task
            }(),
            onEdit: {},
            onDelete: {}
        )
        
        TaskRowView(
            task: {
                let context = PersistenceController.shared.container.viewContext
                let task = Task(context: context)
                task.id = UUID()
                task.title = "Completed Task"
                task.createdAt = Date()
                task.isCompleted = true
                task.isPinned = true
                task.completedAt = Date()
                return task
            }(),
            onEdit: {},
            onDelete: {}
        )
    }
    .environmentObject(TaskManager(context: PersistenceController.shared.container.viewContext))
    .padding()
} 