import SwiftUI
import WebKit
import Network

// Proxy server (Railway TCP proxy). Filled in after deployment.
enum ProxyConfig {
    static let host = "switchyard.proxy.rlwy.net"
    static let port = 44425
    // HTTP API for subscription updates. Fill in the Railway public domain
    // of proxy-server after enabling it (Settings -> Networking -> Generate Domain).
    static let apiBase = "https://proxy-server-production-a975b641.up.railway.app"
    static let apiToken = "93fa270f9b2b67aaf562b3f76b4bc7e3"
}

struct WebView: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let store = WKWebsiteDataStore.default()
            let endpoint = NWEndpoint.hostPort(
                host: NWEndpoint.Host(ProxyConfig.host),
                port: NWEndpoint.Port(integerLiteral: UInt16(ProxyConfig.port)))
            store.proxyConfigurations = [ProxyConfiguration(socksv5Proxy: endpoint)]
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

struct SubscriptionTab: View {
    @AppStorage("subURL") private var subURL = ""
    @AppStorage("apiBase") private var apiBase = ProxyConfig.apiBase
    @State private var status = ""
    @State private var busy = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("机场订阅")) {
                    TextField("粘贴订阅链接", text: $subURL)
                        .autocapitalization(.none)
                        .keyboardType(.URL)
                        .disableAutocorrection(true)
                    Button(busy ? "接入中…" : "接入订阅") {
                        submit(path: "/subscribe", body: ["url": subURL])
                    }.disabled(busy || subURL.trimmingCharacters(in: .whitespaces).isEmpty)
                    Button("恢复免费节点") {
                        submit(path: "/reset", body: [:])
                    }.disabled(busy)
                }
                Section(header: Text("状态")) {
                    Text(status.isEmpty ? "填订阅点接入，服务器自动拉节点选最快" : status)
                        .font(.footnote)
                    Button("查看当前节点") { checkStatus() }.disabled(busy)
                }
                Section(header: Text("服务器地址（一般不用改）")) {
                    TextField("API 地址", text: $apiBase)
                        .autocapitalization(.none)
                        .keyboardType(.URL)
                        .disableAutocorrection(true)
                }
            }
            .navigationTitle("订阅")
        }
    }

    func submit(path: String, body: [String: String]) {
        guard let url = URL(string: apiBase + path) else { status = "服务器地址不对"; return }
        busy = true; status = "正在拉订阅…"
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(ProxyConfig.apiToken, forHTTPHeaderField: "X-Token")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        req.timeoutInterval = 60
        URLSession.shared.dataTask(with: req) { data, _, error in
            DispatchQueue.main.async {
                busy = false
                if let error = error { status = "连不上服务器：" + error.localizedDescription; return }
                if let data = data,
                   let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if obj["ok"] as? Bool == true {
                        status = (obj["message"] as? String) ?? "好了"
                    } else {
                        status = (obj["error"] as? String) ?? "失败"
                    }
                } else { status = "服务器返回看不懂" }
            }
        }.resume()
    }

    func checkStatus() {
        guard let url = URL(string: apiBase + "/status") else { return }
        busy = true
        URLSession.shared.dataTask(with: url) { data, _, error in
            DispatchQueue.main.async {
                busy = false
                if let error = error { status = "连不上服务器：" + error.localizedDescription; return }
                if let data = data,
                   let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    let src = (obj["source"] as? String) == "subscription" ? "你的订阅" : "免费节点"
                    status = "当前：\(src)，\(obj["nodes"] ?? 0) 个节点"
                }
            }
        }.resume()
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
            SubscriptionTab()
                .tabItem { Label("订阅", systemImage: "gearshape") }
        }
    }
}

@main
struct InsYtApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
