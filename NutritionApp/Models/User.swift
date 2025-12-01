//
//  User.swift
//  NutritionApp
//
//  Created on 2024
//

import Foundation

struct User: Codable, Identifiable {
    let id: Int
    var telegram_id: Int?
    var gender: String?
    var age: Int?
    var weight: Double?
    var height: Double?
    var activity: String?
    var goal: String?
    var calories: Int?
    var protein: Double?
    var fat: Double?
    var carbs: Double?
    var created_at: String?
}

struct Meal: Codable, Identifiable {
    let id: Int
    var user_id: Int
    var meal_text: String?
    var meal_image: String?
    var calories: Double?
    var protein: Double?
    var fat: Double?
    var carbs: Double?
    var created_at: String?
    
    // Для обратной совместимости с ChatView
    var createdAt: String {
        return created_at ?? ""
    }
}

struct QuestionnaireData: Codable {
    var gender: String
    var age: String
    var weight: String
    var height: String
    var activity: String
    var goal: String
}

struct CalculatedMacros: Codable {
    var calories: Int
    var protein: Double
    var fat: Double
    var carbs: Double
}

struct DayReport: Codable {
    var date: String
    var totals: MealTotals
    var dailyNorm: Int
    var percentage: Double
    var meals: [Meal]
    var mealsCount: Int
}

struct MealTotals: Codable {
    var calories: Double
    var protein: Double
    var fat: Double
    var carbs: Double
}

struct APIResponse<T: Codable>: Codable {
    var ok: Bool
    var data: T?
    var error: String?
    var id: Int?
    var meal: Meal?
    var meals: [Meal]?
    var report: DayReport?
    var dates: [String]?
}

