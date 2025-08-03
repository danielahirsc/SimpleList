import SwiftUI
import CoreData

struct TaskListView: View {
    let list: List
    @EnvironmentObject private var taskManager: TaskManager
    @State private var tasks: [Task] = []
    @State private var showingQuickAdd = false
    @State private var editingTask: Task?
    @State private var showingDeleteAlert = false
    @State private var taskToDelete: Task?
    
    var body: some View {
        ZStack {
            Color("SoftCream")
                .ignoresSafeArea()
            
            if tasks.isEmpty {
                EmptyStateView(
                    icon: "checkmark.circle",
                    title: "No tasks yet",
                    message: "Add your first task to get started with '\(list.name ?? "this list")'."
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(tasks, id: \.id) { task in
                            TaskRowView(task: task) {
                                editingTask = task
                            } onDelete: {
                                taskToDelete = task
                                showingDeleteAlert = true
                            }
                        }
                        .onMove { from, to in
                            tasks.move(fromOffsets: from, toOffset: to)
                            taskManager.reorderTasks(tasks, in: list)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
        }
        .navigationTitle(list.name ?? "Untitled List")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingQuickAdd = true
                }) {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.black)
                }
            }
        }
        .sheet(isPresented: $showingQuickAdd) {
            QuickAddView(list: list, isPresented: $showingQuickAdd, taskManager: taskManager)
        }
        .sheet(item: $editingTask) { task in
            EditTaskView(task: task, isPresented: $editingTask, taskManager: taskManager)
        }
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
                Text("Are you sure you want to delete '\(task.title ?? "this task")'?")
            }
        }
        .onAppear {
            loadTasks()
        }
    }
    
    private func loadTasks() {
        tasks = taskManager.fetchActiveTasks(for: list)
    }
}

struct EditTaskView: View {
    let task: Task
    @Binding var isPresented: Task?
    let taskManager: TaskManager
    @State private var taskTitle: String
    @State private var dueDate: Date?
    @State private var hasDueDate = false
    @FocusState private var isTextFieldFocused: Bool
    
    init(task: Task, isPresented: Binding<Task?>, taskManager: TaskManager) {
        self.task = task
        self._isPresented = isPresented
        self.taskManager = taskManager
        self._taskTitle = State(initialValue: task.title ?? "")
        self._dueDate = State(initialValue: task.dueDate)
        self._hasDueDate = State(initialValue: task.dueDate != nil)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("SoftCream")
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    VStack(spacing: 16) {
                        Text("Edit Task")
                            .font(.custom("Figtree", size: 24, relativeTo: .title2))
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                        
                        Text("Update your task details")
                            .font(.custom("Figtree", size: 16, relativeTo: .body))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    
                    VStack(spacing: 20) {
                        TextField("Task title", text: $taskTitle)
                            .font(.custom("Figtree", size: 18, relativeTo: .body))
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .focused($isTextFieldFocused)
                            .padding(.horizontal, 20)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle("Set due date", isOn: $hasDueDate)
                                .font(.custom("Figtree", size: 16, relativeTo: .body))
                                .foregroundColor(.black)
                            
                            if hasDueDate {
                                DatePicker(
                                    "Due date",
                                    selection: Binding(
                                        get: { dueDate ?? Date() },
                                        set: { dueDate = $0 }
                                    ),
                                    displayedComponents: .date
                                )
                                .datePickerStyle(CompactDatePickerStyle())
                                .font(.custom("Figtree", size: 16, relativeTo: .body))
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Button(action: updateTask) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save Changes")
                            }
                            .font(.custom("Figtree", size: 16, relativeTo: .body))
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(
                                taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? Color.gray
                                : Color("LightTeal")
                            )
                            .cornerRadius(12)
                            .padding(.horizontal, 20)
                        }
                        .disabled(taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    
                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = nil
                    }
                    .foregroundColor(.black)
                }
            }
        }
        .onAppear {
            isTextFieldFocused = true
        }
    }
    
    private func updateTask() {
        let trimmedTitle = taskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        
        let finalDueDate = hasDueDate ? dueDate : nil
        taskManager.updateTask(task, title: trimmedTitle, dueDate: finalDueDate)
        isPresented = nil
    }
}

#Preview {
    NavigationView {
        TaskListView(
            list: {
                let context = PersistenceController.shared.container.viewContext
                let list = List(context: context)
                list.id = UUID()
                list.name = "Sample List"
                list.createdAt = Date()
                return list
            }()
        )
        .environmentObject(TaskManager(context: PersistenceController.shared.container.viewContext))
    }
} 