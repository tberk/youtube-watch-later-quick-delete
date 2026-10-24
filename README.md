<div align="center">
  <img src="icons/icon-128.png" width="128" height="128" alt="Watch Later Quick Delete logo">

  <h1>Watch Later Quick Delete for YouTube</h1>

  <p>Remove videos from your YouTube <strong>Watch Later</strong> playlist with a single click.</p>

  <p>
    <a href="https://chromewebstore.google.com/detail/watch-later-quick-delete/lejcgdjekdikgfoofkjhmbabcgjnoklg"><img alt="Chrome Web Store version" src="https://img.shields.io/chrome-web-store/v/lejcgdjekdikgfoofkjhmbabcgjnoklg?label=Chrome%20Web%20Store&logo=googlechrome&logoColor=white"></a>
    <a href="https://chromewebstore.google.com/detail/watch-later-quick-delete/lejcgdjekdikgfoofkjhmbabcgjnoklg"><img alt="Chrome Web Store users" src="https://img.shields.io/chrome-web-store/users/lejcgdjekdikgfoofkjhmbabcgjnoklg"></a>
    <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-blue"></a>
  </p>

  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/screenshot-dark.png">
    <img alt="The ✕ button next to each video in the Watch Later playlist" src="docs/images/screenshot-light.png">
  </picture>
</div>

## ✨ Features

YouTube makes you open the **⋮** menu and pick **Remove from Watch later** for every video. This extension adds a **✕** button to each row that does it in one click.

- **One-click removal** – no menus.
- **Works in every language** – the remove option is found by its icon, not its text.
- **Theme aware** – matches YouTube's light and dark modes.
- **Private** – requests no permissions and collects no data. See [PRIVACY.md](PRIVACY.md).
- **Lightweight** – a few KB of plain JavaScript, no dependencies.

## 📦 Installation

### Chrome Web Store

[**Install from the Chrome Web Store**](https://chromewebstore.google.com/detail/watch-later-quick-delete/lejcgdjekdikgfoofkjhmbabcgjnoklg). Works in Chrome, Edge, Brave, Vivaldi, Opera and other Chromium browsers.

### From source

**Chromium browsers**

1. Clone the repository:
   ```bash
   git clone https://github.com/tberk/youtube-watch-later-quick-delete.git
   ```
2. Open `chrome://extensions` and turn on **Developer mode**.
3. Click **Load unpacked** and select the cloned folder.

**Firefox** (140 or later)

1. Open `about:debugging#/runtime/this-firefox`.
2. Click **Load Temporary Add-on…** and select `manifest.json`.

## 📖 Usage

1. Open your [Watch Later playlist](https://www.youtube.com/playlist?list=WL).
2. Click the **✕** next to a video's number.

The row fades out while the video is removed. If the ✕ shakes red instead, YouTube's menu didn't respond; remove the video with the **⋮** menu and please [report it](https://github.com/tberk/youtube-watch-later-quick-delete/issues/new?template=bug_report.yml).

## ⚙️ How it works

A content script adds the button to each `ytd-playlist-video-renderer` row on the Watch Later page. On click, it opens the row's own **⋮** menu (hidden from view), finds the item with the trash-can icon and clicks it. It makes no requests of its own, so YouTube handles the removal exactly as if you did it by hand.

This also means it depends on YouTube's page layout. When YouTube changes it, the extension may need an update.

## 🛠 Development

```
src/          content script and styles
icons/        extension icons
_locales/     translations
docs/images/  README screenshots
store/        store listing assets (not shipped)
scripts/      build scripts
```

Build the zip for store uploads (written to `dist/`):

```bash
./scripts/package.sh
```

### Releasing

1. Bump `version` in `manifest.json` and move the [Unreleased] notes in [CHANGELOG.md](CHANGELOG.md) under the new version.
2. Tag and push, for example `git tag v1.1.0 && git push --tags`. The release workflow attaches the zip to a GitHub release.
3. Upload that zip to the Chrome Web Store (and addons.mozilla.org).

### Translations

To add a language, copy `_locales/en/messages.json` to `_locales/<code>/messages.json` and translate the `message` values. Pull requests are welcome.

## 📄 License

[MIT](LICENSE)
