import SwiftUI
import WebKit
import AVFoundation
import MediaPlayer

struct ContentView: View {
    var body: some View {
        BootWebView().ignoresSafeArea().statusBarHidden(true)
    }
}

struct BootWebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = .black
        web.scrollView.isScrollEnabled = false
        context.coordinator.webView = web

        let volumeView = MPVolumeView(frame: CGRect(x: -200, y: -200, width: 1, height: 1))
        volumeView.alpha = 0.01
        web.addSubview(volumeView)
        context.coordinator.volumeView = volumeView

        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch { print("Audio session setup failed: \(error)") }

        context.coordinator.observeVolume()
        if let file = Bundle.main.url(forResource: "index", withExtension: "html") {
            web.loadFileURL(file, allowingReadAccessTo: file.deletingLastPathComponent())
        }
        return web
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) { coordinator.stopObserving() }

    final class Coordinator: NSObject {
        weak var webView: WKWebView?
        var volumeView: MPVolumeView?
        private var observation: NSKeyValueObservation?
        private var previousVolume = AVAudioSession.sharedInstance().outputVolume
        private var lastDirection: String?
        private var lastChange = Date.distantPast
        private var comboWork: DispatchWorkItem?

        func observeVolume() {
            previousVolume = AVAudioSession.sharedInstance().outputVolume
            observation = AVAudioSession.sharedInstance().observe(\.outputVolume, options: [.new]) { [weak self] session, _ in
                DispatchQueue.main.async { self?.volumeChanged(session.outputVolume) }
            }
        }
        private func volumeChanged(_ value: Float) {
            let delta = value - previousVolume
            guard abs(delta) > 0.0001 else { return }
            previousVolume = value
            let direction = delta > 0 ? "up" : "down"
            webView?.evaluateJavaScript("window.nyxianButton('\\(direction)')")
            let now = Date()
            if let previous = lastDirection, previous != direction,
               now.timeIntervalSince(lastChange) < 1.0 {
                comboWork?.cancel()
                webView?.evaluateJavaScript("window.nyxianSelect()")
                lastDirection = nil
            } else {
                lastDirection = direction
                lastChange = now
                let work = DispatchWorkItem { [weak self] in self?.lastDirection = nil }
                comboWork?.cancel()
                comboWork = work
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.05, execute: work)
            }
        }
        func stopObserving() { observation?.invalidate(); comboWork?.cancel() }
    }
}
