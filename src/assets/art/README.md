# CTHULHU POKER art assets

These assets were derived from `login.png` and `homepage.png` for rebuilding the UI with live Vue content.

| File | Alpha | Intended use |
| --- | --- | --- |
| `login-background-clean.png` | No | Full-page login environment background |
| `home-hero-clean.png` | No | Homepage hero environment background |
| `login-panel-frame.png` | Yes | Tall login panel and ornamental border |
| `logo-plaque-frame.png` | Yes | Blank plaque behind live `CTHULHU POKER` text |
| `gothic-button-frame.png` | Yes | Blank scalable button art behind live labels |
| `feature-cosmic.png` | Yes | Cosmic Horror Poker feature illustration |
| `feature-sanity.png` | Yes | Sanity Is Your Currency feature illustration |
| `feature-mythos.png` | Yes | Unveil the Mythos feature illustration |

## Composition notes

- Render all copy, form controls, validation messages, and button labels as live HTML.
- Use `login-background-clean.png` and `home-hero-clean.png` with `background-size: cover`.
- Layer the transparent PNG assets above the backgrounds with `object-fit: contain`.
- Preserve each transparent asset's aspect ratio; do not stretch the ornaments independently.
- The source mockups remain the visual reference. These assets are reconstructed from flattened images rather than extracted from layered design files.
