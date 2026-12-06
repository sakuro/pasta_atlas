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
surface-nauvis = ナウヴィス
surface-vulcanus = ヴルカヌス
surface-gleba = グレバ
surface-fulgora = フルゴラ
surface-aquilo = アクィロ

## Errors
error-load-failed = データの読み込みに失敗しました。
error-session-ended = セッションが終了しました。もう一度ログインしてください。
error-unknown = エラーが発生しました。もう一度お試しください。
error-user-not-found = ユーザーが見つかりません。
error-map-not-found = マップが見つかりません。
error-page-not-found = ページが見つかりません。

### Navigation
nav-log-out = ログアウト
nav-log-in = ログイン
nav-log-in-discord = { -discord } でログイン
nav-log-in-github = { -github } でログイン
nav-log-in-steam = { -steam } でログイン
nav-about = このサイトについて
nav-privacy-policy = プライバシーポリシー
nav-terms-of-service = 利用規約

### Authentication

## Registration
registration-title = アカウントを作成
registration-username = ユーザー名
registration-username-help = 1〜15文字。英数字・ハイフン・アンダースコアが使用できます。先頭と末尾は英数字にしてください。
registration-terms-agree = 上記に同意します。
registration-submit = アカウントを作成する

## Registration errors
error-username-blank = ユーザー名を入力してください。
error-username-too-long = ユーザー名は15文字以内にしてください。
error-username-invalid-chars = ユーザー名には英数字・ハイフン・アンダースコアのみ使用でき、先頭と末尾は英数字にしてください。
error-username-reserved = そのユーザー名は使用できません。
error-username-taken = そのユーザー名はすでに使われています。
error-terms-required = 利用規約に同意してください。

### User Account

## User page
user-tab-maps = 最近のマップ
user-tab-profile = プロフィール
user-tab-preferences = 設定
user-tab-credentials = アカウント連携
user-tab-danger = アカウント削除
user-tab-profile-edit =
    .title = プロフィールを編集
user-tab-preferences-edit =
    .title = 設定を編集
user-connected-accounts-label = 連携済アカウント
provider-discord = { -discord }
provider-github = { -github }
provider-steam = { -steam }
user-timezone-label = タイムゾーン
user-locale-label = 言語

## Edit page
edit-title = 編集
edit-avatar-label = アバター
edit-display-name = 表示名
edit-display-name-help = 30文字以内。空欄にするとユーザー名が表示されます。
edit-save-profile = プロフィールを保存
edit-timezone-label = タイムゾーン
edit-timezone-use-browser = (ブラウザに従う)
edit-locale = 言語
edit-locale-use-browser = (ブラウザに従う)
edit-time-display = 時刻表示
edit-time-display-relative = 相対時刻で表示する（例：「3日前」）
edit-save-preferences = 設定を保存
edit-cancel = キャンセル

## Danger zone
account-delete-title = アカウントを削除する
account-delete-warning = この操作は取り消せません。所有する全ての地図データも削除されます。
account-delete-confirm-label = ユーザー名を入力して確認してください:
account-delete-button = アカウントを削除する

## Connected accounts
credential-connect-discord = { -discord } と連携する
credential-connect-github = { -github } と連携する
credential-connect-steam = { -steam } と連携する
credential-disconnect-discord = { -discord } の連携を解除
credential-disconnect-github = { -github } の連携を解除
credential-disconnect-steam = { -steam } の連携を解除
credential-last-hint = 少なくとも1つの連携済アカウントが必要です。

## Success notices
profile-saved = プロフィールを保存しました。
preferences-saved = 設定を保存しました。
credential-disconnected = アカウントの連携を解除しました。

## Errors
error-credential-conflict = そのアカウントはすでに別のユーザーに連携されています。
error-credential-last = 少なくとも1つの連携済アカウントが必要です。
error-profile-display-name-too-long = 表示名は30文字以内にしてください。
error-profile-display-name-invalid-chars = 表示名に使用できない文字が含まれています。
error-profile-avatar-invalid = アバターを設定できませんでした。画像をもう一度選んでください。

### Maps

## Map card
map-card-updated-at = { $date }

## Map notices
map-deletion-requested = マップの削除をリクエストしました。しばらく表示されたままになることがあります。

## Pagination
pagination-previous = 前へ
pagination-next = 次へ

### Upload

## Upload modal
upload-button = アップロード
upload-button-signed-out =
    .title = ログインすると地図をアップロードできます
upload-modal-title = { -mapshot } をアップロード
upload-instructions-folder = <code data-l10n-name="filename">mapshot.json</code> を含む<strong>フォルダー</strong>を選択してください。
upload-instructions-folder-path = { -mapshot } の出力フォルダー (Steam の場合):
upload-copy-path-windows =
    .title = パスをコピー — フォルダーダイアログで Ctrl+L を押して貼り付け
upload-copy-path-macos =
    .title = パスをコピー — Finder ダイアログで ⌘⇧G を押して貼り付け
upload-copy-path-linux =
    .title = パスをコピー — フォルダーダイアログで Ctrl+L を押して貼り付け
upload-instructions-folder-subfolder = 続いてマップと世代のサブフォルダーを選択してください。例:
upload-instructions-generations = 既存マップの異なる世代もアップロードできます。
upload-instructions-limits = 画像は { $count } 枚まで、1枚あたり { $max } KiB までアップロードできます。
upload-select-folder = フォルダーを選択
upload-cancel = キャンセル
upload-map-title = マップタイトル
upload-surfaces = サーフィス
upload-images = 画像数
upload-total-size = 合計サイズ
upload-start = アップロード開始
upload-reselect-folder = フォルダーを選び直す
upload-preparing = { $prepared } / { $total } ファイルの準備中...
upload-progress = { $progress } / { $total } ファイルをアップロード中...
upload-complete = アップロード完了！
upload-view-map = マップを表示
upload-close = 閉じる
upload-dismiss = 閉じる
upload-error-no-images = フォルダに画像（.jpg）がありません。
upload-error-too-many-images = 画像が多すぎます（{ $count }枚）。上限は { $max } 枚です。
upload-error-image-too-large = { $file } が大きすぎます。画像1枚あたり { $max } KiB までです。
upload-error-limits = アップロード上限の取得に失敗しました。
upload-error-not-found = 選択したフォルダーに mapshot.json が見つかりませんでした。
upload-error-parse = mapshot.json の解析に失敗しました。
upload-error-conflict = この世代はすでにアップロード済みです。
upload-error-http = アップロードに失敗しました(HTTP { $status })。
upload-error-network = ネットワークエラー。接続を確認してください。
upload-error-urls-http = アップロード URL の取得に失敗しました(HTTP { $status })。
upload-error-urls-network = アップロード URL の取得中にネットワークエラーが発生しました。
upload-error-file = アップロードに失敗しました: { $details }
upload-error-finalize = 画像のアップロードは完了しましたが、完了処理に失敗しました。
upload-error-finalize-network = 画像のアップロードは完了しましたが、完了処理中にネットワークエラーが発生しました。
upload-verifying = { $progress } / { $total } ファイルを検証中...
upload-error-verify-http = 検証に失敗しました（HTTP { $status }）。
upload-error-verify-network = 検証中にネットワークエラーが発生しました。接続を確認して再度お試しください。

## How to upload
how-to-upload-button =
    .title = アップロード方法
how-to-upload-title = アップロード方法
how-to-upload-close = 閉じる
how-to-upload-step1-heading = 1. { -mapshot } mod を導入する
how-to-upload-step1-body = { -factorio } のゲーム内 mod メニューから <a data-l10n-name="mapshot-link">{ -mapshot }</a> ({ -factorio } 2.1 では <a data-l10n-name="mapshot-2-1-link">{ -mapshot } 2.1</a>) をインストールし、ゲームを再起動してください。
how-to-upload-step2-heading = 2. マップを撮影する
how-to-upload-step2-open-console = ゲーム内コンソールを開き、次のコマンドを実行してください:
how-to-upload-step2-wait = 撮影中はゲームが一時的に応答しなくなります — 完了するまでお待ちください。
how-to-upload-achievement-warning = 実績への影響を避けたい場合は、{ -mapshot } を有効にした状態でゲームデータを保存せず、撮影後に無効化またはアンインストールしてください。
how-to-upload-step3-heading = 3. アップロードする
how-to-upload-step3-click-upload = ナビゲーションバーの「アップロード」をクリックします。
how-to-upload-step3-select-folder = 「フォルダーを選択」をクリックし、<code data-l10n-name="filename">mapshot.json</code> を含むサブフォルダーを選択します（ファイル自体ではなくフォルダーを選択してください）。
how-to-upload-step3-confirm = マップにタイトルを付け、内容を確認し、「アップロード開始」をクリックします。
how-to-upload-step3-view = アップロードが完了したら「マップを表示」をクリックします。
how-to-upload-tip = 同じマップを異なるゲームティックでアップロードできます。各アップロードは個別の「世代」となり、マップビューアーで切り替えられます。

### Map Viewer

## Map viewer
map-layer-train-stations = 列車の駅
map-layer-tags = タグ
map-layer-group-planets = 惑星
map-layer-group-space-platforms = 宇宙プラットフォーム
map-layer-group-other = その他
map-control-box-zoom = クリックして地図上に矩形を描くとズームします
map-control-zoom-in = ズームイン
map-control-zoom-out = ズームアウト
map-info-button =
    .title = マップ情報
map-name-edit-button =
    .title = マップ名を編集
map-name-save-button =
    .title = 保存
map-name-cancel-button =
    .title = キャンセル
map-delete-button =
    .title = マップを削除
map-delete-confirm-title = マップを削除
map-delete-confirm-message = このマップと、表示中の世代を含むすべての世代が完全に削除されます。この操作は取り消せません。よろしいですか？
map-delete-confirm-button = 削除
map-delete-cancel-button = キャンセル

## Map errors
error-map-name-blank = マップ名を入力してください。
error-map-name-too-long = マップ名は30文字以内にしてください。
error-map-name-invalid-chars = マップ名に使用できない文字が含まれています。
error-too-many-images = 画像が多すぎます。

## Map info modal
map-info-title = マップ情報
map-info-seed = マップシード
map-info-exchange = マップ交換文字列
map-info-exchange-show =
    .title = 表示
map-info-copy =
    .title = コピー
map-info-exchange-hide =
    .title = 非表示
map-info-tick = 撮影ティック
map-info-ticks-played = 経過ティック数
map-info-game-version = ゲームバージョン
map-info-mods = Mod
map-info-mods-count = { $count } 個の mod
map-info-close = 閉じる

## Share
share-x =
    .title = X でシェア
share-bluesky =
    .title = Bluesky でシェア
share-reddit =
    .title = Reddit でシェア
share-copy-link =
    .title = リンクをコピー

### Avatar
avatar-change = 変更
avatar-remove = 削除
avatar-cancel = キャンセル
avatar-error-too-large-file-size = ファイルサイズは 5 MiB 以下にしてください。
avatar-error-unsupported-type = 画像は JPEG、PNG、WebP のいずれかにしてください。
avatar-error-too-small-pixel-size = 画像は { $min }×{ $min } ピクセル以上にしてください。
avatar-error-too-large-pixel-size = 画像は { $max }×{ $max } ピクセル以下にしてください。
avatar-error-read = 画像の読み込みに失敗しました。
avatar-error-remove-http = アバターの削除に失敗しました(HTTP { $status })。
avatar-error-network = ネットワークエラー。再度お試しください。
avatar-error-url-http = アップロード URL の取得に失敗しました(HTTP { $status })。
avatar-error-upload-http = アップロードに失敗しました(HTTP { $status })。
avatar-error-upload-network = アップロード中にネットワークエラーが発生しました。
