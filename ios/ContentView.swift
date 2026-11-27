import SwiftUI
import WebKit
import AVFoundation

/// Shows the bundled tuner page (index.html) full screen and lets it use the microphone.
struct TunerWebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        // Let the page record the guitar and play reference notes through the speaker.
        // .measurement turns off the phone's voice processing, which can mute a guitar.
        // The built-in mic is chosen on purpose so a Bluetooth headset is never used.
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker])
        try? session.setActive(true)
        if let builtIn = session.availableInputs?.first(where: { $0.portType == .builtInMic }) {
            try? session.setPreferredInput(builtIn)
        }

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let web = WKWebView(frame: .zero, configuration: config)
        web.uiDelegate = context.coordinator
        let dark = UIColor(red: 0.05, green: 0.03, blue: 0.03, alpha: 1)
        web.isOpaque = false
        web.backgroundColor = dark
        web.scrollView.backgroundColor = dark
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.minimumZoomScale = 1
        web.scrollView.maximumZoomScale = 1
        web.scrollView.pinchGestureRecognizer?.isEnabled = false
        web.scrollView.contentInsetAdjustmentBehavior = .never

        // An https base address makes this a "secure" page, which the microphone needs.
        if let url = Bundle.main.url(forResource: "index", withExtension: "html"),
           let html = try? String(contentsOf: url, encoding: .utf8) {
            web.loadHTMLString(html, baseURL: URL(string: "https://jakewilsonsf.github.io/rosewood-tuner/"))
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKUIDelegate {
        // iOS still asks for microphone permission once, using the text you set in the Info tab.
        @available(iOS 15.0, *)
        func webView(_ webView: WKWebView,
                     requestMediaCapturePermissionFor origin: WKSecurityOrigin,
                     initiatedByFrame frame: WKFrameInfo,
                     type: WKMediaCaptureType,
                     decisionHandler: @escaping (WKPermissionDecision) -> Void) {
            decisionHandler(.grant)
        }

        // The tuner asks "Delete this tuning?" with a standard confirm box.
        func webView(_ webView: WKWebView,
                     runJavaScriptConfirmPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo,
                     completionHandler: @escaping (Bool) -> Void) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
            let root = UIApplication.shared.connectedScenes
                .compactMap { ($0 as? UIWindowScene)?.keyWindow }.first?.rootViewController
            if let root = root { root.present(alert, animated: true) } else { completionHandler(false) }
        }
    }
}

struct ContentView: View {
    var body: some View {
        TunerWebView()
            .ignoresSafeArea()
            .background(Color(red: 0.05, green: 0.03, blue: 0.03))
            .preferredColorScheme(.dark)
            .onAppear { UIApplication.shared.isIdleTimerDisabled = true } // keep the screen awake
    }
}

