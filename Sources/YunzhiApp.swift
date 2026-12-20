import SwiftUI
import WebKit

@main
struct YunzhiApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    var body: some View {
        WebView()
            .ignoresSafeArea()
            // 隐藏系统状态栏（云机画面里还有一条），顶部下滑可临时唤出
            .statusBarHidden(true)
    }
}

/// 联通云手机网页套壳：启动直达云机列表，跳过 AI 首页。
struct WebView: UIViewRepresentable {
    static let startURL = URL(
        string: "https://uphone.wo-adv.cn/cloudphone/#/cloud-phone-list")!

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        // 默认持久化数据存储：保持登录状态
        config.websiteDataStore = .default()
        // 串流页媒体自动播放，不需要用户手势
        config.mediaTypesRequiringUserActionForPlayback = []
        config.allowsInlineMediaPlayback = true
        // 自动进入第一台云机：列表页出现「进入云机」就点，
        // 每启动只点一次（返回列表不会再自动进）
        let autoEnter = WKUserScript(source: """
            (function(){
              if (window.__yunzhiAuto) return;
              window.__yunzhiAuto = true;
              var tries = 0;
              var timer = setInterval(function(){
                tries++;
                if (location.hash.indexOf('cloud-phone-list') < 0) {
                  clearInterval(timer); return;
                }
                var els = document.querySelectorAll('*');
                for (var i = 0; i < els.length; i++) {
                  if (els[i].children.length === 0 &&
                      els[i].textContent.trim() === '进入云机') {
                    els[i].click();
                    clearInterval(timer);
                    return;
                  }
                }
                if (tries > 60) clearInterval(timer);
              }, 500);
            })();
            """, injectionTime: .atDocumentEnd,
            forMainFrameOnly: true)
        config.userContentController.addUserScript(autoEnter)
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.load(URLRequest(url: Self.startURL))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}
}
