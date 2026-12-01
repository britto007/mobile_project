import SwiftUI

// MARK: - Admin Main Tab Navigation
struct AdminTabView: View {
    @EnvironmentObject var firestoreManager: FirestoreManager

    var body: some View {
        TabView {
            AdminDashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }

            AdminFlightsView()
                .tabItem {
                    Label("Flights", systemImage: "airplane")
                }

            AdminBookingsView()
                .tabItem {
                    Label("Bookings", systemImage: "list.bullet.rectangle.portrait.fill")
                }
                .badge(firestoreManager.bookings.count)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
    }
}

struct AdminTabView_Previews: PreviewProvider {
    static var previews: some View {
        AdminTabView()
            .environmentObject(AuthViewModel())
            .environmentObject(FirestoreManager())
    }
}
