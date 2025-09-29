//
//  BLEViewController.swift
//  Very Disco
//
//  Created by Julien Hache on 07/08/2025.
//

import UIKit
import CoreBluetooth

class BluetoothViewController: UIViewController {
    static let shared = BluetoothViewController()
    private var centralManager: CBCentralManager!
    private var peripherals: [CBPeripheral] = []

    // Add this property to store the current song
    private var currentNowPlaying: NowPlaying? {
        didSet {
            // Update the label whenever the value changes
            updateNowPlayingLabel()
        }
    }

    // Add a label to display the song info
    private let nowPlayingLabel: UILabel = {
        let label = UILabel()
        label.text = "No song discovered"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 18)
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        centralManager = CBCentralManager(delegate: self, queue: nil)

        // Add the label to the view and set constraints
        view.addSubview(nowPlayingLabel)
        nowPlayingLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            nowPlayingLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            nowPlayingLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            nowPlayingLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nowPlayingLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    // Helper to update the label text
    private func updateNowPlayingLabel() {
        DispatchQueue.main.async {
            if let nowPlaying = self.currentNowPlaying {
                self.nowPlayingLabel.text = "Now Playing:\n\(nowPlaying.title) by \(nowPlaying.artist)"
            } else {
                self.nowPlayingLabel.text = "No song discovered"
            }
        }
    }
    
    func connectPeripheral(peripheral: CBPeripheral) {
        centralManager.stopScan()
        centralManager.connect(peripheral)
    }
}

// The Central will scan for peripherals advertising data
extension BluetoothViewController: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            centralManager.scanForPeripherals(withServices: [BLEData.serviceUUID], options: nil)
        case .poweredOff:
            // Alert user to turn on Bluetooth
            print("BluetoothViewController: Bluetooth is powered off")
            break
        case .resetting:
            // Wait for next state update and consider logging interruption of Bluetooth service
            print("BluetoothViewController: Bluetooth is resetting")
            break
        case .unauthorized:
            // Alert user to enable Bluetooth permission in app Settings
            print("BluetoothViewController: Bluetooth is unauthorized")
            break
        case .unsupported:
            // Alert user their device does not support Bluetooth and app will not work as expected
            print("BluetoothViewController: Bluetooth is unsupported")
            break
        case .unknown:
            // Wait for next state update
            print("BluetoothViewController: Bluetooth state is unknown")
            break
        default:
            print("BluetoothViewController: Unknown state")
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        peripherals.append(peripheral)
        centralManager.connect(peripheral, options: nil)
        peripheral.delegate = self
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.discoverServices([BLEData.serviceUUID])
    }
}

extension BluetoothViewController: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let services = peripheral.services else { return }
        for service in services {
            peripheral.discoverCharacteristics([BLEData.characteristicUUID], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let characteristics = service.characteristics else { return }
        for characteristic in characteristics {
            if characteristic.uuid == BLEData.characteristicUUID {
                peripheral.readValue(for: characteristic)
            }
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard let data = characteristic.value else { return }
        let decoder = JSONDecoder()
        if let nowPlaying = try? decoder.decode(NowPlaying.self, from: data) {
            print("Discovered Now Playing: \(nowPlaying.title) by \(nowPlaying.artist)")
            self.currentNowPlaying = nowPlaying
        }
    }
}
