<div align="center">
  <img src="docs/images/cover.png" width="1280" alt="Watch Later Quick Delete for YouTube: remove videos from your YouTube Watch Later playlist in one click">

  <p>
    <a href="https://chromewebstore.google.com/detail/watch-later-quick-delete/lejcgdjekdikgfoofkjhmbabcgjnoklg"><img alt="Chrome Web Store version" src="https://img.shields.io/chrome-web-store/v/lejcgdjekdikgfoofkjhmbabcgjnoklg?label=Chrome%20Web%20Store&logo=googlechrome&logoColor=white"></a>
    <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-blue"></a>
  </p>

  <details>
    <summary>Screenshot</summary>
    <br>
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/images/screenshot-dark.png">
      <img alt="The ✕ button next to each video in the Watch Later playlist" src="docs/images/screenshot-light.png">
    </picture>
  </details>
</div>

YouTube makes you open the **⋮** menu and pick **Remove from Watch later** for every video. This extension adds a **✕** button to each row that does it in one click.

- **Works in every language**: the remove option is found by its icon, not its text.
- **Theme aware**: matches YouTube's light and dark modes.
- **Private**: no permissions, no data collected ([privacy policy](PRIVACY.md)).
- **Lightweight**: a few KB of plain JavaScript, no dependencies.

## Install

[**Get it from the Chrome Web Store**](https://chromewebstore.google.com/detail/watch-later-quick-delete/lejcgdjekdikgfoofkjhmbabcgjnoklg). Works in Chrome, Edge, Brave, Vivaldi, Opera and other Chromium browsers.

For Firefox (140+) or to run from source, see [CONTRIBUTING.md](CONTRIBUTING.md#development-setup).

## Usage

Open your [Watch Later playlist](https://www.youtube.com/playlist?list=WL) and click the **✕** next to a video.

The row fades out while the video is removed. If the ✕ shakes red instead, remove the video with the **⋮** menu and please [report it](https://github.com/tberk/youtube-watch-later-quick-delete/issues/new?template=bug_report.yml). The extension clicks YouTube's own menu for you, so YouTube layout changes can break it until it is updated.

## Contributing

Bug reports, fixes and translations are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
