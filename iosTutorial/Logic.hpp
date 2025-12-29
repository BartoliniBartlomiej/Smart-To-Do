//
//  Logic.hpp
//  iosTutorial
//
//  Created by Bartłomiej Kuś on 29/12/2025.
//

// Logic.hpp
// Logic.hpp
#ifndef Logic_hpp
#define Logic_hpp

#include <string>
#include <vector>
#include <algorithm> // Dla std::find_if

struct UserTask {
    int id;
    std::string title;
    bool isCompleted;
    int estimatedTime;
};


class AppLogic {
private:
    std::vector<UserTask> tasks; // Tu przechowujemy stan

public:
    AppLogic() {
        // Inicjalizacja przykładowymi danymi
        tasks = {
            {1, "Nauczyć się podstaw C++", true, 5},
            {2, "Skonfigurować Bridge w Xcode", true, 10},
            {3, "Przesłać wektor do SwiftUI", true,20},
            {4, "Obsłużyć interakcję Swift -> C++", false, 15}
        };
    }

    // Zwracamy aktualną listę
    std::vector<UserTask> getTasks() const {
        return tasks;
    }

    // Metoda do modyfikacji danych
    void toggleTask(int id) {
        for (auto& task : tasks) {
            if (task.id == id) {
                task.isCompleted = !task.isCompleted;
                break;
            }
        }
    }
    
    void addTask(std::string title, int time) {
        int newId = tasks.empty() ? 1 : tasks.back().id + 1;
        tasks.push_back({newId, title, false, time});
    }
    int getTotalRemainingTime() const;
};

#endif
