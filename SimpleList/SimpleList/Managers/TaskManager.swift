import Foundation
import CoreData
import SwiftUI

@MainActor
class TaskManager: ObservableObject {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    // MARK: - List Operations
    
    func createList(name: String) -> List {
        let list = List(context: context)
        list.id = UUID()
        list.name = name
        list.createdAt = Date()
        list.order = getNextListOrder()
        list.isPinned = false
        
        saveContext()
        return list
    }
    
    func updateList(_ list: List, name: String) {
        list.name = name
        saveContext()
    }
    
    func deleteList(_ list: List) {
        context.delete(list)
        saveContext()
    }
    
    func toggleListPin(_ list: List) {
        list.isPinned.toggle()
        saveContext()
    }
    
    func reorderLists(_ lists: [List]) {
        for (index, list) in lists.enumerated() {
            list.order = Int32(index)
        }
        saveContext()
    }
    
    // MARK: - Task Operations
    
    func createTask(title: String, in list: List, dueDate: Date? = nil) -> Task {
        let task = Task(context: context)
        task.id = UUID()
        task.title = title
        task.createdAt = Date()
        task.dueDate = dueDate
        task.isCompleted = false
        task.isPinned = false
        task.order = getNextTaskOrder(in: list)
        task.list = list
        
        saveContext()
        return task
    }
    
    func updateTask(_ task: Task, title: String, dueDate: Date? = nil) {
        task.title = title
        task.dueDate = dueDate
        saveContext()
    }
    
    func deleteTask(_ task: Task) {
        context.delete(task)
        saveContext()
    }
    
    func toggleTaskCompletion(_ task: Task) {
        task.isCompleted.toggle()
        task.completedAt = task.isCompleted ? Date() : nil
        saveContext()
        
        // Provide haptic feedback
        HapticManager.shared.impact(.light)
    }
    
    func toggleTaskPin(_ task: Task) {
        task.isPinned.toggle()
        saveContext()
    }
    
    func reorderTasks(_ tasks: [Task], in list: List) {
        for (index, task) in tasks.enumerated() {
            task.order = Int32(index)
        }
        saveContext()
    }
    
    // MARK: - Fetch Operations
    
    func fetchLists() -> [List] {
        let request: NSFetchRequest<List> = List.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \List.isPinned, ascending: false),
            NSSortDescriptor(keyPath: \List.order, ascending: true),
            NSSortDescriptor(keyPath: \List.createdAt, ascending: true)
        ]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching lists: \(error)")
            return []
        }
    }
    
    func fetchActiveTasks(for list: List) -> [Task] {
        let request: NSFetchRequest<Task> = Task.fetchRequest()
        request.predicate = NSPredicate(format: "list == %@ AND isCompleted == NO", list)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Task.isPinned, ascending: false),
            NSSortDescriptor(keyPath: \Task.order, ascending: true),
            NSSortDescriptor(keyPath: \Task.createdAt, ascending: true)
        ]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching active tasks: \(error)")
            return []
        }
    }
    
    func fetchCompletedTasks(for list: List) -> [Task] {
        let request: NSFetchRequest<Task> = Task.fetchRequest()
        request.predicate = NSPredicate(format: "list == %@ AND isCompleted == YES", list)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Task.completedAt, ascending: false)
        ]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching completed tasks: \(error)")
            return []
        }
    }
    
    func fetchAllCompletedTasks() -> [Task] {
        let request: NSFetchRequest<Task> = Task.fetchRequest()
        request.predicate = NSPredicate(format: "isCompleted == YES")
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Task.completedAt, ascending: false)
        ]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching all completed tasks: \(error)")
            return []
        }
    }
    
    // MARK: - Helper Methods
    
    private func getNextListOrder() -> Int32 {
        let request: NSFetchRequest<List> = List.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \List.order, ascending: false)]
        request.fetchLimit = 1
        
        do {
            let lists = try context.fetch(request)
            return (lists.first?.order ?? -1) + 1
        } catch {
            return 0
        }
    }
    
    private func getNextTaskOrder(in list: List) -> Int32 {
        let request: NSFetchRequest<Task> = Task.fetchRequest()
        request.predicate = NSPredicate(format: "list == %@", list)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Task.order, ascending: false)]
        request.fetchLimit = 1
        
        do {
            let tasks = try context.fetch(request)
            return (tasks.first?.order ?? -1) + 1
        } catch {
            return 0
        }
    }
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }
} 