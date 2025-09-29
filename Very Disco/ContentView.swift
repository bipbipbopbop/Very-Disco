//
//  ContentView.swift
//  Very Disco
//
//  Created by Julien Hache on 24/07/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var nowPlaying = NowPlaying(title: "Song Title", artist: "Artist Name")

    var body: some View {
        VStack {
            Text("Now Playing: \(nowPlaying.title) by \(nowPlaying.artist)")
            Button("Advertise Now Playing") {
                MyPeripheralManager.shared.setNowPlaying(nowPlaying)
                MyPeripheralManager.shared.start()
            }
            Button("Scan for Others") {
                _ = BluetoothViewController.shared // triggers scanning in init
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
