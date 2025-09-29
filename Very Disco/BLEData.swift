//
//  BLEData.swift
//  Very Disco
//
//  Created by Julien Hache on 07/08/2025.
//

import CoreBluetooth

struct NowPlaying: Codable {
    var title: String
    var artist: String
    var album: String?
    // var duration: TimeInterval?
    // var elapsedTime: TimeInterval?
}

struct BLEData {
    static let serviceUUID = CBUUID(string: "FFF1")
    static let characteristicUUID = CBUUID(string: "FFF2")
    static let advertisementDataLocalNameKey = "V.DISCO"
}
