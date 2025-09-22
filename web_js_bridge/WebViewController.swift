import UIKit
import WebKit
import AVFoundation
import Photos
import PhotosUI

class WebViewController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    private var webView: WKWebView!
    private let configuration = WKWebViewConfiguration()
    private let contentController = WKUserContentController()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupWebViewConfiguration()
        createWebView()
        setupConstraints()
        setupNavigationBar()
        loadWebPage()
        setupNotificationObservers()
    }
    
    private func setupWebViewConfiguration() {
        contentController.add(self, name: "iOSHandler")
        configuration.userContentController = contentController
        configuration.allowsInlineMediaPlayback = true
        configuration.allowsAirPlayForMediaPlayback = true
        
        let preferences = WKPreferences()
        let webpagePreferences = WKWebpagePreferences()
        webpagePreferences.allowsContentJavaScript = true
        configuration.preferences = preferences
        configuration.defaultWebpagePreferences = webpagePreferences
    }
    
    private func createWebView() {
        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.scrollView.bounces = true
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(webView)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
    
    private func setupNavigationBar() {
//        title = "Maio WebView Bridge Demo"
//        
//        navigationItem.rightBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .refresh,
//            target: self,
//            action: #selector(reloadWebView)
//        )
//        
//        if navigationController?.viewControllers.count ?? 1 > 1 {
//            navigationItem.leftBarButtonItem = UIBarButtonItem(
//                barButtonSystemItem: .done,
//                target: self,
//                action: #selector(dismissController)
//            )
//        }
        navigationController?.isNavigationBarHidden = true
    }
    
    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(returnUserInfo),
            name: NSNotification.Name("ReturnUserInfo"),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleCameraOpen),
            name: NSNotification.Name("OpenCamera"),
            object: nil
        )
    }
    
    @objc private func reloadWebView() {
        webView.reload()
    }
    
    @objc private func dismissController() {
        dismiss(animated: true, completion: nil)
    }
    
    private func loadWebPage() {
        if let path = Bundle.main.path(forResource: "index", ofType: "html") {
            let url = URL(fileURLWithPath: path)
            let request = URLRequest(url: url)
            webView.load(request)
        } else {
            loadEmbeddedHTML()
        }
    }
    
    private func loadEmbeddedHTML() {
        let htmlString = """
        <!DOCTYPE html>
        <html lang="zh-TW">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>WKWebView Bridge</title>
            <style>
                body {
                    font-family: -apple-system, BlinkMacSystemFont, sans-serif;
                    padding: 32px;
                    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                    color: white;
                    min-height: 100vh;
                    margin: 0;
                }
                .container {
                    max-width: 400px;
                    margin: 0 auto;
                }
                .button {
                    display: block;
                    width: 100%;
                    padding: 15px;
                    margin: 10px 0;
                    background: rgba(255,255,255,0.2);
                    color: white;
                    border: 1px solid rgba(255,255,255,0.3);
                    border-radius: 12px;
                    font-size: 16px;
                    cursor: pointer;
                    backdrop-filter: blur(10px);
                    transition: all 0.3s ease;
                }
                .button:active {
                    background: rgba(255,255,255,0.3);
                    transform: scale(0.98);
                }
                .result {
                    background: rgba(255,255,255,0.1);
                    padding: 20px;
                    margin: 0px 0;
                    border-radius: 12px;
                    border: 1px solid rgba(255,255,255,0.2);
                    backdrop-filter: blur(10px);
                }
                pre {
                    background: rgba(0,0,0,0.3);
                    padding: 10px;
                    border-radius: 8px;
                    overflow-x: auto;
                    white-space: pre-wrap;
                    word-wrap: break-word;
                    font-size: 12px;
                }
            </style>
        </head>
        <body>
            <div class="container">
                <h1>WKWebView Bridge</h1>
                
                <button class="button" onclick="callShowAlert()">
                    顯示原生提示框
                </button>
                
                <button class="button" onclick="callGetUserInfo()">
                    取得用戶資訊
                </button>
                
                <button class="button" onclick="callGetDeviceInfo()">
                    取得裝置資訊
                </button>
                
                <button class="button" onclick="callOpenCamera()">
                    開啟相機
                </button>
                
                <div class="result">
                    <h3>回傳結果：</h3>
                    <pre id="resultText">WebView ready...</pre>
                </div>
            </div>

            <script>
                function isInWKWebView() {
                    return window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.iOSHandler;
                }
                
                function calliOS(action, data = {}) {
                    if (!isInWKWebView()) {
                        updateResult({ error: "不在 WKWebView 環境中" });
                        return;
                    }
                    
                    const message = { action: action, ...data };
                    
                    try {
                        window.webkit.messageHandlers.iOSHandler.postMessage(message);
                    } catch (error) {
                        updateResult({ error: "呼叫失敗: " + error.message });
                    }
                }
                
                function callShowAlert() {
                    calliOS("showAlert", { message: "這是來自網頁的訊息" });
                }
                
                function callGetUserInfo() {
                    calliOS("getUserInfo");
                }
                
                function callGetDeviceInfo() {
                    calliOS("getDeviceInfo");
                }
                
                function callOpenCamera() {
                    calliOS("openCamera");
                }
                
                function receiveUserInfo(data) {
                    updateResult({ type: "用戶資訊", data: data, timestamp: new Date().toLocaleString() });
                }
                
                function receiveDeviceInfo(data) {
                    updateResult({ type: "裝置資訊", data: data, timestamp: new Date().toLocaleString() });
                }
                
                function onCameraResult(data) {
                    updateResult({ type: "相機結果", data: data, timestamp: new Date().toLocaleString() });
                }
                
                function updateResult(result) {
                    const resultElement = document.getElementById('resultText');
                    resultElement.textContent = JSON.stringify(result, null, 2);
                    resultElement.style.opacity = '0.5';
                    setTimeout(() => { resultElement.style.opacity = '1'; }, 100);
                }
                
                document.addEventListener('DOMContentLoaded', function() {
                    updateResult({ 
                        status: isInWKWebView() ? "WKWebView Bridge 已就緒" : "不在 WKWebView 環境中",
                        timestamp: new Date().toLocaleString()
                    });
                });
            </script>
        </body>
        </html>
        """
        
        webView.loadHTMLString(htmlString, baseURL: Bundle.main.bundleURL)
    }
    
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        print("開始載入網頁")
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        print("網頁載入完成")
        
        let initScript = """
        console.log('WKWebView 初始化完成');
        window.iOSBridgeReady = true;
        """
        
        webView.evaluateJavaScript(initScript) { result, error in
            if let error = error {
                print("evaluateJavaScript error: \(error)")
            }
        }
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("網頁載入失敗: \(error.localizedDescription)")
        
        let errorHTML = """
        <html>
        <body style="font-family: -apple-system; padding: 20px; text-align: center;">
            <h2>載入失敗</h2>
            <p>\(error.localizedDescription)</p>
            <button onclick="window.location.reload()">重新載入</button>
        </body>
        </html>
        """
        
        webView.loadHTMLString(errorHTML, baseURL: nil)
    }
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        
        guard message.name == "iOSHandler" else { return }
        
        guard let body = message.body as? [String: Any],
              let action = body["action"] as? String else { return }
        
        switch action {
        case "showAlert":
            let alertMessage = body["message"] as? String ?? "Hello from Web!"
            showAlert(message: alertMessage)
            
        case "getUserInfo":
            getUserInfo()
            
        case "openCamera":
            openCameraFunction()
            
        case "getDeviceInfo":
            getDeviceInfo()
            
        default:
            break
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "來自網頁", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "確定", style: .default) { _ in
            self.sendToWebView(data: ["confirmed": true], callback: "onAlertConfirmed")
        })
        present(alert, animated: true)
    }
    
    private func getUserInfo() {
        let userInfo = [
            "name": "張小明",
            "email": "ming@example.com",
            "userId": 12345,
            "isVIP": true,
            "avatar": "https://example.com/avatar.jpg",
            "lastLogin": Date().timeIntervalSince1970
        ] as [String : Any]
        
        sendToWebView(data: userInfo, callback: "receiveUserInfo")
    }
    
    private func getDeviceInfo() {
        let deviceInfo = [
            "model": UIDevice.current.model,
            "systemName": UIDevice.current.systemName,
            "systemVersion": UIDevice.current.systemVersion,
            "name": UIDevice.current.name,
            "batteryLevel": UIDevice.current.batteryLevel,
            "batteryState": getBatteryState(),
            "screenSize": [
                "width": UIScreen.main.bounds.width,
                "height": UIScreen.main.bounds.height
            ],
            "screenScale": UIScreen.main.scale,
            "isSimulator": isSimulator()
        ] as [String : Any]
        
        sendToWebView(data: deviceInfo, callback: "receiveDeviceInfo")
    }
    
    private func openCameraFunction() {
        let alert = UIAlertController(title: "相機", message: "選擇操作", preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "拍照", style: .default) { _ in
            self.simulateCamera(type: "photo")
        })
        
        alert.addAction(UIAlertAction(title: "錄影", style: .default) { _ in
            self.simulateCamera(type: "video")
        })
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel) { _ in
            self.sendToWebView(data: ["success": false, "message": "用戶取消"], callback: "onCameraResult")
        })
        
        if let popover = alert.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        present(alert, animated: true)
    }
    
    private func simulateCamera(type: String) {
        switch type {
        case "photo":
            requestPhotoPermissions { [weak self] granted in
                DispatchQueue.main.async {
                    if granted {
                        self?.presentImagePicker()
                    } else {
                        self?.sendPermissionDeniedResponse(type: type)
                    }
                }
            }
        case "video":
            requestVideoPermissions { [weak self] granted in
                DispatchQueue.main.async {
                    if granted {
                        self?.presentVideoPicker()
                    } else {
                        self?.sendPermissionDeniedResponse(type: type)
                    }
                }
            }
        default:
            let result = [
                "success": false,
                "message": "不支援的相機類型: \(type)",
                "type": type
            ] as [String : Any]
            sendToWebView(data: result, callback: "onCameraResult")
        }
    }

    private func requestPhotoPermissions(completion: @escaping (Bool) -> Void) {
        let cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)

        switch cameraStatus {
        case .authorized:
            requestPhotoLibraryPermission(completion: completion)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    self?.requestPhotoLibraryPermission(completion: completion)
                } else {
                    completion(false)
                }
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }

    private func requestVideoPermissions(completion: @escaping (Bool) -> Void) {
        let cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)

        switch cameraStatus {
        case .authorized:
            requestMicrophonePermission(completion: completion)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    self?.requestMicrophonePermission(completion: completion)
                } else {
                    completion(false)
                }
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }

    private func requestPhotoLibraryPermission(completion: @escaping (Bool) -> Void) {
        let photoStatus = PHPhotoLibrary.authorizationStatus(for: .addOnly)

        switch photoStatus {
        case .authorized, .limited:
            completion(true)
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
                completion(status == .authorized || status == .limited)
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }

    private func requestMicrophonePermission(completion: @escaping (Bool) -> Void) {
        let microphoneStatus = AVAudioApplication.shared.recordPermission

        switch microphoneStatus {
        case .granted:
            completion(true)
        case .undetermined:
            AVAudioApplication.requestRecordPermission { granted in
                completion(granted)
            }
        case .denied:
            completion(false)
        @unknown default:
            completion(false)
        }
    }

    private func sendPermissionDeniedResponse(type: String) {
        let result = [
            "success": false,
            "message": "權限被拒絕，無法使用\(type == "photo" ? "相機拍照" : "相機錄影")功能",
            "type": type,
            "errorCode": "PERMISSION_DENIED"
        ] as [String : Any]

        sendToWebView(data: result, callback: "onCameraResult")

        showPermissionAlert(for: type)
    }

    private func showPermissionAlert(for type: String) {
        let message = type == "photo" ? "需要相機和相簿權限來拍照" : "需要相機和麥克風權限來錄影"

        let alert = UIAlertController(
            title: "權限需求",
            message: "\(message)。請到設定中開啟權限。",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "前往設定", style: .default) { _ in
            if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsUrl)
            }
        })

        alert.addAction(UIAlertAction(title: "取消", style: .cancel))

        present(alert, animated: true)
    }

    private func presentImagePicker() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            simulateCameraResult(type: "photo", success: false, message: "相機不可用")
            return
        }

        let imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = .camera
        imagePicker.mediaTypes = ["public.image"]
        imagePicker.allowsEditing = true
        imagePicker.cameraDevice = .rear

        present(imagePicker, animated: true)
    }

    private func presentVideoPicker() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            simulateCameraResult(type: "video", success: false, message: "相機不可用")
            return
        }

        let videoPicker = UIImagePickerController()
        videoPicker.delegate = self
        videoPicker.sourceType = .camera
        videoPicker.mediaTypes = ["public.movie"]
        videoPicker.allowsEditing = true
        videoPicker.cameraDevice = .rear
        videoPicker.videoQuality = .typeMedium
        videoPicker.videoMaximumDuration = 60.0

        present(videoPicker, animated: true)
    }

    private func simulateCameraResult(type: String, success: Bool, message: String? = nil) {
        let result: [String: Any] = [
            "success": success,
            "type": type,
            "message": message ?? (success ? "\(type == "photo" ? "拍照" : "錄影")成功" : "\(type == "photo" ? "拍照" : "錄影")失敗"),
            "fileName": success ? "\(type)_\(Int(Date().timeIntervalSince1970)).\(type == "photo" ? "jpg" : "mp4")" : nil,
            "timestamp": Date().timeIntervalSince1970
        ].compactMapValues { $0 }

        sendToWebView(data: result, callback: "onCameraResult")
    }
    
    private func vibrateDevice() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        sendToWebView(data: ["vibrated": true], callback: "onVibrateComplete")
    }
    
    private func getNetworkInfo() {
        let networkInfo = [
            "isConnected": true,
            "connectionType": "WiFi",
            "timestamp": Date().timeIntervalSince1970
        ] as [String : Any]
        
        sendToWebView(data: networkInfo, callback: "receiveNetworkInfo")
    }
    
    private func getBatteryState() -> String {
        UIDevice.current.isBatteryMonitoringEnabled = true
        
        switch UIDevice.current.batteryState {
        case .unknown:
            return "unknown"
        case .unplugged:
            return "unplugged"
        case .charging:
            return "charging"
        case .full:
            return "full"
        @unknown default:
            return "unknown"
        }
    }
    
    private func isSimulator() -> Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }
    
    private func sendToWebView(data: [String: Any], callback: String) {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: data)
            let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
            
            let script = "\(callback)(\(jsonString));"
            
            DispatchQueue.main.async {
                self.webView.evaluateJavaScript(script) { result, error in
                    if let error = error {
                        print("JavaScript 執行錯誤: \(error)")
                    } else {
                        print("成功發送資料到網頁: \(callback)")
                    }
                }
            }
        } catch {
            print("JSON 序列化錯誤: \(error)")
        }
    }
    
    private func sendMultipleToWebView(callbacks: [(data: [String: Any], callback: String)]) {
        for item in callbacks {
            sendToWebView(data: item.data, callback: item.callback)
        }
    }
    
    @objc private func returnUserInfo(notification: Notification) {
        if let userInfo = notification.object as? [String: String] {
            sendToWebView(data: userInfo, callback: "receiveFromiOS")
        }
    }
    
    @objc private func handleCameraOpen() {
        sendToWebView(data: ["action": "cameraOpened"], callback: "onCameraResult")
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true) { [weak self] in
            self?.handlePickerResult(info: info)
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true) { [weak self] in
            let result = [
                "success": false,
                "message": "用戶取消操作",
                "type": "cancelled"
            ] as [String : Any]

            self?.sendToWebView(data: result, callback: "onCameraResult")
        }
    }

    private func handlePickerResult(info: [UIImagePickerController.InfoKey : Any]) {
        let mediaType = info[.mediaType] as? String

        if mediaType == "public.image" {
            handleImageResult(info: info)
        } else if mediaType == "public.movie" {
            handleVideoResult(info: info)
        }
    }

    private func handleImageResult(info: [UIImagePickerController.InfoKey : Any]) {
        guard let image = info[.editedImage] as? UIImage ?? info[.originalImage] as? UIImage else {
            simulateCameraResult(type: "photo", success: false, message: "無法獲取照片")
            return
        }

        UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)

        let imageData = image.jpegData(compressionQuality: 0.8)
        let imageSizeKB = Double(imageData?.count ?? 0) / 1024.0

        let result = [
            "success": true,
            "type": "photo",
            "message": "照片拍攝成功",
            "fileName": "photo_\(Int(Date().timeIntervalSince1970)).jpg",
            "imageSize": [
                "width": image.size.width,
                "height": image.size.height
            ],
            "fileSizeKB": imageSizeKB,
            "timestamp": Date().timeIntervalSince1970
        ] as [String : Any]

        sendToWebView(data: result, callback: "onCameraResult")
    }

    private func handleVideoResult(info: [UIImagePickerController.InfoKey : Any]) {
        guard let videoURL = info[.mediaURL] as? URL else {
            simulateCameraResult(type: "video", success: false, message: "無法獲取影片")
            return
        }

        UISaveVideoAtPathToSavedPhotosAlbum(videoURL.path, self, #selector(video(_:didFinishSavingWithError:contextInfo:)), nil)

        let asset = AVAsset(url: videoURL)
        let duration = asset.duration.seconds

        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: videoURL.path)
            let fileSizeBytes = attributes[.size] as? Int64 ?? 0
            let fileSizeMB = Double(fileSizeBytes) / (1024.0 * 1024.0)

            let result = [
                "success": true,
                "type": "video",
                "message": "影片錄製成功",
                "fileName": "video_\(Int(Date().timeIntervalSince1970)).mp4",
                "duration": duration,
                "fileSizeMB": fileSizeMB,
                "timestamp": Date().timeIntervalSince1970
            ] as [String : Any]

            sendToWebView(data: result, callback: "onCameraResult")
        } catch {
            simulateCameraResult(type: "video", success: false, message: "無法獲取影片資訊: \(error.localizedDescription)")
        }
    }

    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            print("照片保存失敗: \(error.localizedDescription)")
        } else {
            print("照片保存成功")
        }
    }

    @objc private func video(_ videoPath: String, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            print("影片保存失敗: \(error.localizedDescription)")
        } else {
            print("影片保存成功")
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        
        webView.navigationDelegate = nil
        contentController.removeScriptMessageHandler(forName: "iOSHandler")
        
        print("WebViewController 已釋放")
    }
}

extension WebViewController {
    
    convenience init(htmlFileName: String) {
        self.init()
        
        guard let path = Bundle.main.path(forResource: htmlFileName, ofType: "html") else {
            print("找不到 HTML 檔案: \(htmlFileName).html")
            return
        }
        
        let url = URL(fileURLWithPath: path)
        DispatchQueue.main.async {
            if self.webView != nil {
                let request = URLRequest(url: url)
                self.webView.load(request)
            }
        }
    }
    
    convenience init(url: URL) {
        self.init()
        
        DispatchQueue.main.async {
            if self.webView != nil {
                let request = URLRequest(url: url)
                self.webView.load(request)
            }
        }
    }
    
    convenience init(htmlString: String, baseURL: URL? = nil) {
        self.init()
        
        DispatchQueue.main.async {
            if self.webView != nil {
                self.webView.loadHTMLString(htmlString, baseURL: baseURL)
            }
        }
    }
}
