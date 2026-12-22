import SwiftUI
import WebKit
import Network

// Proxy server (Railway TCP proxy). Filled in after deployment.
enum ProxyConfig {
    static let host = "tramway.proxy.rlwy.net"
    static let port = 37282
}

struct WebView: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let store = WKWebsiteDataStore.default()
        if ProxyConfig.host != "tramway.proxy.rlwy.net" {
            let endpoint = NWEndpoint.hostPort(
                host: NWEndpoint.Host(ProxyConfig.host),
                port: NWEndpoint.Port(integerLiteral: UInt16(ProxyConfig.port)))
            store.proxyConfigurations = [ProxyConfiguration(httpCONNECTProxy: endpoint)]
        }
        config.websiteDataStore = store
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
        webView.load(URLRequest(url: url))
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct ContentView: View {
    var body: some View {
        TabView {
            WebView(url: URL(string: "https://www.instagram.com/")!)
                .tabItem { Label("Instagram", systemImage: "camera") }
            WebView(url: URL(string: "https://m.youtube.com/")!)
                .tabItem { Label("YouTube", systemImage: "play.rectangle") }
            WebView(url: URL(string: "https://x.com/")!)
                .tabItem { Label("X", systemImage: "xmark") }
            WebView(url: URL(string: "https://web.whatsapp.com/")!)
                .tabItem { Label("WhatsApp", systemImage: "message") }
            WebView(url: URL(string: "https://web.telegram.org/")!)
                .tabItem { Label("Telegram", systemImage: "paperplane") }
        }
    }
}

@main
struct InsYtApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
