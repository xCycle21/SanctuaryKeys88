import SwiftUI
import UIKit
import CoreAudioKit

struct BluetoothMIDIView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        #if targetEnvironment(simulator)
        let vc = UIViewController()
        vc.view.backgroundColor = .black
        vc.title = "Bluetooth LE MIDI"
        let label = UILabel()
        label.text = "Bluetooth LE MIDI requires a physical iPhone or iPad."
        label.textColor = .lightGray
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        vc.view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: vc.view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: vc.view.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: vc.view.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: vc.view.trailingAnchor, constant: -24)
        ])
        let nav = UINavigationController(rootViewController: vc)
        #else
        let btController = CABTMIDICentralViewController()
        btController.title = "Bluetooth LE MIDI"
        let nav = UINavigationController(rootViewController: btController)
        #endif
        nav.overrideUserInterfaceStyle = .dark
        return nav
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {}
}
