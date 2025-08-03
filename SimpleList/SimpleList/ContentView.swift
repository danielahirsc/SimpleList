import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var authManager: AuthenticationManager
    @StateObject private var taskManager: TaskManager
    
    init() {
        // This will be properly initialized in the body
        self._taskManager = StateObject(wrappedValue: TaskManager(context: PersistenceController.shared.container.viewContext))
    }
    
    var body: some View {
        Group {
            if authManager.isAuthenticated {
                MainTabView()
                    .environmentObject(taskManager)
            } else {
                WelcomeView()
            }
        }
        .animation(.easeInOut, value: authManager.isAuthenticated)
    }
}

struct MainTabView: View {
    @EnvironmentObject private var authManager: AuthenticationManager
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            Color("SoftCream")
                .ignoresSafeArea()
            
            TabView(selection: $selectedTab) {
                ListsView()
                    .tabItem {
                        Image(systemName: "list.bullet")
                        Text("Lists")
                    }
                    .tag(0)
                
                ArchiveView()
                    .tabItem {
                        Image(systemName: "archivebox")
                        Text("Archive")
                    }
                    .tag(1)
                
                ProfileView()
                    .tabItem {
                        Image(systemName: "person.circle")
                        Text("Profile")
                    }
                    .tag(2)
            }
            .accentColor(Color("DustyBlue"))
        }
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
        .environmentObject(AuthenticationManager())
}
