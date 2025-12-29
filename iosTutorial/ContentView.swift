//
//  ContentView.swift
//  iosTutorial
//
//  Created by Bartłomiej Kuś on 29/12/2025.
//

import SwiftUI
import CppLogic // To jest nazwa modułu z Twojego pliku module.modulemap
import Combine


// 1. Czysty model Swiftowy - to rozwiązuje problem Identifiable i rekurencji
struct TaskModel: Identifiable {
    let id: Int32       // Używamy unikalnej nazwy lub po prostu pola z modelu
    let title: String
    let isCompleted: Bool
    let estimatedTime: Int32
}

class TaskViewModel: ObservableObject {
    @Published var tasks: [TaskModel] = []
    @Published var totalRemainingTime: Int32 = 0;
    
    // Ważne: Trzymamy jedną instancję silnika, aby zachować stan
    private var engine = AppLogic()

    func refreshTasks() {
        let cppTasks = engine.getTasks()
        self.tasks = cppTasks.map { cppTask in
            TaskModel(
                id: cppTask.id,
                title: String(cppTask.title),
                isCompleted: cppTask.isCompleted,
                estimatedTime: cppTask.estimatedTime
            )
        }
        // Aktualizujemy sumę czasu z silnika C++
        self.totalRemainingTime = engine.getTotalRemainingTime()
    }

    func toggleTaskStatus(id: Int32) {
        engine.toggleTask(id)
        refreshTasks() // To automatycznie przeliczy sumę czasu
    }
}

struct ContentView: View {
    @StateObject private var viewModel = TaskViewModel()

    // Pola do wpisywania nowych danych
    @State private var newTaskTitle: String = ""
    @State private var newTaskTime: String = ""
    
    //Timer
    @State private var remainingSeconds: Int = 0
    @State private var timer: Timer?
    @State private var isTimerRunning: Bool = false
    func startTimer(minutes: Int) {
        if(isTimerRunning) {remainingSeconds = minutes * 60}
        timer?.invalidate()

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingSeconds > 0 {
                remainingSeconds -= 1
            } else {
                timer?.invalidate()
                timer = nil
            }
        }
        isTimerRunning = true
    }
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        isTimerRunning = false
    }
    func resetTimer(_remainingTime: Int) {
        stopTimer()
        remainingSeconds = _remainingTime*60
        isTimerRunning = false
    }
    func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
    
    var body: some View {
        NavigationView {
            VStack{
                List(viewModel.tasks) { task in
                    HStack {
                        // Przycisk zmieniający stan
                        Button(action: {
                            viewModel.toggleTaskStatus(id: task.id)
                        }) {
                            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(task.isCompleted ? .green : .gray)
                                .font(.system(size: 24))
                        }
                        .buttonStyle(PlainButtonStyle()) // Aby cały wiersz nie był klikalny jako jeden przycisk
                        
                        VStack(alignment: .leading) {
                            Text(task.title)
                                .font(.headline)
                                .strikethrough(task.isCompleted) // Przekreślenie jeśli gotowe
                                .foregroundColor(task.isCompleted ? .gray : .black)
                            HStack{
                                Text("ID: \(task.id)")
                                    .font(.caption).foregroundColor(task.isCompleted ? .gray : .black)
                                Text("Time (Estimated): \(task.estimatedTime) min")
                                    .font(.caption).foregroundColor(task.isCompleted ? .gray : .black)
                            }
                            
                        }
                    }
                }
                
                //Divider()
                
                .padding(10)
                
                HStack(spacing: 20) {
                    Image(systemName: "clock.badge.checkmark")
                        .foregroundColor(.orange)
                    
                    //Text("Estimated time to do remaining tasks:")
                    //    .font(.subheadline)
                    //    .foregroundColor(.secondary)
                    
                    Text("\(viewModel.totalRemainingTime) min")
                        .font(.headline)
                        .foregroundColor(.orange)
                    Divider().fixedSize()
                    
                    VStack(){
                        HStack{
                            
                            if isTimerRunning {
                                Button("Stop") {
                                    stopTimer()
                                }
                            } else {
                                Button("Start") {
                                    startTimer(minutes: Int(viewModel.totalRemainingTime))
                                }
                            }
                            
                            Button("Reset") {
                                resetTimer(_remainingTime: Int(viewModel.totalRemainingTime))
                            }
                            .foregroundColor(.red)
                            
                        }
                        Text(formatTime(remainingSeconds))
                            .font(.headline)
                    }
                    

                    //Spacer() // Pcha zawartość do lewej
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(15)
                //.padding()
            }
            
            .navigationTitle("Smart To-Do")
            .onAppear {
                viewModel.refreshTasks()
                resetTimer(_remainingTime: Int(viewModel.totalRemainingTime))
                
            }
        }
    }
}
#Preview {
    ContentView()
}
