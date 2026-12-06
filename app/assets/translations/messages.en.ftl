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
surface-nauvis = Nauvis
surface-vulcanus = Vulcanus
surface-gleba = Gleba
surface-fulgora = Fulgora
surface-aquilo = Aquilo

## Errors
error-load-failed = Failed to load data.
error-session-ended = Your session has ended. Please sign in again.
error-unknown = Something went wrong. Please try again.
error-user-not-found = User not found.
error-map-not-found = Map not found.
error-page-not-found = Page not found.

### Navigation
nav-log-out = Log out
nav-log-in = Log in
nav-log-in-discord = Log in with { -discord }
nav-log-in-github = Log in with { -github }
nav-log-in-steam = Log in with { -steam }
nav-about = About
nav-privacy-policy = Privacy Policy
nav-terms-of-service = Terms of Service

### Authentication

## Registration
registration-title = Create your account
registration-username = Username
registration-username-help = 1–15 characters. Letters, numbers, hyphens, and underscores. Must start and end with a letter or number.
registration-terms-agree = I agree to the above.
registration-submit = Create account

## Registration errors
error-username-blank = Username must not be empty.
error-username-too-long = Username must be 15 characters or fewer.
error-username-invalid-chars = Username may only contain letters, numbers, hyphens, and underscores, and must start and end with a letter or number.
error-username-reserved = That username is reserved.
error-username-taken = That username is already taken.
error-terms-required = Please agree to the terms of service.

### User Account

## User page
user-tab-maps = Recent Maps
user-tab-profile = Profile
user-tab-preferences = Preferences
user-tab-credentials = Connections
user-tab-danger = Delete Account
user-tab-profile-edit =
    .title = Edit profile
user-tab-preferences-edit =
    .title = Edit preferences
user-connected-accounts-label = Connected Accounts
provider-discord = { -discord }
provider-github = { -github }
provider-steam = { -steam }
user-timezone-label = Timezone
user-locale-label = Locale

## Edit page
edit-title = Edit
edit-avatar-label = Avatar
edit-display-name = Display name
edit-display-name-help = Up to 30 characters. Leave blank to use your username.
edit-save-profile = Save Profile
edit-timezone-label = Timezone
edit-timezone-use-browser = (Use browser)
edit-locale = Locale
edit-locale-use-browser = (Use browser)
edit-time-display = Time display
edit-time-display-relative = Show relative timestamps (e.g. "3 days ago")
edit-save-preferences = Save Preferences
edit-cancel = Cancel

## Danger zone
account-delete-title = Delete Account
account-delete-warning = This action cannot be undone. All maps you own will also be deleted.
account-delete-confirm-label = Type your username to confirm:
account-delete-button = Delete My Account

## Connected accounts
credential-connect-discord = Connect with { -discord }
credential-connect-github = Connect with { -github }
credential-connect-steam = Connect with { -steam }
credential-disconnect-discord = Disconnect { -discord }
credential-disconnect-github = Disconnect { -github }
credential-disconnect-steam = Disconnect { -steam }
credential-last-hint = At least one connected account is required.

## Success notices
profile-saved = Profile saved.
preferences-saved = Preferences saved.
credential-disconnected = Account disconnected.

## Errors
error-credential-conflict = That account is already linked to another user.
error-credential-last = At least one connected account is required.
error-profile-display-name-too-long = Display name must be 30 characters or fewer.
error-profile-display-name-invalid-chars = Display name contains disallowed characters.
error-profile-avatar-invalid = The avatar could not be used. Choose the image again.

### Maps

## Map card
map-card-updated-at = { $date }

## Map notices
map-deletion-requested = Your map has been queued for deletion. It may remain visible for a short time.

## Pagination
pagination-previous = Previous
pagination-next = Next

### Upload

## Upload modal
upload-button = Upload
upload-button-signed-out =
    .title = Sign in to upload maps
upload-modal-title = Upload { -mapshot }
upload-instructions-folder = Select the <strong>folder</strong> containing <code data-l10n-name="filename">mapshot.json</code>.
upload-instructions-folder-path = { -mapshot } output folder (for Steam):
upload-copy-path-windows =
    .title = Copy path — paste in folder dialog (Ctrl+L)
upload-copy-path-macos =
    .title = Copy path — paste in Finder dialog (⌘⇧G)
upload-copy-path-linux =
    .title = Copy path — paste in folder dialog (Ctrl+L)
upload-instructions-folder-subfolder = Then select the subfolder for your map and generation, e.g.:
upload-instructions-generations = You can upload different generations of an existing map.
upload-instructions-limits = Up to { $count } images, each { $max } KiB or smaller.
upload-select-folder = Select Folder
upload-cancel = Cancel
upload-map-title = Map title
upload-surfaces = Surfaces
upload-images = Images
upload-total-size = Total size
upload-start = Start Upload
upload-reselect-folder = Change Folder
upload-preparing = Preparing { $prepared } / { $total } files...
upload-progress = Uploading { $progress } / { $total } files...
upload-complete = Upload complete!
upload-view-map = View Map
upload-close = Close
upload-dismiss = Dismiss
upload-error-no-images = The folder contains no images (.jpg).
upload-error-too-many-images = Too many images ({ $count }). The maximum is { $max }.
upload-error-image-too-large = { $file } is too large. Each image must be { $max } KiB or smaller.
upload-error-limits = Failed to load the upload limits.
upload-error-not-found = mapshot.json was not found in the selected folder.
upload-error-parse = Failed to parse mapshot.json.
upload-error-conflict = This generation has already been uploaded.
upload-error-http = Upload failed (HTTP { $status }).
upload-error-network = Network error. Please check your connection and try again.
upload-error-urls-http = Failed to get upload URLs (HTTP { $status }).
upload-error-urls-network = Network error getting upload URLs.
upload-error-file = Failed to upload: { $details }
upload-error-finalize = Images uploaded, but finalization failed.
upload-error-finalize-network = Images uploaded, but network error during finalization.
upload-verifying = Verifying { $progress } / { $total } files...
upload-error-verify-http = Verification failed (HTTP { $status }).
upload-error-verify-network = Network error during verification. Please check your connection and try again.

## How to upload
how-to-upload-button =
    .title = How to upload
how-to-upload-title = How to upload
how-to-upload-close = Close
how-to-upload-step1-heading = 1. Install the { -mapshot } mod
how-to-upload-step1-body = Install <a data-l10n-name="mapshot-link">{ -mapshot }</a> (or <a data-l10n-name="mapshot-2-1-link">{ -mapshot } 2.1</a> for { -factorio } 2.1) from { -factorio }'s in-game mod menu and restart the game.
how-to-upload-step2-heading = 2. Capture your map
how-to-upload-step2-open-console = Open the in-game console and run:
how-to-upload-step2-wait = The game may appear unresponsive while { -mapshot } is working — wait until it returns to normal.
how-to-upload-achievement-warning = To avoid affecting achievements, do not save your game while { -mapshot } is enabled. Disable or uninstall { -mapshot } after capturing.
how-to-upload-step3-heading = 3. Upload
how-to-upload-step3-click-upload = Click "Upload" in the navigation bar.
how-to-upload-step3-select-folder = Click "Select Folder" and select the subfolder containing <code data-l10n-name="filename">mapshot.json</code> (not the file itself).
how-to-upload-step3-confirm = Give the map a title and check the details, then click "Start Upload".
how-to-upload-step3-view = When the upload completes, click "View Map".
how-to-upload-tip = You can upload the same map at different game ticks — each upload becomes a separate generation you can switch between in the map viewer.

### Map Viewer

## Map viewer
map-layer-train-stations = Train stations
map-layer-tags = Tags
map-layer-group-planets = Planets
map-layer-group-space-platforms = Space platforms
map-layer-group-other = Other
map-control-box-zoom = Click, then draw a rectangle on the map to zoom in
map-control-zoom-in = Zoom in
map-control-zoom-out = Zoom out
subsurface-name = [entity=huge-rock] { $planet } subsurface level { $level }
map-info-button =
    .title = Map info
map-name-edit-button =
    .title = Edit map name
map-name-save-button =
    .title = Save
map-name-cancel-button =
    .title = Cancel
map-delete-button =
    .title = Delete map
map-delete-confirm-title = Delete map
map-delete-confirm-message = This map and all of its generations, including the one you are viewing, will be permanently deleted. This action cannot be undone. Are you sure?
map-delete-confirm-button = Delete
map-delete-cancel-button = Cancel

## Map errors
error-map-name-blank = Map name must not be empty.
error-map-name-too-long = Map name must be 30 characters or fewer.
error-map-name-invalid-chars = Map name contains disallowed characters.
error-too-many-images = Too many images.

## Map info modal
map-info-title = Map Info
map-info-seed = Map seed
map-info-exchange = Map exchange
map-info-exchange-show =
    .title = Show
map-info-copy =
    .title = Copy
map-info-exchange-hide =
    .title = Hide
map-info-tick = Tick
map-info-ticks-played = Ticks played
map-info-game-version = Game version
map-info-mods = Mods
map-info-mods-count =
    { $count ->
        [one] { $count } mod
       *[other] { $count } mods
    }
map-info-close = Close

## Share
share-x =
    .title = Share on X
share-bluesky =
    .title = Share on Bluesky
share-reddit =
    .title = Share on Reddit
share-copy-link =
    .title = Copy link

### Avatar
avatar-change = Change
avatar-remove = Remove
avatar-cancel = Cancel
avatar-error-too-large-file-size = File must be 5 MiB or smaller.
avatar-error-unsupported-type = Image must be JPEG, PNG or WebP.
avatar-error-too-small-pixel-size = Image must be { $min }×{ $min } or larger.
avatar-error-too-large-pixel-size = Image must be { $max }×{ $max } or smaller.
avatar-error-read = Failed to read image.
avatar-error-remove-http = Failed to remove avatar (HTTP { $status }).
avatar-error-network = Network error. Please try again.
avatar-error-url-http = Failed to get upload URL (HTTP { $status }).
avatar-error-upload-http = Upload failed (HTTP { $status }).
avatar-error-upload-network = Network error during upload.
