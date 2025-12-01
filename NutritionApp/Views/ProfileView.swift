//
//  ProfileView.swift
//  NutritionApp
//
//  Created on 2024
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @State private var showQuestionnaire = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // User info
                        if let user = appState.user {
                            VStack(spacing: 16) {
                                Text("👤")
                                    .font(.system(size: 60))
                                
                                if let calories = user.calories {
                                    VStack(spacing: 8) {
                                        Text("Ваша норма на день")
                                            .font(.system(size: 14))
                                            .foregroundColor(Color("TextSecondary"))
                                        
                                        Text("\(calories) ккал")
                                            .font(.system(size: 32, weight: .bold))
                                            .foregroundColor(Color("TextPrimary"))
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(16)
                            .padding(.horizontal, 24)
                            .padding(.top, 24)
                            
                            // Macros
                            if let protein = user.protein, let fat = user.fat, let carbs = user.carbs {
                                VStack(spacing: 16) {
                                    MacroRow(icon: "🥚", title: "Белки", value: String(format: "%.0f", protein), unit: "г")
                                    MacroRow(icon: "🥥", title: "Жиры", value: String(format: "%.0f", fat), unit: "г")
                                    MacroRow(icon: "🍚", title: "Углеводы", value: String(format: "%.0f", carbs), unit: "г")
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(16)
                                .padding(.horizontal, 24)
                            }
                        }
                        
                        // Actions
                        VStack(spacing: 12) {
                            Button(action: {
                                showQuestionnaire = true
                            }) {
                                HStack {
                                    Text("✏️ Обновить анкету")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(Color("TextPrimary"))
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14))
                                        .foregroundColor(Color("TextSecondary"))
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(16)
                            }
                            
                            Button(action: {
                                appState.logout()
                            }) {
                                HStack {
                                    Text("Выйти")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.red)
                                    Spacer()
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(16)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showQuestionnaire) {
                QuestionnaireView()
            }
            .onAppear {
                Task {
                    await appState.loadUser()
                }
            }
        }
    }
}

struct MacroRow: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        HStack {
            Text(icon)
                .font(.system(size: 24))
            
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(Color("TextPrimary"))
            
            Spacer()
            
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("TextPrimary"))
                Text(unit)
                    .font(.system(size: 14))
                    .foregroundColor(Color("TextSecondary"))
            }
        }
    }
}

