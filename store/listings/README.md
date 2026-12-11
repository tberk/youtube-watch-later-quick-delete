# Store listings

Detailed descriptions for the Chrome Web Store and addons.mozilla.org, one
plain-text file per locale. `en.txt` is the source; keep the others in step
with it.

Both stores take each field per language:

| Field       | Chrome Web Store                                   | addons.mozilla.org                       |
| ----------- | -------------------------------------------------- | ---------------------------------------- |
| Name        | `extName` from `_locales/<code>/messages.json`     | same                                     |
| Summary     | `extDescription`, read from the package            | paste `extDescription`                   |
| Description | paste `<code>.txt` (Store listing → language menu) | paste `<code>.txt` (Edit Product Page)   |

Screenshots and the promo logo are in [`store/`](..). The promo logo and the
promo tiles in [`store/promo/`](../promo) are rendered from their sources with
`./scripts/images.sh`.
