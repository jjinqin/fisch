//
//  FocusActivityAttributes.swift
//  fisch
//
//  Created by Su-Yeon Lee on 7/7/26.
//

import ActivityKit
import Foundation

nonisolated struct FocusActivityAttributes: ActivityAttributes {
    public nonisolated struct ContentState: Codable, Hashable {
        var endDate: Date
        var pausedRemainingSeconds: TimeInterval?
        var isPaused: Bool
        var isCompleted: Bool
        var statusText: String
    }
    
    var petName: String
    var petImageName: String
    var totalDurationSeconds: TimeInterval
}
