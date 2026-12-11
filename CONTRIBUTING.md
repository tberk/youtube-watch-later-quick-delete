# Contributing

Thanks for helping out! Bug reports, fixes and translations are all welcome.

## Reporting bugs

Most breakages come from YouTube changing its page layout. Please use the
[bug report template](https://github.com/tberk/youtube-watch-later-quick-delete/issues/new?template=bug_report.yml)
so we know your extension version, browser and YouTube language.

## Development setup

There is no build step and there are no dependencies. Load the folder as an
unpacked extension:

- **Chromium**: open `chrome://extensions`, turn on **Developer mode**, click
  **Load unpacked** and select the repository folder.
- **Firefox** (140+): open `about:debugging#/runtime/this-firefox`, click
  **Load Temporary Add-on…** and select `manifest.json`.

Reload the extension and the YouTube tab after each change, then test on your
[Watch Later playlist](https://www.youtube.com/playlist?list=WL).

```
src/          content script and styles
icons/        extension icons
_locales/     translations
docs/images/  README screenshots
store/        store listing assets (not shipped)
scripts/      build scripts
```

## How it works

`src/content.js` adds a ✕ button to each `ytd-playlist-video-renderer` row on
the Watch Later page. On click it opens the row's own **⋮** menu (hidden from
view), finds the item with the trash-can icon and clicks it. Matching the icon
rather than the label keeps it working in every language.

The extension makes no network requests and requests no permissions. Changes
must keep it that way; see [PRIVACY.md](PRIVACY.md).

When YouTube changes its markup, the fix is usually an extra entry in
`TRASH_ICON_PATHS`, `MENU_ITEM_SELECTOR` or `MENU_BUTTON_SELECTOR`. Add new
variants alongside the old ones rather than replacing them, since YouTube
rolls out layouts gradually.

## Checks

CI ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) runs on every pull
request. To run the same checks locally (needs Node.js and `jq`):

```bash
node --check src/content.js
for f in manifest.json _locales/*/messages.json; do jq empty "$f"; done
npx --yes web-ext@8 lint --self-hosted --ignore-files 'docs/**' 'store/**' 'scripts/**'
./scripts/package.sh
```

Before opening a pull request, also check by hand in Chrome and Firefox, in
YouTube's light and dark themes.

## Pull requests

- Keep each pull request focused on one change.
- Follow [`.editorconfig`](.editorconfig) (2-space indent, LF line endings).
- Use [Conventional Commits](https://www.conventionalcommits.org/) for commit
  messages, e.g. `fix(content): …`, `feat(i18n): …`, `docs: …`.
- Add user-facing changes under `[Unreleased]` in [CHANGELOG.md](CHANGELOG.md).
- Any new user-visible text goes in `_locales/*/messages.json`, not in code.

## Translations

Copy `_locales/en/messages.json` to `_locales/<code>/messages.json` (see the
[supported locale codes](https://developer.chrome.com/docs/extensions/reference/api/i18n#locales))
and translate the `message` values. Leave the keys and `description` fields as
they are.

Optionally, also translate the store description: copy
[`store/listings/en.txt`](store/listings/en.txt) to
`store/listings/<code>.txt`.

## Releasing

For maintainers:

1. Bump `version` in `manifest.json` and move the `[Unreleased]` notes in
   [CHANGELOG.md](CHANGELOG.md) under the new version.
2. Commit as `chore(release): x.y.z`, then tag and push:
   `git tag vx.y.z && git push --follow-tags`. The release workflow checks the
   tag matches the manifest and attaches the zip to a GitHub release.
3. Upload that zip to the Chrome Web Store and addons.mozilla.org.
