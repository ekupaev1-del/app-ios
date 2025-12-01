//
//  SupabaseConfig.swift
//  NutritionApp
//
//  Created on 2024
//

import Foundation

struct SupabaseConfig {
    // TODO: Замените на реальные значения из .env файла бота
    // Найти можно в bot/.env:
    // SUPABASE_URL=...
    // SUPABASE_SERVICE_ROLE_KEY=...
    static let url = "YOUR_SUPABASE_URL_HERE"
    static let anonKey = "YOUR_SUPABASE_ANON_KEY_HERE"
    static let serviceRoleKey = "YOUR_SUPABASE_SERVICE_ROLE_KEY_HERE"
}

