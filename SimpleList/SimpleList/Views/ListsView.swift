import SwiftUI
import CoreData

struct ListsView: View {
    @EnvironmentObject private var taskManager: TaskManager
    @State private var lists: [List] = []
    @State private var showingAddList = false
    @State private var editingList: List?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("SoftCream")
                    .ignoresSafeArea()
                
                if lists.isEmpty {
                    EmptyStateView(
                        icon: "list.bullet",
                        title: "No lists yet",
                        message: "Create your first list to get started organizing your tasks."
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(lists, id: \.id) { list in
                                ListRowView(list: list) {
                                    editingList = list
                                }
                            }
                            .onMove { from, to in
                                lists.move(fromOffsets: from, toOffset: to)
                                taskManager.reorderLists(lists)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
            }
            .navigationTitle("Lists")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddList = true
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.black)
                    }
                }
            }
            .sheet(isPresented: $showingAddList) {
                AddListView(isPresented: $showingAddList, taskManager: taskManager)
                    .onDisappear {
                        loadLists()
                    }
            }
            .sheet(item: $editingList) { list in
                EditListView(list: list, isPresented: $editingList, taskManager: taskManager)
                    .onDisappear {
                        loadLists()
                    }
            }
        }
        .onAppear {
            loadLists()
        }
    }
    
    private func loadLists() {
        lists = taskManager.fetchLists()
    }
}

struct AddListView: View {
    @Binding var isPresented: Bool
    let taskManager: TaskManager
    @State private var listName = ""
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("SoftCream")
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    VStack(spacing: 16) {
                        Text("Create New List")
                            .font(.custom("Figtree", size: 24, relativeTo: .title2))
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                        
                        Text("Give your list a meaningful name")
                            .font(.custom("Figtree", size: 16, relativeTo: .body))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    
                    VStack(spacing: 20) {
                        TextField("List name", text: $listName)
                            .font(.custom("Figtree", size: 18, relativeTo: .body))
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .focused($isTextFieldFocused)
                            .padding(.horizontal, 20)
                        
                        Button(action: createList) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Create List")
                            }
                            .font(.custom("Figtree", size: 16, relativeTo: .body))
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(
                                listName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? Color.gray
                                : Color("LightTeal")
                            )
                            .cornerRadius(12)
                            .padding(.horizontal, 20)
                        }
                        .disabled(listName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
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
    
    private func createList() {
        let trimmedName = listName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        _ = taskManager.createList(name: trimmedName)
        HapticManager.shared.impact(.medium)
        isPresented = false
    }
}

struct EditListView: View {
    let list: List
    @Binding var isPresented: List?
    let taskManager: TaskManager
    @State private var listName: String
    @FocusState private var isTextFieldFocused: Bool
    
    init(list: List, isPresented: Binding<List?>, taskManager: TaskManager) {
        self.list = list
        self._isPresented = isPresented
        self.taskManager = taskManager
        self._listName = State(initialValue: list.name ?? "")
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("SoftCream")
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    VStack(spacing: 16) {
                        Text("Edit List")
                            .font(.custom("Figtree", size: 24, relativeTo: .title2))
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                        
                        Text("Update your list name")
                            .font(.custom("Figtree", size: 16, relativeTo: .body))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    
                    VStack(spacing: 20) {
                        TextField("List name", text: $listName)
                            .font(.custom("Figtree", size: 18, relativeTo: .body))
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .focused($isTextFieldFocused)
                            .padding(.horizontal, 20)
                        
                        Button(action: updateList) {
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
                                listName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? Color.gray
                                : Color("LightTeal")
                            )
                            .cornerRadius(12)
                            .padding(.horizontal, 20)
                        }
                        .disabled(listName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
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
    
    private func updateList() {
        let trimmedName = listName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        taskManager.updateList(list, name: trimmedName)
        isPresented = nil
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(Color("LightTeal"))
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.custom("Figtree", size: 20, relativeTo: .title3))
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                
                Text(message)
                    .font(.custom("Figtree", size: 16, relativeTo: .body))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ListsView()
        .environmentObject(TaskManager(context: PersistenceController.shared.container.viewContext))
} 