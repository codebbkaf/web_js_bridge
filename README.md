# WebView JS Bridge Demo

這是一個展示 iOS WKWebView 與 JavaScript 雙向通訊的範例項目。

## 功能

- JavaScript 調用 iOS 原生功能
- iOS 向 JavaScript 回傳資料
- 相機拍照與錄影功能
- 設備資訊獲取
- 用戶資訊管理
- 權限管理

## 通訊架構

### JavaScript → iOS Native

JavaScript 透過 `window.webkit.messageHandlers.iOSHandler.postMessage()` 傳送訊息給 iOS。

```javascript
// 基本調用格式
function calliOS(action, data = {}) {
    const message = { action: action, ...data };
    window.webkit.messageHandlers.iOSHandler.postMessage(message);
}
```

### iOS Native → JavaScript

iOS 透過 `webView.evaluateJavaScript()` 執行 JavaScript 回調函數。

```swift
// iOS 向 JavaScript 發送資料
private func sendToWebView(data: [String: Any], callback: String) {
    let jsonData = try JSONSerialization.data(withJSONObject: data)
    let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
    let script = "\(callback)(\(jsonString));"
    webView.evaluateJavaScript(script)
}
```

## 支援的功能

### 1. 顯示原生提示框

**JavaScript 調用：**
```javascript
function callShowAlert() {
    calliOS("showAlert", { message: "這是來自網頁的訊息" });
}
```

**iOS 處理：**
```swift
case "showAlert":
    let alertMessage = body["message"] as? String ?? "Hello from Web!"
    showAlert(message: alertMessage)
```

### 2. 獲取用戶資訊

**JavaScript 調用：**
```javascript
function callGetUserInfo() {
    calliOS("getUserInfo");
}
```

**JavaScript 回調：**
```javascript
function receiveUserInfo(data) {
    console.log("用戶資訊:", data);
}
```

**iOS 回傳資料格式：**
```swift
let userInfo = [
    "name": "張小明",
    "email": "ming@example.com",
    "userId": 12345,
    "isVIP": true,
    "avatar": "https://example.com/avatar.jpg",
    "lastLogin": Date().timeIntervalSince1970
]
```

### 3. 獲取設備資訊

**JavaScript 調用：**
```javascript
function callGetDeviceInfo() {
    calliOS("getDeviceInfo");
}
```

**JavaScript 回調：**
```javascript
function receiveDeviceInfo(data) {
    console.log("設備資訊:", data);
}
```

**iOS 回傳資料格式：**
```swift
let deviceInfo = [
    "model": "iPhone",
    "systemName": "iOS",
    "systemVersion": "17.0",
    "name": "User's iPhone",
    "batteryLevel": 0.8,
    "batteryState": "charging",
    "screenSize": ["width": 375.0, "height": 812.0],
    "screenScale": 3.0,
    "isSimulator": false
]
```

### 4. 相機功能

**JavaScript 調用：**
```javascript
function callOpenCamera() {
    calliOS("openCamera");
}
```

**JavaScript 回調：**
```javascript
function onCameraResult(data) {
    console.log("相機結果:", data);
}
```

#### 拍照成功回傳格式：
```json
{
    "success": true,
    "type": "photo",
    "message": "照片拍攝成功",
    "fileName": "photo_1640995200.jpg",
    "imageSize": {
        "width": 3024,
        "height": 4032
    },
    "fileSizeKB": 2048.5,
    "timestamp": 1640995200
}
```

#### 錄影成功回傳格式：
```json
{
    "success": true,
    "type": "video",
    "message": "影片錄製成功",
    "fileName": "video_1640995200.mp4",
    "duration": 15.5,
    "fileSizeMB": 25.3,
    "timestamp": 1640995200
}
```

#### 權限被拒絕回傳格式：
```json
{
    "success": false,
    "message": "權限被拒絕，無法使用相機拍照功能",
    "type": "photo",
    "errorCode": "PERMISSION_DENIED"
}
```

## 權限設定

### Info.plist 必要權限

```xml
<key>NSCameraUsageDescription</key>
<string>此應用程式需要使用相機來拍照和錄影</string>

<key>NSMicrophoneUsageDescription</key>
<string>此應用程式需要使用麥克風來錄製影片聲音</string>

<key>NSPhotoLibraryAddUsageDescription</key>
<string>此應用程式需要存取相簿來保存拍攝的照片和影片</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>此應用程式需要存取相簿來選擇和保存照片</string>
```

### 權限檢查流程

1. **拍照權限檢查順序：**
   - 相機權限 (`AVCaptureDevice.authorizationStatus`)
   - 相簿寫入權限 (`PHPhotoLibrary.authorizationStatus`)

2. **錄影權限檢查順序：**
   - 相機權限 (`AVCaptureDevice.authorizationStatus`)
   - 麥克風權限 (`AVAudioApplication.shared.recordPermission`)

## WebView 設定

### WKWebViewConfiguration

```swift
private func setupWebViewConfiguration() {
    // 註冊 JavaScript 訊息處理器
    contentController.add(self, name: "iOSHandler")
    configuration.userContentController = contentController

    // JavaScript 權限
    let webpagePreferences = WKWebpagePreferences()
    webpagePreferences.allowsContentJavaScript = true
    configuration.defaultWebpagePreferences = webpagePreferences
}
```

### 訊息處理器實作

```swift
func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
    guard message.name == "iOSHandler" else { return }

    guard let body = message.body as? [String: Any],
          let action = body["action"] as? String else { return }

    switch action {
    case "showAlert":
        // 處理顯示提示框
    case "getUserInfo":
        // 處理獲取用戶資訊
    case "openCamera":
        // 處理開啟相機
    case "getDeviceInfo":
        // 處理獲取設備資訊
    default:
        break
    }
}
```

## JavaScript 檢測 WKWebView 環境

```javascript
function isInWKWebView() {
    return window.webkit &&
           window.webkit.messageHandlers &&
           window.webkit.messageHandlers.iOSHandler;
}

// 使用範例
if (isInWKWebView()) {
    // 在 WKWebView 中，可以呼叫原生功能
    calliOS("getUserInfo");
} else {
    // 在一般瀏覽器中
    console.log("不在 WKWebView 環境中");
}
```

## 錯誤處理

### JavaScript 端錯誤處理

```javascript
function calliOS(action, data = {}) {
    if (!isInWKWebView()) {
        updateResult({ error: "不在 WKWebView 環境中" });
        return;
    }

    try {
        const message = { action: action, ...data };
        window.webkit.messageHandlers.iOSHandler.postMessage(message);
    } catch (error) {
        updateResult({ error: "呼叫失敗: " + error.message });
    }
}
```

### iOS 端錯誤處理

```swift
// JSON 序列化錯誤處理
private func sendToWebView(data: [String: Any], callback: String) {
    do {
        let jsonData = try JSONSerialization.data(withJSONObject: data)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
        let script = "\(callback)(\(jsonString));"

        webView.evaluateJavaScript(script) { result, error in
            if let error = error {
                print("JavaScript 執行錯誤: \(error)")
            }
        }
    } catch {
        print("JSON 序列化錯誤: \(error)")
    }
}
```

## 使用範例

### 完整的相機調用流程

1. **用戶點擊相機按鈕**
2. **JavaScript 發送請求**
3. **iOS 檢查權限**
4. **如需權限，顯示權限請求對話框**
5. **開啟相機界面**
6. **用戶拍照/錄影**
7. **保存到相簿**
8. **回傳結果給 JavaScript**

```javascript
// 1. 用戶點擊
function callOpenCamera() {
    calliOS("openCamera");
}

// 2. 處理結果
function onCameraResult(data) {
    if (data.success) {
        console.log(`${data.type} 成功: ${data.fileName}`);
        if (data.type === "photo") {
            console.log(`圖片尺寸: ${data.imageSize.width}x${data.imageSize.height}`);
        } else if (data.type === "video") {
            console.log(`影片時長: ${data.duration}秒`);
        }
    } else {
        console.error(`操作失敗: ${data.message}`);
        if (data.errorCode === "PERMISSION_DENIED") {
            // 處理權限被拒絕的情況
        }
    }
}
```

## 項目結構

```
web_js_bridge/
├── WebViewController.swift    # 主要的 WebView 控制器
├── Info.plist               # 應用權限設定
└── README.md                # 此說明文件
```
