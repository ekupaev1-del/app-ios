//
//  AppState.swift
//  NutritionApp
//
//  Created on 2024
//

import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var userId: Int?
    @Published var isQuestionnaireFilled: Bool = false
    @Published var user: User?
    
    private let userDefaults = UserDefaults.standard
    private let userIdKey = "userId"
    private let questionnaireFilledKey = "isQuestionnaireFilled"
    
    init() {
        loadUserData()
    }
    
    func loadUserData() {
        if let savedUserId = userDefaults.object(forKey: userIdKey) as? Int {
            self.userId = savedUserId
            self.isQuestionnaireFilled = userDefaults.bool(forKey: questionnaireFilledKey)
            
            // Загружаем данные пользователя
            Task {
                await loadUser()
            }
        }
    }
    
    func setUserId(_ id: Int) {
        self.userId = id
        userDefaults.set(id, forKey: userIdKey)
    }
    
    func setQuestionnaireFilled(_ filled: Bool) {
        self.isQuestionnaireFilled = filled
        userDefaults.set(filled, forKey: questionnaireFilledKey)
    }
    
    func loadUser() async {
        guard let userId = userId else { return }
        
        let result = await APIService.shared.getUserData(userId: userId)
        if case .success(let user) = result {
            await MainActor.run {
                self.user = user
            }
        }
    }
    
    func logout() {
        userId = nil
        isQuestionnaireFilled = false
        user = nil
        userDefaults.removeObject(forKey: userIdKey)
        userDefaults.removeObject(forKey: questionnaireFilledKey)
    }
}

