import SwiftUI

// MARK: - Passenger Main Tab Navigation
struct UserTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var firestoreManager: FirestoreManager

    private var myBookingCount: Int {
        firestoreManager.visibleBookings(for: authViewModel.userId, role: .user).count
    }

    var body: some View {
        TabView {
            FlightListView()
                .tabItem {
                    Label("Flights", systemImage: "airplane.departure")
                }

            MyBookingsView()
                .tabItem {
                    Label("My Trips", systemImage: "ticket.fill")
                }
                .badge(myBookingCount)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
    }
}

struct UserTabView_Previews: PreviewProvider {
    static var previews: some View {
        UserTabView()
            .environmentObject(AuthViewModel())
            .environmentObject(FirestoreManager())
    }
}
