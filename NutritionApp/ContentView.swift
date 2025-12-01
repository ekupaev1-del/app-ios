//
//  ContentView.swift
//  NutritionApp
//
//  Created on 2024
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Group {
            if appState.userId == nil {
                // Показываем экран входа/регистрации
                LoginView()
            } else if !appState.isQuestionnaireFilled {
                // Показываем анкету
                QuestionnaireView()
            } else {
                // Показываем главный экран с чатом
                MainTabView()
            }
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ChatView()
                .tabItem {
                    Label("Чат", systemImage: "message.fill")
                }
                .tag(0)
            
            ReportView()
                .tabItem {
                    Label("Отчеты", systemImage: "calendar")
                }
                .tag(1)
            
            ProfileView()
                .tabItem {
                    Label("Профиль", systemImage: "person.fill")
                }
                .tag(2)
        }
        .accentColor(Color("AccentColor"))
    }
}

