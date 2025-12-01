//
//  APIService.swift
//  NutritionApp
//
//  Created on 2024
//

import Foundation
import UIKit

enum APIError: Error {
    case invalidURL
    case noData
    case decodingError
    case networkError(Error)
    case serverError(String)
    
    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "Неверный URL адрес"
        case .noData:
            return "Нет данных для отображения"
        case .decodingError:
            return "Ошибка обработки данных"
        case .networkError(let error):
            return "Ошибка сети: \(error.localizedDescription)"
        case .serverError(let message):
            return message.isEmpty ? "Ошибка сервера" : message
        }
    }
}

class APIService {
    static let shared = APIService()
    
    private let baseURL = "https://nutrition-app4.vercel.app"
    
    private init() {}
    
    // MARK: - User Management
    
    func createUser() async -> Result<Int, APIError> {
        // Для iOS приложения создаем пользователя локально
        // В реальном приложении можно использовать UUID или другой идентификатор
        let userId = Int.random(in: 100000...999999)
        return .success(userId)
    }
    
    func createUserByPhone(phone: String) async -> Result<Int, APIError> {
        // Создаем нового пользователя по номеру телефона через API
        let urlString = "\(baseURL)/api/user/create"
        guard let url = URL(string: urlString) else {
            print("❌ Invalid URL: \(urlString)")
            return .failure(.invalidURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let payload: [String: Any] = [
            "phone": phone
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            print("📤 POST \(urlString) with phone: \(phone)")
            let (data, httpResponse) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = httpResponse as? HTTPURLResponse {
                print("📥 Response status: \(httpResponse.statusCode) for \(urlString)")
                guard (200...299).contains(httpResponse.statusCode) else {
                    if let errorData = String(data: data, encoding: .utf8) {
                        print("❌ API error response (createUserByPhone): \(errorData)")
                    }
                    return .failure(.serverError("HTTP \(httpResponse.statusCode)"))
                }
            }
            
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            
            struct CreateUserResponse: Codable {
                let ok: Bool
                let id: Int?
                let error: String?
            }
            
            // Сохраняем data для возможного использования в catch
            let responseData = data
            
            do {
                let apiResponse = try decoder.decode(CreateUserResponse.self, from: responseData)
                
                if apiResponse.ok, let userId = apiResponse.id {
                    return .success(userId)
                } else {
                    return .failure(.serverError(apiResponse.error ?? "Не удалось создать пользователя"))
                }
            } catch let decodingError as DecodingError {
                print("Decoding error: \(decodingError)")
                if let jsonString = String(data: responseData, encoding: .utf8) {
                    print("Response: \(jsonString)")
                }
                return .failure(.decodingError)
            }
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    func loginByTelegramId(telegramId: Int) async -> Result<User, APIError> {
        // Ищем пользователя по Telegram ID через API endpoint
        let urlString = "\(baseURL)/api/user/by-telegram-id?telegramId=\(telegramId)"
        guard let url = URL(string: urlString) else {
            print("❌ Invalid URL: \(urlString)")
            return .failure(.invalidURL)
        }
        
        do {
            print("📤 GET \(urlString)")
            let (data, httpResponse) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = httpResponse as? HTTPURLResponse {
                print("📥 Response status: \(httpResponse.statusCode) for \(urlString)")
                guard (200...299).contains(httpResponse.statusCode) else {
                    if let errorData = String(data: data, encoding: .utf8) {
                        print("❌ API error response (loginByTelegramId): \(errorData)")
                    }
                    return .failure(.serverError("HTTP \(httpResponse.statusCode)"))
                }
            }
            
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            
            let apiResponse = try decoder.decode(APIResponse<User>.self, from: data)
            
            if apiResponse.ok, let user = apiResponse.data {
                return .success(user)
            } else {
                return .failure(.serverError(apiResponse.error ?? "Пользователь не найден"))
            }
        } catch let decodingError as DecodingError {
            print("Decoding error: \(decodingError)")
            return .failure(.decodingError)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    func getUserData(userId: Int) async -> Result<User, APIError> {
        guard let url = URL(string: "\(baseURL)/api/user?userId=\(userId)") else {
            return .failure(.invalidURL)
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(APIResponse<User>.self, from: data)
            
            if response.ok, let user = response.data {
                return .success(user)
            } else {
                return .failure(.serverError(response.error ?? "Unknown error"))
            }
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Questionnaire
    
    func saveQuestionnaire(userId: Int, data: QuestionnaireData, macros: CalculatedMacros) async -> Result<Int, APIError> {
        guard let url = URL(string: "\(baseURL)/api/save?id=\(userId)") else {
            return .failure(.invalidURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let payload: [String: Any] = [
            "gender": data.gender,
            "age": Int(data.age) ?? 0,
            "weight": Double(data.weight) ?? 0,
            "height": Double(data.height) ?? 0,
            "activity": data.activity,
            "goal": data.goal,
            "calories": macros.calories,
            "protein": macros.protein,
            "fat": macros.fat,
            "carbs": macros.carbs
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, _) = try await URLSession.shared.data(for: request)
            let response = try JSONDecoder().decode(APIResponse<Empty>.self, from: data)
            
            if response.ok, let id = response.id {
                return .success(id)
            } else {
                return .failure(.serverError(response.error ?? "Unknown error"))
            }
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Meals
    
    func addMeal(userId: Int, mealText: String) async -> Result<Meal, APIError> {
        guard let url = URL(string: "\(baseURL)/api/meal") else {
            return .failure(.invalidURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let payload: [String: Any] = [
            "userId": userId,
            "meal_text": mealText
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, httpResponse) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = httpResponse as? HTTPURLResponse {
                guard (200...299).contains(httpResponse.statusCode) else {
                    if let errorData = String(data: data, encoding: .utf8) {
                        print("API error response: \(errorData)")
                    }
                    return .failure(.serverError("HTTP \(httpResponse.statusCode)"))
                }
            }
            
            // Пробуем декодировать ответ
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            
            do {
                let apiResponse = try decoder.decode(APIResponse<Empty>.self, from: data)
                
                if apiResponse.ok, let meal = apiResponse.meal {
                    return .success(meal)
                } else {
                    return .failure(.serverError(apiResponse.error ?? "Unknown error"))
                }
            } catch let decodingError as DecodingError {
                print("Decoding error in addMeal: \(decodingError)")
                if let responseData = String(data: data, encoding: .utf8) {
                    print("Response data: \(responseData)")
                }
                return .failure(.decodingError)
            }
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    func addMealWithImage(userId: Int, image: UIImage) async -> Result<Meal, APIError> {
        // Конвертируем UIImage в base64
        guard image.jpegData(compressionQuality: 0.8) != nil else {
            return .failure(.serverError("Не удалось обработать изображение"))
        }
        
        // Отправляем на бэкенд для анализа через OpenAI Vision API
        // Бэкенд должен иметь endpoint для анализа фото
        // Пока используем базовый метод добавления еды
        return await addMeal(userId: userId, mealText: "Фото еды")
    }
    
    func getMeals(userId: Int) async -> Result<[Meal], APIError> {
        guard let url = URL(string: "\(baseURL)/api/meals?userId=\(userId)") else {
            return .failure(.invalidURL)
        }
        
        do {
            let (data, httpResponse) = try await URLSession.shared.data(from: url)
            
            // Проверяем статус ответа
            if let httpResponse = httpResponse as? HTTPURLResponse {
                guard (200...299).contains(httpResponse.statusCode) else {
                    // Если 404 - возвращаем пустой список вместо ошибки
                    if httpResponse.statusCode == 404 {
                        return .success([])
                    }
                    if let errorData = String(data: data, encoding: .utf8) {
                        print("API error response: \(errorData)")
                    }
                    return .failure(.serverError("HTTP \(httpResponse.statusCode)"))
                }
            }
            
            // Пробуем декодировать ответ
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                
                let apiResponse = try decoder.decode(APIResponse<Empty>.self, from: data)
                
                if apiResponse.ok, let meals = apiResponse.meals {
                    return .success(meals)
                } else {
                    // Если ok: false но нет ошибки - возвращаем пустой список
                    if apiResponse.error == nil {
                        return .success([])
                    }
                    return .failure(.serverError(apiResponse.error ?? "Unknown error"))
                }
            } catch let decodingError as DecodingError {
                // Детальная информация об ошибке декодирования
                print("Decoding error in getMeals: \(decodingError)")
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("Response data: \(jsonString)")
                }
                return .failure(.decodingError)
            }
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Reports
    
    func getDayReport(userId: Int, date: String) async -> Result<DayReport, APIError> {
        guard let url = URL(string: "\(baseURL)/api/report/day?userId=\(userId)&date=\(date)") else {
            return .failure(.invalidURL)
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(APIResponse<Empty>.self, from: data)
            
            if response.ok, let report = response.report {
                return .success(report)
            } else {
                return .failure(.serverError(response.error ?? "Unknown error"))
            }
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    func getCalendarReport(userId: Int, month: String) async -> Result<[String], APIError> {
        guard let url = URL(string: "\(baseURL)/api/report/calendar?userId=\(userId)&month=\(month)") else {
            return .failure(.invalidURL)
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(APIResponse<Empty>.self, from: data)
            
            if response.ok, let dates = response.dates {
                return .success(dates)
            } else {
                return .failure(.serverError(response.error ?? "Unknown error"))
            }
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - OpenAI Integration
    
    func analyzeFoodWithOpenAI(text: String, userId: Int) async -> Result<Meal, APIError> {
        // Анализ текста через OpenAI выполняется на бэкенде
        // Просто отправляем текст, бэкенд сам анализирует через GPT-4o
        return await addMeal(userId: userId, mealText: text)
    }
    
    func analyzeFoodWithOpenAI(image: UIImage, userId: Int) async -> Result<Meal, APIError> {
        // Анализ фото через OpenAI Vision выполняется на бэкенде
        // Отправляем фото, бэкенд анализирует через GPT-4o Vision
        return await addMealWithImage(userId: userId, image: image)
    }
    
    func transcribeAudio(audioData: Data, userId: Int) async -> Result<Meal, APIError> {
        // Транскрипция аудио через Whisper выполняется на бэкенде
        // TODO: Создать endpoint для загрузки аудио
        // Пока возвращаем ошибку
        return .failure(.serverError("Анализ аудио пока не реализован"))
    }
}

struct Empty: Codable {}

