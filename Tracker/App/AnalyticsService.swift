//
//  AnalyticsService.swift
//  Tracker
//
//  Created by Капитонов Константин on 16.12.2026.
//

import AppMetricaCore
import Foundation

enum AnalyticsService {
    enum Event {
        case open
        case close
        case click(Item)
    }

    enum Item: String {
        case addTrack = "add_track"
        case track
        case filter
        case edit
        case delete
    }

    static func activate() {
        guard !AppDelegate.isTesting else { return }
        guard let configuration = AppMetricaConfiguration(apiKey: Secrets.appMetricaAPIKey) else {
            NSLog("Не удалось создать конфигурацию AppMetrica")
            return
        }
        AppMetrica.activate(with: configuration)
    }

    static func report(_ event: Event) {
        guard !AppDelegate.isTesting else { return }
        let name: String
        var parameters = ["screen": "Main"]
        switch event {
        case .open:
            name = "open"
        case .close:
            name = "close"
        case .click(let item):
            name = "click"
            parameters["item"] = item.rawValue
        }
        parameters["event"] = name
        #if DEBUG
        NSLog("AppMetrica: %@", parameters as NSDictionary)
        #endif
        AppMetrica.reportEvent(name: name, parameters: parameters) { error in
            NSLog("Ошибка отправки события AppMetrica %@: %@", name, error.localizedDescription)
        }
    }
}
