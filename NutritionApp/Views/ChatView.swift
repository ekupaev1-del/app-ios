//
//  ChatView.swift
//  NutritionApp
//
//  Created on 2024
//

import SwiftUI
import PhotosUI

struct ChatView: View {
    @EnvironmentObject var appState: AppState
    @State private var messageText = ""
    @State private var meals: [Meal] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var showCamera = false
    @State private var isRecording = false
    @State private var showActionSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Messages list
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            if meals.isEmpty {
                                VStack(spacing: 16) {
                                    Text("💬")
                                        .font(.system(size: 60))
                                    Text("Отправьте фото, текст или аудио\nтого, что вы едите")
                                        .font(.system(size: 16))
                                        .foregroundColor(Color("TextSecondary"))
                                        .multilineTextAlignment(.center)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.top, 100)
                            } else {
                                ForEach(meals) { meal in
                                    MealCard(meal: meal)
                                }
                            }
                        }
                        .padding()
                    }
                    
                    // Input area
                    VStack(spacing: 0) {
                        if let error = errorMessage {
                            Text(error)
                                .font(.system(size: 12))
                                .foregroundColor(.red)
                                .padding(.horizontal)
                                .padding(.bottom, 8)
                        }
                        
                        HStack(spacing: 12) {
                            // Action buttons
                            Menu {
                                Button(action: { showImagePicker = true }) {
                                    Label("Выбрать фото", systemImage: "photo")
                                }
                                
                                Button(action: { showCamera = true }) {
                                    Label("Сделать фото", systemImage: "camera")
                                }
                                
                                Button(action: { startRecording() }) {
                                    Label(isRecording ? "Остановить запись" : "Записать аудио", systemImage: isRecording ? "stop.circle.fill" : "mic.fill")
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(Color("AccentColor"))
                            }
                            
                            // Text input
                            TextField("Опишите что вы едите...", text: $messageText)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .onSubmit {
                                    sendTextMessage()
                                }
                            
                            // Send button
                            Button(action: {
                                sendTextMessage()
                            }) {
                                Image(systemName: "arrow.up.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(messageText.isEmpty ? Color.gray : Color("AccentColor"))
                            }
                            .disabled(messageText.isEmpty || isLoading)
                        }
                        .padding()
                        .background(Color.white)
                    }
                }
            }
            .navigationTitle("Дневник питания")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $selectedImage, sourceType: .photoLibrary)
            }
            .sheet(isPresented: $showCamera) {
                ImagePicker(image: $selectedImage, sourceType: .camera)
            }
            .onChange(of: selectedImage) { newImage in
                if let image = newImage {
                    sendImageMessage(image: image)
                }
            }
            .onAppear {
                loadMeals()
            }
        }
    }
    
    private func sendTextMessage() {
        guard !messageText.isEmpty, let userId = appState.userId else { return }
        
        let textToSend = messageText
        messageText = ""
        isLoading = true
        errorMessage = nil
        
        Task {
            // Используем метод анализа через OpenAI
            let result = await APIService.shared.analyzeFoodWithOpenAI(text: textToSend, userId: userId)
            
            await MainActor.run {
                isLoading = false
                
                switch result {
                case .success(let meal):
                    meals.insert(meal, at: 0) // Добавляем в начало списка
                case .failure(let error):
                    errorMessage = "Ошибка: \(error.localizedDescription)"
                    messageText = textToSend // Возвращаем текст при ошибке
                }
            }
        }
    }
    
    private func sendImageMessage(image: UIImage) {
        guard let userId = appState.userId else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            // Используем метод анализа через OpenAI Vision
            let result = await APIService.shared.analyzeFoodWithOpenAI(image: image, userId: userId)
            
            await MainActor.run {
                isLoading = false
                selectedImage = nil
                
                switch result {
                case .success(let meal):
                    meals.insert(meal, at: 0) // Добавляем в начало списка
                case .failure(let error):
                    errorMessage = "Ошибка: \(error.localizedDescription)"
                }
            }
        }
    }
    
    private func startRecording() {
        // TODO: Implement audio recording
        isRecording.toggle()
    }
    
    private func loadMeals() {
        guard let userId = appState.userId else { return }
        
        Task {
            let result = await APIService.shared.getMeals(userId: userId)
            
            await MainActor.run {
                switch result {
                case .success(let loadedMeals):
                    // Сортируем по дате создания (новые сверху)
                    meals = loadedMeals.sorted { meal1, meal2 in
                        guard let createdAt1 = meal1.created_at,
                              let createdAt2 = meal2.created_at,
                              let date1 = parseDate(createdAt1),
                              let date2 = parseDate(createdAt2) else {
                            return false
                        }
                        return date1 > date2
                    }
                case .failure(let error):
                    // Если пользователь не найден (404) - просто показываем пустой список
                    if error.localizedDescription.contains("404") {
                        meals = []
                    } else {
                        errorMessage = "Ошибка загрузки: \(error.localizedDescription)"
                    }
                }
            }
        }
    }
    
    private func parseDate(_ dateString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: dateString)
    }
}

struct MealCard: View {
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

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var sourceType: UIImagePickerController.SourceType
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image
            }
            picker.dismiss(animated: true)
        }
    }
}

