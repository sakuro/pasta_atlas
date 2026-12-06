-app-name = Pasta Atlas
-mapshot = Mapshot
-discord = Discord
-github = GitHub
-steam = Steam
-factorio = Factorio

### Global

## App
app-name = { -app-name }
discord-name = { -discord }
factorio-name = { -factorio }
github-name = { -github }
mapshot-name = { -mapshot }
steam-name = { -steam }

## Surfaces
surface-nauvis = 諾維斯星
surface-vulcanus = 武卡努斯星
surface-gleba = 葛萊芭星
surface-fulgora = 弗戈拉星
surface-aquilo = 阿魁洛星

## Errors
error-load-failed = 資料載入失敗。
error-session-ended = 工作階段已結束，請重新登入。
error-unknown = 發生錯誤，請再試一次。
error-user-not-found = 找不到該使用者。
error-map-not-found = 找不到該地圖。
error-page-not-found = 找不到該頁面。

### Navigation
nav-log-out = 登出
nav-log-in = 登入
nav-log-in-discord = 以 { -discord } 登入
nav-log-in-github = 以 { -github } 登入
nav-log-in-steam = 以 { -steam } 登入
nav-about = 關於
nav-privacy-policy = 隱私政策
nav-terms-of-service = 服務條款

### Authentication

## Registration
registration-title = 建立帳號
registration-username = 使用者名稱
registration-username-help = 1–15 個字元，可使用英文字母、數字、連字號和底線，開頭與結尾必須為英文字母或數字。
registration-terms-agree = 我同意以上內容。
registration-submit = 建立帳號

## Registration errors
error-username-blank = 請輸入使用者名稱。
error-username-too-long = 使用者名稱不得超過 15 個字元。
error-username-invalid-chars = 使用者名稱只能包含英文字母、數字、連字號和底線，且開頭與結尾必須為英文字母或數字。
error-username-reserved = 此使用者名稱已被保留。
error-username-taken = 此使用者名稱已被使用。
error-terms-required = 請同意服務條款。

### User Account

## User page
user-tab-maps = 最近的地圖
user-tab-profile = 個人資料
user-tab-preferences = 偏好設定
user-tab-credentials = 帳號連結
user-tab-danger = 刪除帳戶
user-tab-profile-edit =
    .title = 編輯個人資料
user-tab-preferences-edit =
    .title = 編輯偏好設定
user-connected-accounts-label = 已連結帳號
provider-discord = { -discord }
provider-github = { -github }
provider-steam = { -steam }
user-timezone-label = 時區
user-locale-label = 語言

## Edit page
edit-title = 編輯
edit-avatar-label = 頭像
edit-display-name = 顯示名稱
edit-display-name-help = 最多 30 個字元，留空則顯示使用者名稱。
edit-save-profile = 儲存個人資料
edit-timezone-label = 時區
edit-timezone-use-browser = （依瀏覽器設定）
edit-locale = 語言
edit-locale-use-browser = （依瀏覽器設定）
edit-time-display = 時間顯示
edit-time-display-relative = 顯示相對時間（如「3天前」）
edit-save-preferences = 儲存偏好設定
edit-cancel = 取消

## Danger zone
account-delete-title = 刪除帳戶
account-delete-warning = 此操作無法復原。您所擁有的所有地圖資料也將被刪除。
account-delete-confirm-label = 請輸入使用者名稱以確認：
account-delete-button = 刪除我的帳戶

## Connected accounts
credential-connect-discord = 連結 { -discord }
credential-connect-github = 連結 { -github }
credential-connect-steam = 連結 { -steam }
credential-disconnect-discord = 解除連結 { -discord }
credential-disconnect-github = 解除連結 { -github }
credential-disconnect-steam = 解除連結 { -steam }
credential-last-hint = 至少需要一個已連結帳號。

## Success notices
profile-saved = 個人資料已儲存。
preferences-saved = 設定已儲存。
credential-disconnected = 帳號已解除連結。

## Errors
error-credential-conflict = 此帳號已連結至其他使用者。
error-credential-last = 至少需要一個已連結帳號。
error-profile-display-name-too-long = 顯示名稱不得超過 30 個字元。
error-profile-display-name-invalid-chars = 顯示名稱包含不允許的字元。
error-profile-avatar-invalid = 無法使用該頭像。請重新選擇圖片。

### Maps

## Map card
map-card-updated-at = { $date }

## Map notices
map-deletion-requested = 您的地圖已加入刪除佇列。可能會短暫顯示一段時間。

## Pagination
pagination-previous = 上一頁
pagination-next = 下一頁

### Upload

## Upload modal
upload-button = 上傳
upload-button-signed-out =
    .title = 登入後即可上傳地圖
upload-modal-title = 上傳 { -mapshot }
upload-instructions-folder = 請選取包含 <code data-l10n-name="filename">mapshot.json</code> 的<strong>資料夾</strong>。
upload-instructions-folder-path = { -mapshot } 的輸出資料夾（Steam 版）：
upload-copy-path-windows =
    .title = 複製路徑 — 在資料夾對話框中按 Ctrl+L 貼上
upload-copy-path-macos =
    .title = 複製路徑 — 在 Finder 對話框中按 ⌘⇧G 貼上
upload-copy-path-linux =
    .title = 複製路徑 — 在資料夾對話框中按 Ctrl+L 貼上
upload-instructions-folder-subfolder = 接著選取您的地圖與世代的子資料夾。例如：
upload-instructions-generations = 您可以上傳同一張地圖的不同世代。
upload-instructions-limits = 最多可上傳 { $count } 張圖片，每張不超過 { $max } KiB。
upload-select-folder = 選取資料夾
upload-cancel = 取消
upload-map-title = 地圖標題
upload-surfaces = 表面
upload-images = 圖片數量
upload-total-size = 總大小
upload-start = 開始上傳
upload-reselect-folder = 重新選取資料夾
upload-preparing = 正在準備 { $prepared } / { $total } 個檔案...
upload-progress = 正在上傳第 { $progress } / { $total } 個檔案...
upload-complete = 上傳完成！
upload-view-map = 查看地圖
upload-close = 關閉
upload-dismiss = 關閉
upload-error-no-images = 資料夾中沒有圖片（.jpg）。
upload-error-too-many-images = 圖片過多（{ $count } 張）。上限為 { $max } 張。
upload-error-image-too-large = { $file } 過大。每張圖片不得超過 { $max } KiB。
upload-error-limits = 無法取得上傳限制。
upload-error-not-found = 在選取的資料夾中未找到 mapshot.json。
upload-error-parse = 無法解析 mapshot.json。
upload-error-conflict = 此世代已上傳過。
upload-error-http = 上傳失敗（HTTP { $status }）。
upload-error-network = 網路錯誤，請確認連線後重試。
upload-error-urls-http = 無法取得上傳網址（HTTP { $status }）。
upload-error-urls-network = 取得上傳網址時發生網路錯誤。
upload-error-file = 上傳失敗：{ $details }
upload-error-finalize = 圖片已上傳，但完成處理失敗。
upload-error-finalize-network = 圖片已上傳，但完成處理時發生網路錯誤。
upload-verifying = 正在驗證 { $progress } / { $total } 個檔案...
upload-error-verify-http = 驗證失敗（HTTP { $status }）。
upload-error-verify-network = 驗證時發生網路錯誤。請確認連線後重試。

## How to upload
how-to-upload-button =
    .title = 上傳說明
how-to-upload-title = 上傳說明
how-to-upload-close = 關閉
how-to-upload-step1-heading = 1. 安裝 { -mapshot } mod
how-to-upload-step1-body = 從 { -factorio } 遊戲內的 mod 選單安裝 <a data-l10n-name="mapshot-link">{ -mapshot }</a>（{ -factorio } 2.1 請使用 <a data-l10n-name="mapshot-2-1-link">{ -mapshot } 2.1</a>），然後重新啟動遊戲。
how-to-upload-step2-heading = 2. 擷取地圖
how-to-upload-step2-open-console = 開啟遊戲內主控台並執行：
how-to-upload-step2-wait = 擷取期間遊戲可能暫時無回應，請等待其恢復正常。
how-to-upload-achievement-warning = 為避免影響成就，請勿在啟用 { -mapshot } 的狀態下儲存遊戲，擷取後請停用或解除安裝 { -mapshot }。
how-to-upload-step3-heading = 3. 上傳
how-to-upload-step3-click-upload = 點擊導覽列中的「上傳」。
how-to-upload-step3-select-folder = 點擊「選取資料夾」並選擇包含 <code data-l10n-name="filename">mapshot.json</code> 的子資料夾（請選擇資料夾，而非檔案本身）。
how-to-upload-step3-confirm = 為地圖設定標題並確認詳細資訊後，點擊「開始上傳」。
how-to-upload-step3-view = 上傳完成後，點擊「查看地圖」。
how-to-upload-tip = 您可以在不同遊戲刻上傳同一張地圖，每次上傳會成為獨立的世代，可在地圖檢視器中切換。

### Map Viewer

## Map viewer
map-layer-train-stations = 火車站
map-layer-tags = 標籤
map-layer-group-planets = 星球
map-layer-group-space-platforms = 太空平台
map-layer-group-other = 其他
map-control-box-zoom = 點擊後在地圖上繪製矩形以放大
map-control-zoom-in = 放大
map-control-zoom-out = 縮小
map-info-button =
    .title = 地圖資訊
map-name-edit-button =
    .title = 編輯地圖名稱
map-name-save-button =
    .title = 儲存
map-name-cancel-button =
    .title = 取消
map-delete-button =
    .title = 刪除地圖
map-delete-confirm-title = 刪除地圖
map-delete-confirm-message = 此地圖及其所有世代（包括目前正在檢視的世代）將被永久刪除。此操作無法復原。確定嗎？
map-delete-confirm-button = 刪除
map-delete-cancel-button = 取消

## Map errors
error-map-name-blank = 地圖名稱不得為空。
error-map-name-too-long = 地圖名稱不得超過 30 個字元。
error-map-name-invalid-chars = 地圖名稱包含不允許的字元。
error-too-many-images = 圖片過多。

## Map info modal
map-info-title = 地圖資訊
map-info-seed = 地圖種子
map-info-exchange = 地圖交換字串
map-info-exchange-show =
    .title = 顯示
map-info-copy =
    .title = 複製
map-info-exchange-hide =
    .title = 隱藏
map-info-tick = 刻
map-info-ticks-played = 已遊玩刻數
map-info-game-version = 遊戲版本
map-info-mods = Mod
map-info-mods-count = { $count } 個 mod
map-info-close = 關閉

## Share
share-x =
    .title = 分享至 X
share-bluesky =
    .title = 分享至 Bluesky
share-reddit =
    .title = 分享至 Reddit
share-copy-link =
    .title = 複製連結

### Avatar
avatar-change = 變更
avatar-remove = 移除
avatar-cancel = 取消
avatar-error-too-large-file-size = 檔案大小不得超過 5 MiB。
avatar-error-unsupported-type = 圖片必須為 JPEG、PNG 或 WebP 格式。
avatar-error-too-small-pixel-size = 圖片尺寸必須為 { $min }×{ $min } 像素以上。
avatar-error-too-large-pixel-size = 圖片尺寸必須為 { $max }×{ $max } 像素以下。
avatar-error-read = 無法讀取圖片。
avatar-error-remove-http = 移除頭像失敗（HTTP { $status }）。
avatar-error-network = 網路錯誤，請再試一次。
avatar-error-url-http = 無法取得上傳網址（HTTP { $status }）。
avatar-error-upload-http = 上傳失敗（HTTP { $status }）。
avatar-error-upload-network = 上傳時發生網路錯誤。
