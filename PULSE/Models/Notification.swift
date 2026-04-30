//
//  Notification.swift
//  PULSE
//
//  Inbox items — coach prompts, PR alerts, friend activity.
//

import Foundation

struct PulseNotification: Identifiable, Hashable, Codable {
    enum Kind: String, Codable {
        case coach, pr, friend, system
    }

    let id: UUID
    let kind: Kind
    let title: String
    let body: String
    let timestamp: Date
    var isRead: Bool

    init(
        id: UUID = UUID(),
        kind: Kind,
        title: String,
        body: String,
        timestamp: Date,
        isRead: Bool = false
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.body = body
        self.timestamp = timestamp
        self.isRead = isRead
    }
}

struct CoachInsight: Identifiable, Hashable, Codable {
    enum Tone: String, Codable {
        case observation, recommendation, alert, celebration
    }

    let id: UUID
    let tone: Tone
    let headline: String
    let body: String
    let date: Date
    let metricLabel: String?
    let metricValue: String?

    init(
        id: UUID = UUID(),
        tone: Tone,
        headline: String,
        body: String,
        date: Date,
        metricLabel: String? = nil,
        metricValue: String? = nil
    ) {
        self.id = id
        self.tone = tone
        self.headline = headline
        self.body = body
        self.date = date
        self.metricLabel = metricLabel
        self.metricValue = metricValue
    }
}
