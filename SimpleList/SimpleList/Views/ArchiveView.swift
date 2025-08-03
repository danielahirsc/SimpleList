import SwiftUI
import CoreData

struct ArchiveView: View {
    @EnvironmentObject private var taskManager: TaskManager
    @State private var completedTasks: [Task] = []
    @State private var showingDeleteAlert = false
    @State private var taskToDelete: Task?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("SoftCream")
                .ignoresSafeArea()
                
                if completedTasks.isEmpty {
                    EmptyStateView(
                        icon: "archivebox",
                        title: "No completed tasks",
                        message: "Completed tasks will appear here for you to review or restore."
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(completedTasks, id: \.id) { task in
                                ArchivedTaskRowView(task: task) {
                                    restoreTask(task)
                                } onDelete: {
                                    taskToDelete = task
                                    showingDeleteAlert = true
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
            }
            .navigationTitle("Archive")
            .navigationBarTitleDisplayMode(.large)
            .alert("Delete Task", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    if let task = taskToDelete {
                        taskManager.deleteTask(task)
                        taskToDelete = nil
                    }
                }
            } message: {
                if let task = taskToDelete {
                    Text("Are you sure you want to permanently delete '\(task.title ?? "this task")'? This action cannot be undone.")
                }
            }
            .onAppear {
                loadCompletedTasks()
            }
        }
    }
    
    private func loadCompletedTasks() {
        completedTasks = taskManager.fetchAllCompletedTasks()
    }
    
    private func restoreTask(_ task: Task) {
        taskManager.toggleTaskCompletion(task)
        loadCompletedTasks()
    }
}

struct ArchivedTaskRowView: View {
    let task: Task
    let onRestore: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Completed Checkbox
            ZStack {
                Circle()
                    .fill(Color("LightTeal"))
                    .frame(width: 24, height: 24)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
            }
            
            // Task Content
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title ?? "Untitled Task")
                    .font(.custom("Figtree", size: 16, relativeTo: .body))
                    .fontWeight(.medium)
                    .foregroundColor(.gray)
                    .strikethrough(true)
                
                HStack(spacing: 8) {
                    if let completedAt = task.completedAt {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle")
                                .font(.system(size: 10))
                                .foregroundColor(.gray)
                            
                            Text("Completed \(formatCompletionDate(completedAt))")
                                .font(.custom("Figtree", size: 12, relativeTo: .caption))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    if let list = task.list {
                        Text("•")
                            .font(.custom("Figtree", size: 12, relativeTo: .caption))
                            .foregroundColor(.gray)
                        
                        Text(list.name ?? "Unknown List")
                            .font(.custom("Figtree", size: 12, relativeTo: .caption))
                            .foregroundColor(.gray)
                    }
                }
            }
            
            Spacer()
            
            // Action Buttons
            HStack(spacing: 12) {
                Button(action: onRestore) {
                    Image(systemName: "arrow.uturn.left")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("LightTeal"))
                }
                .buttonStyle(PlainButtonStyle())
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.8))
                .shadow(color: Color.black.opacity(0.02), radius: 1, x: 0, y: 1)
        )
    }
    
    private func formatCompletionDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDate(date, inSameDayAs: now) {
            return "today"
        } else if calendar.isDate(date, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: now) ?? now) {
            return "yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
}

#Preview {
    ArchiveView()
        .environmentObject(TaskManager(context: PersistenceController.shared.container.viewContext))
} 