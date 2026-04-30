//
//  Exercise+Image.swift
//  PULSE
//
//  Maps an Exercise to its catalog slot so views can call
//  `CatalogImage(exercise.appImage)` without hard-coding switches.
//

import Foundation

extension Exercise {
    var appImage: AppImage {
        // Match by name first (stable). Fall back to the muscle group's hero.
        switch name {
        case "Bench press":          return .exerciseBenchPress
        case "Front squat":          return .exerciseFrontSquat
        case "Romanian DL":          return .exerciseRomanianDL
        case "Pull-up":              return .exercisePullUp
        case "Overhead press":       return .exerciseOverheadPress
        case "Walking lunge":        return .exerciseWalkingLunge
        case "Incline DB":           return .exerciseInclineDB
        case "Triceps extension":   return .exerciseTricepsExtension
        case "Rear delt fly":        return .exerciseRearDeltFly
        case "Plank":                return .examplePlank
        default:
            switch pattern {
            case .push: return .heroPush
            case .pull: return .heroPull
            case .legs: return .heroLegs
            case .core: return .heroRecovery
            case .conditioning: return .heroCardio
            }
        }
    }
}
