//
//  LoginView.swift
//  NutritionApp
//
//  Created on 2024
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @State private var loginMethod: LoginMethod? = nil
    @State private var phoneNumber = ""
    @State private var telegramId = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    enum LoginMethod {
        case phone
        case telegram
    }
    
    var body: some View {
        ZStack {
            Color("BackgroundColor")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    Spacer()
                        .frame(height: 60)
                    
                    VStack(spacing: 16) {
                        Text("💪")
                            .font(.system(size: 80))
                        
                        Text("Добро пожаловать в Step One")
                            .font(.system(size: 24, weight: .bold))
                            .multilineTextAlignment(.center)
                            .foregroundColor(Color("TextPrimary"))
                        
                        Text("Самое тяжелое вы уже сделали - первый шаг")
                            .font(.system(size: 16))
                            .multilineTextAlignment(.center)
                            .foregroundColor(Color("TextSecondary"))
                            .padding(.horizontal)
                    }
                    
                    Spacer()
                        .frame(height: 40)
                    
                    if loginMethod == nil {
                        // Выбор способа входа
                        VStack(spacing: 16) {
                            Button(action: {
                                withAnimation {
                                    loginMethod = .phone
                                }
                            }) {
                                HStack {
                                    Image(systemName: "phone.fill")
                                        .font(.system(size: 20))
                                    Text("Войти по номеру телефона")
                                        .font(.system(size: 18, weight: .semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color("AccentColor"))
                                .foregroundColor(.white)
                                .cornerRadius(16)
                                .shadow(color: Color("AccentColor").opacity(0.4), radius: 12, x: 0, y: 4)
                            }
                            
                            Button(action: {
                                withAnimation {
                                    loginMethod = .telegram
                                }
                            }) {
                                HStack {
                                    Text("📱")
                                        .font(.system(size: 24))
                                    Text("Войти по Telegram ID")
                                        .font(.system(size: 18, weight: .semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.white)
                                .foregroundColor(Color("TextPrimary"))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1.5)
                                )
                                .cornerRadius(16)
                                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                            }
                        }
                    } else {
                        // Форма входа
                        VStack(spacing: 20) {
                            if loginMethod == .phone {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Номер телефона")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(Color("TextSecondary"))
                                    
                                    TextField("+7 (999) 123-45-67", text: $phoneNumber)
                                        .keyboardType(.phonePad)
                                        .font(.system(size: 18))
                                        .foregroundColor(Color("TextPrimary"))
                                        .padding(16)
                                        .background(Color.white)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                                        )
                                        .cornerRadius(16)
                                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                                }
                            } else {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Telegram ID")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(Color("TextSecondary"))
                                    
                                    TextField("Введите ваш Telegram ID", text: $telegramId)
                                        .keyboardType(.numberPad)
                                        .font(.system(size: 18))
                                        .foregroundColor(Color("TextPrimary"))
                                        .padding(16)
                                        .background(Color.white)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                                        )
                                        .cornerRadius(16)
                                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                                    
                                    Text("Найти ID можно в @userinfobot")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color("TextSecondary"))
                                        .padding(.top, 4)
                                }
                            }
                            
                            Button(action: {
                                Task {
                                    if loginMethod == .phone {
                                        await loginByPhone()
                                    } else {
                                        await loginByTelegramId()
                                    }
                                }
                            }) {
                                HStack {
                                    if isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Text("Войти")
                                            .font(.system(size: 18, weight: .semibold))
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(canLogin ? Color("AccentColor") : Color.gray.opacity(0.3))
                                .foregroundColor(.white)
                                .cornerRadius(16)
                                .shadow(color: canLogin ? Color("AccentColor").opacity(0.4) : Color.clear, radius: 12, x: 0, y: 4)
                            }
                            .disabled(!canLogin || isLoading)
                            
                            Button(action: {
                                withAnimation {
                                    loginMethod = nil
                                    phoneNumber = ""
                                    telegramId = ""
                                    errorMessage = nil
                                }
                            }) {
                                Text("← Назад")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color("TextSecondary"))
                            }
                        }
                    }
                    
                    if let error = errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text(error)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.red)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                        .padding(.horizontal, 32)
                    }
                    
                    Spacer()
                        .frame(height: 40)
                }
                .padding(.horizontal, 32)
            }
        }
    }
    
    private var canLogin: Bool {
        if loginMethod == .phone {
            return !phoneNumber.isEmpty && phoneNumber.count >= 10
        } else if loginMethod == .telegram {
            return !telegramId.isEmpty && Int(telegramId) != nil
        }
        return false
    }
    
    private func loginByPhone() async {
        isLoading = true
        errorMessage = nil
        
        let result = await APIService.shared.createUserByPhone(phone: phoneNumber)
        
        await MainActor.run {
            isLoading = false
            
            switch result {
            case .success(let userId):
                appState.setUserId(userId)
            case .failure(let error):
                errorMessage = "Ошибка входа: \(error.localizedDescription)"
            }
        }
    }
    
    private func loginByTelegramId() async {
        guard let telegramIdInt = Int(telegramId) else {
            errorMessage = "Неверный формат Telegram ID"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let result = await APIService.shared.loginByTelegramId(telegramId: telegramIdInt)
        
        await MainActor.run {
            isLoading = false
            
            switch result {
            case .success(let user):
                appState.setUserId(user.id)
                if let calories = user.calories {
                    appState.setQuestionnaireFilled(true)
                }
                // Загружаем данные пользователя
                Task {
                    await appState.loadUser()
                }
            case .failure(let error):
                let errorDesc = error.localizedDescription
                errorMessage = "Ошибка входа: \(errorDesc)"
            }
        }
    }
}

