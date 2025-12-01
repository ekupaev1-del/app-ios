//
//  QuestionnaireView.swift
//  NutritionApp
//
//  Created on 2024
//

import SwiftUI

struct QuestionnaireView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentStep = 0
    @State private var gender: String = ""
    @State private var age: String = ""
    @State private var weight: String = ""
    @State private var height: String = ""
    @State private var activity: String = ""
    @State private var goal: String = ""
    @State private var calculatedMacros: CalculatedMacros?
    
    var body: some View {
        ZStack {
            Color("BackgroundColor")
                .ignoresSafeArea()
            
            if currentStep == 0 {
                welcomeScreen
            } else if currentStep == 7 {
                resultsScreen
            } else {
                questionScreen
            }
        }
    }
    
    // MARK: - Welcome Screen
    
    private var welcomeScreen: some View {
        VStack(spacing: 24) {
            Spacer()
            
            VStack(spacing: 16) {
                Text("ТВОЙ ДНЕВНИК ПИТАНИЯ")
                    .font(.system(size: 12, weight: .light))
                    .tracking(2)
                    .foregroundColor(.gray)
                
                Text("Считаем, сколько\nкалорий нужно в\nдень")
                    .font(.system(size: 32, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color("TextPrimary"))
                
                Text("Просто ответьте на пару вопросов.")
                    .font(.system(size: 16))
                    .foregroundColor(Color("TextSecondary"))
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            Button(action: {
                withAnimation {
                    currentStep = 1
                }
            }) {
                HStack {
                    Text("Начать!")
                        .font(.system(size: 18, weight: .semibold))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 16, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color("AccentColor"))
                .foregroundColor(.white)
                .cornerRadius(50)
                .shadow(color: Color("AccentColor").opacity(0.4), radius: 12, x: 0, y: 4)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 40)
        }
    }
    
    // MARK: - Question Screen
    
    private var questionScreen: some View {
        VStack(spacing: 0) {
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 4)
                    
                    Rectangle()
                        .fill(Color("AccentColor"))
                        .frame(width: geometry.size.width * progress, height: 4)
                }
            }
            .frame(height: 4)
            .padding(.horizontal)
            .padding(.top, 8)
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ТВОЙ ДНЕВНИК ПИТАНИЯ")
                            .font(.system(size: 12, weight: .light))
                            .tracking(1)
                            .foregroundColor(Color("TextSecondary"))
                        
                        Text("Считаем, сколько калорий нужно в день")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color("TextPrimary"))
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    
                    // Question content
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 12) {
                            Text(stepIcon)
                                .font(.system(size: 28))
                            
                            Text(stepTitle)
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(Color("TextPrimary"))
                        }
                        
                        stepContent
                    }
                    .padding(.horizontal, 24)
                    
                    // Navigation buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            withAnimation {
                                handleNext()
                            }
                        }) {
                            HStack {
                                Text("Далее")
                                    .font(.system(size: 18, weight: .semibold))
                                
                                Image(systemName: "arrow.right")
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(canProceed ? Color("AccentColor") : Color.gray.opacity(0.3))
                            .foregroundColor(.white)
                            .cornerRadius(16)
                            .shadow(color: canProceed ? Color("AccentColor").opacity(0.4) : Color.clear, radius: 12, x: 0, y: 4)
                        }
                        .disabled(!canProceed)
                        
                        if currentStep > 1 {
                            Button(action: {
                                withAnimation {
                                    currentStep -= 1
                                }
                            }) {
                                Text("← Вернуться на шаг назад")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color("TextSecondary"))
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
        }
    }
    
    // MARK: - Results Screen
    
    private var resultsScreen: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Ваша норма на день")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color("TextPrimary"))
                    .padding(.top, 24)
                
                if let macros = calculatedMacros {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        MacroCard(icon: "🔥", title: "Калории", value: "\(macros.calories)", unit: "ккал")
                        MacroCard(icon: "🥚", title: "Белки", value: String(format: "%.0f", macros.protein), unit: "г")
                        MacroCard(icon: "🥥", title: "Жиры", value: String(format: "%.0f", macros.fat), unit: "г")
                        MacroCard(icon: "🍚", title: "Углеводы", value: String(format: "%.0f", macros.carbs), unit: "г")
                    }
                    .padding(.horizontal, 24)
                }
                
                VStack(spacing: 12) {
                    Button(action: {
                        saveQuestionnaire()
                    }) {
                        HStack {
                            Text("Продолжить")
                                .font(.system(size: 18, weight: .semibold))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 18))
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
                            resetQuestionnaire()
                        }
                    }) {
                        HStack {
                            Text("Пройти заново")
                                .font(.system(size: 16, weight: .medium))
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 16))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .foregroundColor(Color("TextPrimary"))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1.5)
                        )
                        .cornerRadius(16)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
    
    // MARK: - Step Content
    
    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case 1:
            genderSelection
        case 2:
            ageInput
        case 3:
            weightInput
        case 4:
            heightInput
        case 5:
            activitySelection
        case 6:
            goalSelection
        default:
            EmptyView()
        }
    }
    
    private var genderSelection: some View {
        VStack(spacing: 12) {
            Button(action: { gender = "male" }) {
                HStack {
                    Text("👨")
                        .font(.system(size: 32))
                    Text("Мужчина")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color("TextPrimary"))
                    Spacer()
                }
                .padding(20)
                .background(gender == "male" ? Color("AccentColor").opacity(0.15) : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(gender == "male" ? Color("AccentColor") : Color.gray.opacity(0.2), lineWidth: gender == "male" ? 2.5 : 1.5)
                )
                .cornerRadius(16)
                .shadow(color: gender == "male" ? Color("AccentColor").opacity(0.3) : Color.black.opacity(0.05), radius: gender == "male" ? 8 : 4, x: 0, y: 2)
            }
            
            Button(action: { gender = "female" }) {
                HStack {
                    Text("👩")
                        .font(.system(size: 32))
                    Text("Женщина")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color("TextPrimary"))
                    Spacer()
                }
                .padding(20)
                .background(gender == "female" ? Color("AccentColor").opacity(0.15) : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(gender == "female" ? Color("AccentColor") : Color.gray.opacity(0.2), lineWidth: gender == "female" ? 2.5 : 1.5)
                )
                .cornerRadius(16)
                .shadow(color: gender == "female" ? Color("AccentColor").opacity(0.3) : Color.black.opacity(0.05), radius: gender == "female" ? 8 : 4, x: 0, y: 2)
            }
        }
    }
    
    private var ageInput: some View {
        TextField("Например, 28", text: $age)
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
    }
    
    private var weightInput: some View {
        HStack {
            TextField("Например, 82", text: $weight)
                .keyboardType(.decimalPad)
                .font(.system(size: 18))
                .foregroundColor(Color("TextPrimary"))
            
            Text("КГ")
                .font(.system(size: 14))
                .foregroundColor(Color("TextSecondary"))
        }
        .padding(16)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
        )
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var heightInput: some View {
        HStack {
            TextField("Например, 180", text: $height)
                .keyboardType(.numberPad)
                .font(.system(size: 18))
                .foregroundColor(Color("TextPrimary"))
            
            Text("см")
                .font(.system(size: 14))
                .foregroundColor(Color("TextSecondary"))
        }
        .padding(16)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
        )
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var activitySelection: some View {
        VStack(spacing: 12) {
            Text("Это помогает учесть тренировочные нагрузки.")
                .font(.system(size: 14))
                .foregroundColor(Color("TextSecondary"))
                .padding(.bottom, 8)
            
            ActivityButton(icon: "🪑", title: "Сидячая работа", value: "sedentary", selection: $activity)
            ActivityButton(icon: "🚶", title: "1-2 тренировки в неделю", value: "light", selection: $activity)
            ActivityButton(icon: "🏃", title: "3-4 тренировки", value: "moderate", selection: $activity)
            ActivityButton(icon: "💪", title: "5+ тренировок", value: "active", selection: $activity)
            ActivityButton(icon: "🔥", title: "Спорт ежедневно", value: "very_active", selection: $activity)
        }
    }
    
    private var goalSelection: some View {
        VStack(spacing: 12) {
            GoalButton(icon: "📉", title: "Похудеть", value: "lose", selection: $goal)
            GoalButton(icon: "⚖️", title: "Поддерживать", value: "maintain", selection: $goal)
            GoalButton(icon: "📈", title: "Набрать", value: "gain", selection: $goal)
        }
    }
    
    // MARK: - Computed Properties
    
    private var progress: Double {
        guard currentStep > 0 else { return 0 }
        return Double(currentStep - 1) / 6.0
    }
    
    private var stepIcon: String {
        switch currentStep {
        case 1: return "👥"
        case 2: return "🎂"
        case 3: return "⚖️"
        case 4: return "📏"
        case 5: return "🏃"
        case 6: return "🎯"
        default: return ""
        }
    }
    
    private var stepTitle: String {
        switch currentStep {
        case 1: return "Выберите свой пол"
        case 2: return "Сколько тебе лет?"
        case 3: return "Сколько ты весишь?"
        case 4: return "Какой у тебя рост?"
        case 5: return "Какой у тебя уровень активности?"
        case 6: return "Какая цель по весу?"
        default: return ""
        }
    }
    
    private var canProceed: Bool {
        switch currentStep {
        case 1: return !gender.isEmpty
        case 2: return !age.isEmpty && Int(age) != nil
        case 3: return !weight.isEmpty && Double(weight) != nil
        case 4: return !height.isEmpty && Int(height) != nil
        case 5: return !activity.isEmpty
        case 6: return !goal.isEmpty
        default: return false
        }
    }
    
    // MARK: - Actions
    
    private func handleNext() {
        if currentStep < 6 {
            currentStep += 1
        } else if currentStep == 6 {
            calculateMacros()
            currentStep = 7
        }
    }
    
    private func calculateMacros() {
        guard let ageNum = Int(age),
              let weightNum = Double(weight),
              let heightNum = Double(height) else { return }
        
        // Формула Миффлина-Сан Жеора
        let bmr: Double
        if gender == "male" {
            bmr = 10 * weightNum + 6.25 * heightNum - 5 * Double(ageNum) + 5
        } else {
            bmr = 10 * weightNum + 6.25 * heightNum - 5 * Double(ageNum) - 161
        }
        
        // Коэффициент активности
        let activityMultipliers: [String: Double] = [
            "sedentary": 1.2,
            "light": 1.375,
            "moderate": 1.55,
            "active": 1.725,
            "very_active": 1.9
        ]
        
        let multiplier = activityMultipliers[activity] ?? 1.55
        var totalCalories = bmr * multiplier
        
        // Корректировка по цели
        let goalMultipliers: [String: Double] = [
            "lose": 0.85,
            "maintain": 1.0,
            "gain": 1.15
        ]
        
        let goalMultiplier = goalMultipliers[goal] ?? 1.0
        totalCalories = totalCalories * goalMultiplier
        
        // Макроэлементы
        let proteinGrams = weightNum * 2.2
        let proteinCalories = proteinGrams * 4
        
        let fatCalories = totalCalories * 0.25
        let fatGrams = fatCalories / 9
        
        let carbsCalories = totalCalories - proteinCalories - fatCalories
        let carbsGrams = carbsCalories / 4
        
        calculatedMacros = CalculatedMacros(
            calories: Int(totalCalories),
            protein: proteinGrams,
            fat: fatGrams,
            carbs: carbsGrams
        )
    }
    
    private func saveQuestionnaire() {
        // Пока сохраняем только локально, без вызова API
        // Сохранение на бэкенд сделаем позже
        appState.setQuestionnaireFilled(true)
        
        // Сохраняем макроэлементы в UserDefaults для локального использования
        if let macros = calculatedMacros {
            let userDefaults = UserDefaults.standard
            userDefaults.set(macros.calories, forKey: "userCalories")
            userDefaults.set(macros.protein, forKey: "userProtein")
            userDefaults.set(macros.fat, forKey: "userFat")
            userDefaults.set(macros.carbs, forKey: "userCarbs")
        }
    }
    
    private func resetQuestionnaire() {
        // Сбрасываем все поля анкеты
        currentStep = 1
        gender = ""
        age = ""
        weight = ""
        height = ""
        activity = ""
        goal = ""
        calculatedMacros = nil
    }
}

// MARK: - Helper Views

struct MacroCard: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(icon)
                    .font(.system(size: 24))
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color("TextSecondary"))
            }
            
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color("TextPrimary"))
                Text(unit)
                    .font(.system(size: 14))
                    .foregroundColor(Color("TextSecondary"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.white, Color.white.opacity(0.95)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.gray.opacity(0.1), Color.gray.opacity(0.05)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

struct ActivityButton: View {
    let icon: String
    let title: String
    let value: String
    @Binding var selection: String
    
    var body: some View {
        Button(action: { selection = value }) {
            HStack {
                Text(icon)
                    .font(.system(size: 28))
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color("TextPrimary"))
                Spacer()
            }
            .padding(18)
            .background(selection == value ? Color("AccentColor").opacity(0.15) : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(selection == value ? Color("AccentColor") : Color.gray.opacity(0.2), lineWidth: selection == value ? 2.5 : 1.5)
            )
            .cornerRadius(16)
            .shadow(color: selection == value ? Color("AccentColor").opacity(0.3) : Color.black.opacity(0.05), radius: selection == value ? 8 : 4, x: 0, y: 2)
        }
    }
}

struct GoalButton: View {
    let icon: String
    let title: String
    let value: String
    @Binding var selection: String
    
    var body: some View {
        Button(action: { selection = value }) {
            HStack {
                Text(icon)
                    .font(.system(size: 28))
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color("TextPrimary"))
                Spacer()
            }
            .padding(18)
            .background(selection == value ? Color("AccentColor").opacity(0.15) : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(selection == value ? Color("AccentColor") : Color.gray.opacity(0.2), lineWidth: selection == value ? 2.5 : 1.5)
            )
            .cornerRadius(16)
            .shadow(color: selection == value ? Color("AccentColor").opacity(0.3) : Color.black.opacity(0.05), radius: selection == value ? 8 : 4, x: 0, y: 2)
        }
    }
}

