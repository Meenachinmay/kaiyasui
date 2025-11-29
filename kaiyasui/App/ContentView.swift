//
//  ContentView.swift
//  kaiyasui
//
//  Created by Chinmay Anand on 2025/11/29.
//

import SwiftUI
import FirebaseAuth

struct ContentView: View {

    @ObservedObject private var authService = AuthService.shared

    @StateObject private var notificationService = NotificationService()

    

    // Custom Tab Bar styling via init

    init() {

        UITabBar.appearance().backgroundColor = UIColor.white

        UITabBar.appearance().barTintColor = UIColor.white

        UITabBar.appearance().unselectedItemTintColor = UIColor.black.withAlphaComponent(0.6)

        UITabBar.appearance().tintColor = UIColor.black

        

        // Add top border to tab bar

        let appearance = UITabBarAppearance()

        appearance.configureWithOpaqueBackground()

        appearance.backgroundColor = .white

        appearance.shadowImage = UIImage() // Remove default shadow

        appearance.shadowColor = .black // Set border color

        

        UITabBar.appearance().standardAppearance = appearance

        UITabBar.appearance().scrollEdgeAppearance = appearance

    }

    

    var body: some View {

        Group {

            if authService.user != nil {

                MainTabView()

                    .task {

                        await authService.syncUser()

                        if let email = authService.user?.email {

                            notificationService.startListening(for: email)

                        }

                    }

            } else {

                LoginView()

                    .onAppear {

                        notificationService.stopListening()

                    }

            }

        }

        .environmentObject(authService)

        .environmentObject(notificationService)

    }

}



struct MainTabView: View {

    @EnvironmentObject var notificationService: NotificationService

    

    var body: some View {

        TabView {

            InventoryView()

                .tabItem {

                    Label("Inventory", systemImage: "list.dash")

                }

            

            SubscriptionView()

                .tabItem {

                    Label("Subs", systemImage: "bell.badge")

                }

            

            NotificationsView()

                .tabItem {

                    Label("Alerts", systemImage: "exclamationmark.bubble")

                }

                .badge(notificationService.unreadCount > 0 ? notificationService.unreadCount : 0)

            

            SettingsView()

                .tabItem {

                    Label("Settings", systemImage: "gear")

                }

        }

        .accentColor(.black)

    }

}



#Preview {

    ContentView()

}
