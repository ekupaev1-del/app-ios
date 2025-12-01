//
//  ReportView.swift
//  NutritionApp
//
//  Created on 2024
//

import SwiftUI

struct ReportView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentMonth = Date()
    @State private var datesWithData: [String] = []
    @State private var selectedDate: String?
    @State private var dayReport: DayReport?
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                if let date = selectedDate, let report = dayReport {
                    dayReportView(date: date, report: report)
                } else {
                    calendarView
                }
            }
            .navigationTitle("Отчеты")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadCalendar()
            }
        }
    }
    
    // MARK: - Calendar View
    
    private var calendarView: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Month navigation
                HStack {
                    Button(action: { changeMonth(-1) }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color("AccentColor"))
                    }
                    
                    Spacer()
                    
                    Text(currentMonth.formatted(.dateTime.month(.wide).year()))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color("TextPrimary"))
                    
                    Spacer()
                    
                    Button(action: { changeMonth(1) }) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color("AccentColor"))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                
                // Calendar grid
                VStack(spacing: 8) {
                    // Weekday headers
                    HStack(spacing: 0) {
                        ForEach(["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"], id: \.self) { day in
                            Text(day)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color("TextSecondary"))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Calendar days
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                        ForEach(calendarDays, id: \.self) { day in
                            if let dayNum = day {
                                CalendarDayButton(
                                    day: dayNum,
                                    hasData: datesWithData.contains(getDateKey(day: dayNum)),
                                    isToday: isToday(day: dayNum),
                                    action: {
                                        loadDayReport(day: dayNum)
                                    }
                                )
                            } else {
                                Color.clear
                                    .frame(height: 44)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }
                
                if isLoading {
                    ProgressView()
                        .padding()
                }
            }
        }
    }
    
    // MARK: - Day Report View
    
    private func dayReportView(date: String, report: DayReport) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                HStack {
                    Button(action: {
                        selectedDate = nil
                        dayReport = nil
                        loadCalendar()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color("AccentColor"))
                    }
                    
                    Spacer()
                    
                    Text(formatDate(date))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color("TextPrimary"))
                    
                    Spacer()
                    
                    Button(action: {
                        loadDayReport(dateString: date)
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 18))
                            .foregroundColor(Color("AccentColor"))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                
                // Totals
                VStack(alignment: .leading, spacing: 12) {
                    Text("Итого за день:")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color("TextPrimary"))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("🔥")
                            Text("\(Int(report.totals.calories)) / \(report.dailyNorm) ккал")
                            Spacer()
                            Text("\(Int(report.percentage))%")
                                .foregroundColor(Color("AccentColor"))
                        }
                        .font(.system(size: 16, weight: .medium))
                        
                        Divider()
                        
                        HStack {
                            Text("🔥")
                            Text("\(Int(report.totals.calories)) ккал")
                        }
                        .font(.system(size: 14))
                        .foregroundColor(Color("TextSecondary"))
                        
                        HStack {
                            Text("🥚")
                            Text("\(String(format: "%.1f", report.totals.protein)) г белков")
                        }
                        .font(.system(size: 14))
                        .foregroundColor(Color("TextSecondary"))
                        
                        HStack {
                            Text("🥥")
                            Text("\(String(format: "%.1f", report.totals.fat)) г жиров")
                        }
                        .font(.system(size: 14))
                        .foregroundColor(Color("TextSecondary"))
                        
                        HStack {
                            Text("🍚")
                            Text("\(String(format: "%.1f", report.totals.carbs)) г углеводов")
                        }
                        .font(.system(size: 14))
                        .foregroundColor(Color("TextSecondary"))
                    }
                }
                .padding()
                .background(Color("AccentColor").opacity(0.1))
                .cornerRadius(16)
                .padding(.horizontal, 24)
                
                // Meals list
                VStack(alignment: .leading, spacing: 16) {
                    Text("Приемы пищи:")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color("TextPrimary"))
                        .padding(.horizontal, 24)
                    
                    if report.meals.isEmpty {
                        Text("Нет записей за этот день")
                            .font(.system(size: 14))
                            .foregroundColor(Color("TextSecondary"))
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        ForEach(report.meals) { meal in
                            MealReportCard(meal: meal)
                                .padding(.horizontal, 24)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Views
    
    struct CalendarDayButton: View {
        let day: Int
        let hasData: Bool
        let isToday: Bool
        let action: () -> Void
        
        var body: some View {
            Button(action: action) {
                Text("\(day)")
                    .font(.system(size: 16, weight: hasData ? .semibold : .regular))
                    .foregroundColor(hasData ? .white : Color("TextPrimary"))
                    .frame(width: 44, height: 44)
                    .background(hasData ? Color("AccentColor") : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isToday ? Color("AccentColor") : Color.clear, lineWidth: 2)
                    )
                    .cornerRadius(8)
            }
        }
    }
    
    struct MealReportCard: View {
        let meal: Meal
        
        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(meal.meal_text ?? "Без названия")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color("TextPrimary"))
                    
                    Spacer()
                    
                    if let createdAt = meal.created_at {
                        Text(formatTime(createdAt))
                            .font(.system(size: 12))
                            .foregroundColor(Color("TextSecondary"))
                    }
                }
                
                HStack(spacing: 16) {
                    if let calories = meal.calories {
                        Label("\(Int(calories))", systemImage: "flame.fill")
                            .font(.system(size: 14))
                            .foregroundColor(Color("TextSecondary"))
                    }
                    
                    if let protein = meal.protein {
                        Label(String(format: "%.1f", protein), systemImage: "leaf.fill")
                            .font(.system(size: 14))
                            .foregroundColor(Color("TextSecondary"))
                    }
                    
                    if let fat = meal.fat {
                        Label(String(format: "%.1f", fat), systemImage: "drop.fill")
                            .font(.system(size: 14))
                            .foregroundColor(Color("TextSecondary"))
                    }
                    
                    if let carbs = meal.carbs {
                        Label(String(format: "%.1f", carbs), systemImage: "circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(Color("TextSecondary"))
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
        
        private func formatTime(_ dateString: String) -> String {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            
            if let date = formatter.date(from: dateString) {
                let timeFormatter = DateFormatter()
                timeFormatter.timeStyle = .short
                return timeFormatter.string(from: date)
            }
            
            return ""
        }
    }
    
    // MARK: - Helper Functions
    
    private var calendarDays: [Int?] {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: currentMonth)
        let month = calendar.component(.month, from: currentMonth)
        
        let firstDay = calendar.date(from: DateComponents(year: year, month: month, day: 1))!
        let firstWeekday = calendar.component(.weekday, from: firstDay)
        let daysInMonth = calendar.range(of: .day, in: .month, for: firstDay)!.count
        
        var days: [Int?] = []
        
        // Add empty cells for days before the first day of the month
        let startOffset = (firstWeekday + 5) % 7 // Adjust for Monday as first day
        for _ in 0..<startOffset {
            days.append(nil)
        }
        
        // Add days of the month
        for day in 1...daysInMonth {
            days.append(day)
        }
        
        return days
    }
    
    private func getDateKey(day: Int) -> String {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: currentMonth)
        let month = calendar.component(.month, from: currentMonth)
        
        return String(format: "%04d-%02d-%02d", year, month, day)
    }
    
    private func isToday(day: Int) -> Bool {
        let today = Date()
        let calendar = Calendar.current
        let todayYear = calendar.component(.year, from: today)
        let todayMonth = calendar.component(.month, from: today)
        let todayDay = calendar.component(.day, from: today)
        
        let monthYear = calendar.component(.year, from: currentMonth)
        let monthMonth = calendar.component(.month, from: currentMonth)
        
        return todayYear == monthYear && todayMonth == monthMonth && todayDay == day
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "d MMMM yyyy"
            displayFormatter.locale = Locale(identifier: "ru_RU")
            return displayFormatter.string(from: date)
        }
        
        return dateString
    }
    
    private func changeMonth(_ delta: Int) {
        let calendar = Calendar.current
        if let newMonth = calendar.date(byAdding: .month, value: delta, to: currentMonth) {
            currentMonth = newMonth
            loadCalendar()
        }
    }
    
    private func loadDayReport(day: Int) {
        let dateKey = getDateKey(day: day)
        loadDayReport(dateString: dateKey)
    }
    
    private func loadDayReport(dateString: String) {
        guard let userId = appState.userId else { return }
        
        isLoading = true
        selectedDate = dateString
        
        Task {
            let result = await APIService.shared.getDayReport(userId: userId, date: dateString)
            
            await MainActor.run {
                isLoading = false
                
                switch result {
                case .success(let report):
                    dayReport = report
                case .failure(let error):
                    errorMessage = "Ошибка загрузки: \(error.localizedDescription)"
                }
            }
        }
    }
    
    private func loadCalendar() {
        guard let userId = appState.userId else { return }
        
        let calendar = Calendar.current
        let year = calendar.component(.year, from: currentMonth)
        let month = calendar.component(.month, from: currentMonth)
        let monthString = String(format: "%04d-%02d", year, month)
        
        Task {
            let result = await APIService.shared.getCalendarReport(userId: userId, month: monthString)
            
            await MainActor.run {
                switch result {
                case .success(let dates):
                    datesWithData = dates
                case .failure(let error):
                    errorMessage = "Ошибка загрузки календаря: \(error.localizedDescription)"
                }
            }
        }
    }
}

