//
//  Logic.cpp
//  iosTutorial
//
//  Created by Bartłomiej Kuś on 29/12/2025.
//

#include "Logic.hpp"

int AppLogic::getTotalRemainingTime() const {
    int total = 0;
    for (const auto& task : tasks){
        if(!task.isCompleted) total += task.estimatedTime;
    }
    return total;
}
