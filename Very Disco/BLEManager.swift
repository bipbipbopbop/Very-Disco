//
//  BLEManager.swift
//  Very Disco
//
//  Created by Julien Hache on 24/07/2025.
//

import Foundation
import CoreBluetooth
import BLEData

// The Peripheral will advertise data (here it will be the song's name & related info)
class MyPeripheralManager: NSObject {
    static let shared = MyPeripheralManager()
    private var peripheralManager = CBPeripheralManager()

    let serviceUUID = BLEData.serviceUUID
    let characteristicUUID = BLEData.characteristicUUID
    let advertisementDataLocalNameKey = BLEData.advertisementDataLocalNameKey

    let nowPlayingCharacteristic: CBMutableCharacteristic
    
    func start() {
        if (peripheralManager.isAdvertising) {
            peripheralManager = CBPeripheralManager(delegate: self, queue: nil, options: [CBPeripheralManagerOptionRestoreIdentifierKey: "con.jhache.vdisco.peripheral"])
        }
    }
}

extension MyPeripheralManager: CBPeripheralManagerDelegate {
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        switch self.peripheralManager.state {
            case .poweredOn:
            print("Peripheral manager is powered on.")

            let mutableService: CBMutableService = CBMutableService(type: serviceUUID, primary: true)

            let mutableCharacteristic: CBMutableCharacteristic = CBMutableCharacteristic(type: characteristicUUID, properties: [.read, .write], value: nil, permissions: [.readable, .writeable])
            mutableService.characteristics = [mutableCharacteristic]
            self.nowPlayingCharacteristic = mutableCharacteristic


            self.peripheralManager.add(mutableService)
            self.peripheralManager.startAdvertising([CBAdvertisementDataServiceUUIDsKey: serviceUUID, CBAdvertisementDataLocalNameKey: advertisementDataLocalNameKey])

        case .poweredOff:
            print("MyPeripheralManager: Peripheral manager is powered off.")
            break
        case .resetting:
            print("MyPeripheralManager: peripheral manager is resetting.")
            break
        case .unauthorized:
            print("MyPeripheralManager: peripheral manager is unauthorized.")
            break
        case .unknown:
            print("MyPeripheralManager: peripheral manager is unknown.")
            break
        case .unsupported:
            print("MyPeripheralManager: peripheral manager is unsupported.")
            break
        default:
            print("MyPeripheralManager: Peripheral manager is not powered on.")
        }
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, willRestoreState dict: [String : Any]) {
        peripheral.delegate = self
        self.peripheralManager = peripheral
        
        if !self.peripheralManager.isAdvertising {
            self.peripheralManager.startAdvertising([CBAdvertisementDataServiceUUIDsKey: serviceUUID, CBAdvertisementDataLocalNameKey: advertisementDataLocalNameKey])
        }
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveRead request: CBATTRequest) {
        request.value = "MyPeripheralManager: Hello, World! From didReceiveRead".data(using: .utf8)
        self.peripheralManager.respond(to: request, withResult: .success)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveWrite requests: [CBATTRequest]) {
        if requests.isEmpty { return }

        for request in requests {
            if let value = request.value {
                print("MyPeripheralManager: " + (String(data: value, encoding: .utf8) ?? "No data"))
            }
        }
    }

    private var nowPlaying: NowPlaying? {
        didSet {
            updateCharacteristicValue()
        }
    }
    private var nowPlayingCharacteristic: CBMutableCharacteristic?

    func setNowPlaying(_ nowPlaying: NowPlaying) {
        self.nowPlaying = nowPlaying
    }

    private func updateCharacteristicValue() {
        guard let nowPlaying = nowPlaying,
            let characteristic = nowPlayingCharacteristic else { return }
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(nowPlaying) {
            characteristic.value = data
            // Notify centrals if needed
            peripheralManager.updateValue(data, for: characteristic, onSubscribedCentrals: nil)
        }
    }

    // In peripheralManagerDidUpdateState, after creating the characteristic:
}
