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
surface-nauvis = 新地星
surface-vulcanus = 祝融星
surface-gleba = 句芒星
surface-fulgora = 雷神星
surface-aquilo = 玄冥星

## Errors
error-load-failed = 数据加载失败。
error-session-ended = 会话已结束，请重新登录。
error-unknown = 出现错误，请重试。
error-user-not-found = 找不到该用户。
error-map-not-found = 找不到该地图。
error-page-not-found = 找不到该页面。

### Navigation
nav-log-out = 退出登录
nav-log-in = 登录
nav-log-in-discord = 通过 { -discord } 登录
nav-log-in-github = 通过 { -github } 登录
nav-log-in-steam = 通过 { -steam } 登录
nav-about = 关于
nav-privacy-policy = 隐私政策
nav-terms-of-service = 服务条款

### Authentication

## Registration
registration-title = 创建账号
registration-username = 用户名
registration-username-help = 1–15 个字符，可使用英文字母、数字、连字符和下划线，首尾必须为英文字母或数字。
registration-terms-agree = 我同意以上内容。
registration-submit = 创建账号

## Registration errors
error-username-blank = 请输入用户名。
error-username-too-long = 用户名不得超过 15 个字符。
error-username-invalid-chars = 用户名只能包含英文字母、数字、连字符和下划线，且首尾必须为英文字母或数字。
error-username-reserved = 该用户名已被保留。
error-username-taken = 该用户名已被占用。
error-terms-required = 请同意服务条款。

### User Account

## User page
user-tab-maps = 最近的地图
user-tab-profile = 个人资料
user-tab-preferences = 偏好设置
user-tab-credentials = 账号关联
user-tab-danger = 删除账户
user-tab-profile-edit =
    .title = 编辑个人资料
user-tab-preferences-edit =
    .title = 编辑偏好设置
user-connected-accounts-label = 已关联账号
provider-discord = { -discord }
provider-github = { -github }
provider-steam = { -steam }
user-timezone-label = 时区
user-locale-label = 语言

## Edit page
edit-title = 编辑
edit-avatar-label = 头像
edit-display-name = 显示名称
edit-display-name-help = 最多 30 个字符，留空则显示用户名。
edit-save-profile = 保存个人资料
edit-timezone-label = 时区
edit-timezone-use-browser = （使用浏览器设置）
edit-locale = 语言
edit-locale-use-browser = （使用浏览器设置）
edit-time-display = 时间显示
edit-time-display-relative = 使用相对时间（如"3天前"）
edit-save-preferences = 保存偏好设置
edit-cancel = 取消

## Danger zone
account-delete-title = 删除账户
account-delete-warning = 此操作不可撤销。您拥有的所有地图数据也将被删除。
account-delete-confirm-label = 请输入用户名以确认：
account-delete-button = 删除我的账户

## Connected accounts
credential-connect-discord = 关联 { -discord }
credential-connect-github = 关联 { -github }
credential-connect-steam = 关联 { -steam }
credential-disconnect-discord = 取消关联 { -discord }
credential-disconnect-github = 取消关联 { -github }
credential-disconnect-steam = 取消关联 { -steam }
credential-last-hint = 至少需要一个已关联账号。

## Success notices
profile-saved = 个人资料已保存。
preferences-saved = 设置已保存。
credential-disconnected = 账号已解绑。

## Errors
error-credential-conflict = 该账号已关联至其他用户。
error-credential-last = 至少需要一个已关联账号。
error-profile-display-name-too-long = 显示名称不得超过 30 个字符。
error-profile-display-name-invalid-chars = 显示名称包含不允许的字符。
error-profile-avatar-invalid = 无法使用该头像。请重新选择图片。

### Maps

## Map card
map-card-updated-at = { $date }

## Map notices
map-deletion-requested = 您的地图已加入删除队列。可能会短暂显示一段时间。

## Pagination
pagination-previous = 上一页
pagination-next = 下一页

### Upload

## Upload modal
upload-button = 上传
upload-button-signed-out =
    .title = 登录后即可上传地图
upload-modal-title = 上传 { -mapshot }
upload-instructions-folder = 请选择包含 <code data-l10n-name="filename">mapshot.json</code> 的<strong>文件夹</strong>。
upload-instructions-folder-path = { -mapshot } 的输出文件夹（Steam 版）：
upload-copy-path-windows =
    .title = 复制路径 — 在文件夹对话框中按 Ctrl+L 粘贴
upload-copy-path-macos =
    .title = 复制路径 — 在 Finder 对话框中按 ⌘⇧G 粘贴
upload-copy-path-linux =
    .title = 复制路径 — 在文件夹对话框中按 Ctrl+L 粘贴
upload-instructions-folder-subfolder = 接着选择您的地图与世代的子文件夹。例如：
upload-instructions-generations = 您可以上传同一张地图的不同世代。
upload-instructions-limits = 最多可上传 { $count } 张图片，每张不超过 { $max } KiB。
upload-select-folder = 选择文件夹
upload-cancel = 取消
upload-map-title = 地图标题
upload-surfaces = 表面
upload-images = 图片数量
upload-total-size = 总大小
upload-start = 开始上传
upload-reselect-folder = 重新选择文件夹
upload-preparing = 正在准备 { $prepared } / { $total } 个文件...
upload-progress = 正在上传第 { $progress } / { $total } 个文件...
upload-complete = 上传完成！
upload-view-map = 查看地图
upload-close = 关闭
upload-dismiss = 关闭
upload-error-no-images = 文件夹中没有图片（.jpg）。
upload-error-too-many-images = 图片过多（{ $count } 张）。上限为 { $max } 张。
upload-error-image-too-large = { $file } 过大。每张图片不得超过 { $max } KiB。
upload-error-limits = 无法获取上传限制。
upload-error-not-found = 在选择的文件夹中未找到 mapshot.json。
upload-error-parse = 无法解析 mapshot.json。
upload-error-conflict = 此世代已上传过。
upload-error-http = 上传失败（HTTP { $status }）。
upload-error-network = 网络错误，请检查连接后重试。
upload-error-urls-http = 无法获取上传地址（HTTP { $status }）。
upload-error-urls-network = 获取上传地址时发生网络错误。
upload-error-file = 上传失败：{ $details }
upload-error-finalize = 图片已上传，但完成处理失败。
upload-error-finalize-network = 图片已上传，但完成处理时发生网络错误。
upload-verifying = 正在验证 { $progress } / { $total } 个文件...
upload-error-verify-http = 验证失败（HTTP { $status }）。
upload-error-verify-network = 验证时发生网络错误。请检查您的连接后重试。

## How to upload
how-to-upload-button =
    .title = 上传说明
how-to-upload-title = 上传说明
how-to-upload-close = 关闭
how-to-upload-step1-heading = 1. 安装 { -mapshot } mod
how-to-upload-step1-body = 从 { -factorio } 游戏内的 mod 菜单安装 <a data-l10n-name="mapshot-link">{ -mapshot }</a>（{ -factorio } 2.1 请使用 <a data-l10n-name="mapshot-2-1-link">{ -mapshot } 2.1</a>），然后重启游戏。
how-to-upload-step2-heading = 2. 截取地图
how-to-upload-step2-open-console = 打开游戏内控制台并运行：
how-to-upload-step2-wait = 截取期间游戏可能暂时无响应，请等待其恢复正常。
how-to-upload-achievement-warning = 为避免影响成就，请勿在启用 { -mapshot } 的状态下保存游戏，截取后请禁用或卸载 { -mapshot }。
how-to-upload-step3-heading = 3. 上传
how-to-upload-step3-click-upload = 点击导航栏中的"上传"。
how-to-upload-step3-select-folder = 点击"选择文件夹"并选择包含 <code data-l10n-name="filename">mapshot.json</code> 的子文件夹（请选择文件夹，而非文件本身）。
how-to-upload-step3-confirm = 为地图设置标题并确认详细信息后，点击"开始上传"。
how-to-upload-step3-view = 上传完成后，点击"查看地图"。
how-to-upload-tip = 您可以在不同游戏刻上传同一张地图，每次上传会成为独立的世代，可在地图查看器中切换。

### Map Viewer

## Map viewer
map-layer-train-stations = 火车站
map-layer-tags = 标签
map-layer-group-planets = 星球
map-layer-group-space-platforms = 太空平台
map-layer-group-other = 其他
map-control-box-zoom = 点击后在地图上绘制矩形以放大
map-control-zoom-in = 放大
map-control-zoom-out = 缩小
map-info-button =
    .title = 地图信息
map-name-edit-button =
    .title = 编辑地图名称
map-name-save-button =
    .title = 保存
map-name-cancel-button =
    .title = 取消
map-delete-button =
    .title = 删除地图
map-delete-confirm-title = 删除地图
map-delete-confirm-message = 此地图及其所有世代（包括当前正在查看的世代）将被永久删除。此操作不可撤销。确定吗？
map-delete-confirm-button = 删除
map-delete-cancel-button = 取消

## Map errors
error-map-name-blank = 地图名称不能为空。
error-map-name-too-long = 地图名称不得超过 30 个字符。
error-map-name-invalid-chars = 地图名称包含不允许的字符。
error-too-many-images = 图片过多。

## Map info modal
map-info-title = 地图信息
map-info-seed = 地图种子
map-info-exchange = 地图交换字符串
map-info-exchange-show =
    .title = 显示
map-info-copy =
    .title = 复制
map-info-exchange-hide =
    .title = 隐藏
map-info-tick = 刻
map-info-ticks-played = 已游玩刻数
map-info-game-version = 游戏版本
map-info-mods = Mod
map-info-mods-count = { $count } 个 mod
map-info-close = 关闭

## Share
share-x =
    .title = 分享至 X
share-bluesky =
    .title = 分享至 Bluesky
share-reddit =
    .title = 分享至 Reddit
share-copy-link =
    .title = 复制链接

### Avatar
avatar-change = 更换
avatar-remove = 删除
avatar-cancel = 取消
avatar-error-too-large-file-size = 文件大小不得超过 5 MiB。
avatar-error-unsupported-type = 图片必须为 JPEG、PNG 或 WebP 格式。
avatar-error-too-small-pixel-size = 图片尺寸必须为 { $min }×{ $min } 像素以上。
avatar-error-too-large-pixel-size = 图片尺寸必须为 { $max }×{ $max } 像素以下。
avatar-error-read = 无法读取图片。
avatar-error-remove-http = 删除头像失败（HTTP { $status }）。
avatar-error-network = 网络错误，请重试。
avatar-error-url-http = 无法获取上传地址（HTTP { $status }）。
avatar-error-upload-http = 上传失败（HTTP { $status }）。
avatar-error-upload-network = 上传时发生网络错误。
