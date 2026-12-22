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
            store.proxyConfigurations = [ProxyConfiguration(socksv5Proxy: endpoint)]
        }
        config.websiteDataStore = store
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
        webView.load(URLRequest(url: url))
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}


struct BrowserTab: View {
    @State private var address = "https://cn.pornhub.com/"
    @State private var current = URL(string: "https://cn.pornhub.com/")!
    let sites = [
        ("Pornhub", "https://cn.pornhub.com/"),
        ("XVideos", "https://www.xvideos.com/"),
        ("XNXX", "https://www.xnxx.com/"),
        ("SpankBang", "https://spankbang.com/"),
        ("xHamster", "https://xhamster.com/"),
        ("Google", "https://www.google.com/"),
    ]
    var body: some View {
        VStack(spacing: 6) {
            HStack {
                TextField("输入网址", text: $address)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .keyboardType(.URL)
                Button("打开") {
                    var text = address.trimmingCharacters(in: .whitespaces)
                    if !text.hasPrefix("http") { text = "https://" + text }
                    if let url = URL(string: text) { current = url }
                }
            }.padding(.horizontal, 8)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(sites, id: \.0) { site in
                        Button(site.0) {
                            address = site.1
                            current = URL(string: site.1)!
                        }.buttonStyle(.bordered)
                    }
                }.padding(.horizontal, 8)
            }
            WebView(url: current).id(current.absoluteString)
        }
    }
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
            BrowserTab()
                .tabItem { Label("浏览器", systemImage: "safari") }
        }
    }
}

@main
struct InsYtApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
