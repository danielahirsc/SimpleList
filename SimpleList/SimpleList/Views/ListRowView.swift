import SwiftUI
import CoreData

struct ListRowView: View {
    let list: List
    let onEdit: () -> Void
    @EnvironmentObject private var taskManager: TaskManager
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationLink(destination: TaskListView(list: list)) {
            HStack(spacing: 16) {
                // List Icon
                ZStack {
                    Circle()
                        .fill(Color("LightTeal").opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "list.bullet")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color("DustyBlue"))
                }
                
                // List Info
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(list.name ?? "Untitled List")
                            .font(.custom("Figtree", size: 18, relativeTo: .body))
                            .fontWeight(.medium)
                            .foregroundColor(.black)
                        
                        if list.isPinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 12))
                                .foregroundColor(Color("BlushPink"))
                        }
                    }
                    
                    HStack(spacing: 8) {
                        let activeTasks = taskManager.fetchActiveTasks(for: list)
                        let completedTasks = taskManager.fetchCompletedTasks(for: list)
                        
                        Text("\(activeTasks.count) active")
                            .font(.custom("Figtree", size: 14, relativeTo: .caption))
                            .foregroundColor(.gray)
                        
                        if completedTasks.count > 0 {
                            Text("•")
                                .font(.custom("Figtree", size: 14, relativeTo: .caption))
                                .foregroundColor(.gray)
                            
                            Text("\(completedTasks.count) completed")
                                .font(.custom("Figtree", size: 14, relativeTo: .caption))
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                Spacer()
                
                // Chevron
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                showingDeleteAlert = true
            } label: {
                Label("Delete", systemImage: "trash")
            }
            
            Button {
                taskManager.toggleListPin(list)
            } label: {
                Label(
                    list.isPinned ? "Unpin" : "Pin",
                    systemImage: list.isPinned ? "pin.slash" : "pin"
                )
            }
            .tint(list.isPinned ? .orange : Color("DustyBlue"))
        }
        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            Button {
                onEdit()
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(Color("LightTeal"))
        }
        .alert("Delete List", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                taskManager.deleteList(list)
            }
        } message: {
            Text("Are you sure you want to delete '\(list.name ?? "Untitled List")'? This action cannot be undone.")
        }
    }
}

#Preview {
    ListRowView(
        list: {
            let context = PersistenceController.shared.container.viewContext
            let list = List(context: context)
            list.id = UUID()
            list.name = "Sample List"
            list.createdAt = Date()
            list.isPinned = false
            return list
        }(),
        onEdit: {}
    )
    .environmentObject(TaskManager(context: PersistenceController.shared.container.viewContext))
    .padding()
} 