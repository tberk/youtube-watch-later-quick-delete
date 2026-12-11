# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.2.1] - 2026-12-11

### Changed
- New icon.

## [1.2.0] - 2026-12-11

### Added
- German, Japanese, Spanish, French, Brazilian Portuguese, Simplified Chinese, Ukrainian, Russian, Hindi, Indonesian and Korean translations.

## [1.1.0] - 2026-10-25

### Added
- Firefox support.
- English and Turkish translations.
- 16, 32 and 48px icons.
- Rows fade while a video is being removed; the button flags failures.
- Keyboard focus styles and an accessible label on the button.

### Changed
- Waits for YouTube's menu to load instead of a fixed 100ms delay, so removal works on slower machines.
- The action menu no longer flashes on screen while removing.
- Recognizes both old and new YouTube menu layouts and trash icons.
- Lower CPU usage while scrolling YouTube.

### Fixed
- The button could appear on playlists whose ID merely starts with `WL`.
- A menu item without icon path data could crash the script.

## [1.0.2] - 2026-01-13

### Changed
- Find the remove item by its trash icon, so it works in every YouTube language.

## [1.0.1] - 2026-01-13

### Fixed
- Buttons now appear when navigating to Watch Later without a full page load.

## [1.0.0] - 2026-01-13

- Initial release.

[Unreleased]: https://github.com/tberk/youtube-watch-later-quick-delete/compare/v1.2.1...HEAD
[1.2.1]: https://github.com/tberk/youtube-watch-later-quick-delete/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/tberk/youtube-watch-later-quick-delete/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/tberk/youtube-watch-later-quick-delete/compare/v1.0.2...v1.1.0
[1.0.2]: https://github.com/tberk/youtube-watch-later-quick-delete/releases/tag/v1.0.2
[1.0.1]: https://github.com/tberk/youtube-watch-later-quick-delete/releases/tag/v1.0.1
[1.0.0]: https://github.com/tberk/youtube-watch-later-quick-delete/releases/tag/v1.0.0
