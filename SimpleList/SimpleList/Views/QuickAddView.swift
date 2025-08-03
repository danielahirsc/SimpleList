import SwiftUI
import CoreData

struct QuickAddView: View {
    let list: List
    @Binding var isPresented: Bool
    let taskManager: TaskManager
    @State private var taskText = ""
    @State private var parsedTitle = ""
    @State private var parsedDueDate: Date?
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("SoftCream")
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    VStack(spacing: 16) {
                        Text("Quick Add Task")
                            .font(.custom("Figtree", size: 24, relativeTo: .title2))
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                        
                        Text("Type naturally to add tasks with due dates")
                            .font(.custom("Figtree", size: 16, relativeTo: .body))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 12) {
                            TextField("e.g., Buy milk tomorrow", text: $taskText)
                                .font(.custom("Figtree", size: 18, relativeTo: .body))
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .focused($isTextFieldFocused)
                                .onChange(of: taskText) { newValue in
                                    parseTaskText(newValue)
                                }
                            
                            if !parsedTitle.isEmpty {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(Color("LightTeal"))
                                    Text("Task: \(parsedTitle)")
                                        .font(.custom("Figtree", size: 14, relativeTo: .caption))
                                        .foregroundColor(.gray)
                                }
                            }
                            
                            if let dueDate = parsedDueDate {
                                HStack {
                                    Image(systemName: "calendar")
                                        .foregroundColor(Color("BlushPink"))
                                    Text("Due: \(DateParser.shared.formatDueDate(dueDate))")
                                        .font(.custom("Figtree", size: 14, relativeTo: .caption))
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        VStack(spacing: 12) {
                            Text("Examples:")
                                .font(.custom("Figtree", size: 14, relativeTo: .caption))
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                ExampleRow(text: "Buy milk tomorrow", description: "Adds task with due date")
                                ExampleRow(text: "Call mom this weekend", description: "Sets due date to weekend")
                                ExampleRow(text: "Finish project next week", description: "Sets due date to next week")
                                ExampleRow(text: "Pick up dry cleaning", description: "Adds task without due date")
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Button(action: addTask) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Add Task")
                            }
                            .font(.custom("Figtree", size: 16, relativeTo: .body))
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(
                                parsedTitle.isEmpty
                                ? Color.gray
                                : Color("LightTeal")
                            )
                            .cornerRadius(12)
                            .padding(.horizontal, 20)
                        }
                        .disabled(parsedTitle.isEmpty)
                    }
                    
                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(.black)
                }
            }
        }
        .onAppear {
            isTextFieldFocused = true
        }
    }
    
    private func parseTaskText(_ text: String) {
        let result = DateParser.shared.parseDate(from: text)
        parsedTitle = result.cleanedText.trimmingCharacters(in: .whitespacesAndNewlines)
        parsedDueDate = result.dueDate
    }
    
    private func addTask() {
        guard !parsedTitle.isEmpty else { return }
        
        _ = taskManager.createTask(title: parsedTitle, in: list, dueDate: parsedDueDate)
        isPresented = false
    }
}

struct ExampleRow: View {
    let text: String
    let description: String
    
    var body: some View {
        HStack {
            Text("• \(text)")
                .font(.custom("Figtree", size: 14, relativeTo: .caption))
                .foregroundColor(.black)
            
            Spacer()
            
            Text(description)
                .font(.custom("Figtree", size: 12, relativeTo: .caption2))
                .foregroundColor(.gray)
        }
    }
}

#Preview {
    QuickAddView(
        list: {
            let context = PersistenceController.shared.container.viewContext
            let list = List(context: context)
            list.id = UUID()
            list.name = "Sample List"
            list.createdAt = Date()
            return list
        }(),
        isPresented: .constant(true),
        taskManager: TaskManager(context: PersistenceController.shared.container.viewContext)
    )
} 