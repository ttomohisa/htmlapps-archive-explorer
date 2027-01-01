# APP_SPEC.md — Archive Explorer

## Product

Archive Explorer is a local-first single-HTML archive inspector for Browser Kitty.

Primary promise:

> Inspect an archive before extracting it, understand where space is used, identify notable risks, and extract only what is needed.

## v1.0.0 supported formats

- ZIP: Stored (method 0), Deflate (method 8), including traditional ZipCrypto encryption
- 7z: single-folder / solid LZMA streams
- RAR5: Unencrypted stored entries
- TAR: POSIX, PAX path/size/time metadata, and GNU long-name extensions
- GZIP
- TAR.GZ / TGZ
- CAB: uncompressed folders
- ISO 9660: including Rock Ridge names
- LZH / LHA: level 0 / `-lh0-`

Known unsupported / partial:

- AES-encrypted ZIP: metadata only / extraction unsupported
- Deflate64 and other ZIP methods: metadata only
- Large ZIP64 edge cases: partial
- 7z LZMA2, BCJ chains, multiple folders/coders: unsupported
- RAR4 and RAR5 with encrypted headers are unsupported. When file headers are readable, list encrypted or compressed RAR5 entries and exclude them from preview and extraction.
- CAB MSZIP/LZX and compressed LZH methods: unsupported
- TAR symlink/hardlink entries: visible, but not extractable

## Trust boundary

- No user-selected file is uploaded.
- No runtime network request is allowed.
- Archive passwords are held only in JavaScript memory for the active archive and are never written to LocalStorage, SessionStorage, IndexedDB or export manifests.
- HTML/code inside archives is rendered as text, never executed.
- SVG is treated as text/code rather than rendered as active content.
- Safety findings are heuristic warnings, not malware verdicts.

## State

- `empty`: no source file.
- `processing`: detecting format, indexing entries, then analyzing structure / notes with visible progress.
- `ready`: entries available.
- `previewing`: selected entry is being decompressed for preview.
- `error`: source is invalid or unsupported.

Changing the source increments a generation token and invalidates stale async work. Stale parsing, extraction, bulk ZIP exports, and password prompts must not overwrite or reset a newer archive. Opening a different top-level archive cancels password dialogs and clears cached passwords; selecting the same file again is supported. Nested archives have separate in-memory password state; returning to a parent restores only that parent's in-memory state.

## Explorer

Desktop:
- left: compact hierarchical folder tree with disclosure controls, readable labels and descendant-file counts
- center: search/filter/sort/list with a contextual selection action bar
- right: Inspector with Preview / Details / Notes tabs
- left and right panes can be resized and collapsed at desktop widths

Smartphone:
- file list is primary
- selecting a file switches the Explorer area to Inspector
- Back returns to the list
- bottom bar provides Explorer / Analysis / Notes / Save
- at 720 CSS pixels or less, show the bottom navigation and keep the workspace clear of it. The informational footer is hidden at 820 CSS pixels or less.

## Search / navigation

- Free-text search matches name/path within the current subtree.
- Query shortcuts: `*.ext`, `ext:js`, `>10MB`, `<500KB`.
- Additional filters: type, min/max size, encrypted-only, notes-only.
- On smartphone widths, the advanced filter popover stays within the current viewport, including after resizing; its contents scroll when vertical space is limited.
- Breadcrumb includes nested archive ancestry and folder ancestry.
- Supported nested ZIP / 7z / RAR5 / TAR / GZIP / CAB / ISO / LZH archives can be opened in place and returned from.
- Keyboard: Up/Down, Enter, Backspace, Space, Ctrl/Cmd+F.

## Analysis

Show:
- file count
- unpacked size
- packed size
- savings
- largest top-level folders/items
- type distribution
- drill-down Archive Map (folder-first, clickable hierarchy)

## Safety heuristics

Detect:
- path traversal (`../`)
- absolute paths
- executable/script extensions
- suspicious double extensions
- extreme per-entry compression ratio
- encrypted entries
- nested archives
- unsupported compression methods

## Duplicate candidates

For ZIP entries, group by `uncompressed size + CRC32`. Do not claim cryptographic identity.

## Capability status

- Archive header reports all-extractable, partial, or list-only.
- Unsupported, password-required, unlocked and unsupported-encryption states are visible without opening Inspector.
- Entry extraction controls are disabled only when extraction is unavailable. Supported encrypted ZIP entries remain actionable and request a password only when content is actually needed.

## Encrypted archive UX

- Traditional ZipCrypto ZIP entries are listed without asking for a password.
- Password dialog appears only when preview, extraction, multi-file export, Hex preview or nested-archive opening requires encrypted bytes.
- A successful password is cached only in memory for the current archive.
- Wrong passwords keep the flow in-place and allow retry.
- Cancel leaves the archive open and does not store a password.
- AES ZIP and other unsupported encryption schemes show a clear unsupported-encryption state instead of repeatedly prompting.

## Large-list virtualization

- File lists with 250+ visible results use fixed-row virtualization.
- Search, filtering, sorting, selection and keyboard navigation still operate over the full result set.
- Desktop and smartphone use different fixed row heights.

## Preview

Supported:
- common raster images
- text
- source code / markup as plain text
- unknown/binary files as a first-4-KiB Hex + ASCII dump with common magic-signature detection

Limits:
- images: 20 MiB
- text/code: 4 MiB
- no PDF iframe or active HTML execution

## Export

- one selected file: download original content
- multiple selected files: create a Store-only ZIP with UTF-8 paths, sanitize traversal/absolute paths and resolve filename collisions
- manifest: JSON / CSV / TXT
- output filename is user-editable for manifest export

## Accessibility

- keyboard-accessible file chooser and controls
- visible focus
- reduced-motion support
- Japanese / English in one HTML
- The build embeds `defaultLanguage` from `app.config.json`. With `auto`, Japanese browser locales start in Japanese and all other locales start in English. Explicit `ja` or `en` overrides the browser at startup. The language button remains available in all modes.
- The language button shows the target as EN / JA, with a localized action label and tooltip.
- Show the current version from `app.config.json` as `vMAJOR.MINOR.PATCH` in the desktop footer. Keep it available in Help at every width.
- The privacy badge reads 完全ローカル処理 / Fully local processing.
- Help, manifest export and password dialogs fit the current viewport; only their bodies scroll, keeping titles and action controls visible. The Help body is keyboard-focusable.
- Native modal dialogs prevent background page scrolling and restore it when closed.
- light-only appearance

## Interaction links

- Notes and duplicate candidates link back to the exact file in Explorer and clear conflicting filters so the target remains visible.
- Selecting files or folders reveals a contextual extraction bar. A folder checkbox selects all recursively nested extractable file entries by unique entry ID, not pathname, and skips unsupported entries. Root-folder selection covers the archive; file-list folder checkboxes are available on mobile and tree checkboxes on desktop. The checkbox is mixed when some extractable descendants are selected and disabled when none can be extracted. Overlapping selections do not duplicate files; unchecking a folder deselects its extractable descendants. Folder-origin selections are exported as ZIP even if only one extractable file remains, preserving original relative archive paths. Empty directories are not exported.
- File list headers sort name, size and compression ratio.

## Offline application information

- Keep the app title, language switch and Help in the header. Use the desktop footer for the version, the app license and the configured GitHub link. At 820 CSS pixels or less hide the informational footer, preserving controls and operational notices.
- Finish Help with a collapsed **アプリ情報 / About this app** section. Show the same release version, a UTC build timestamp and the original license. Keep the source address readable offline. A repository link opens only at the user's request.
- Copy only the public app name, version, build time, variant and source revision when available. If clipboard access fails, offer the same text for manual copying. Never read the clipboard or include file paths or user input in this operation.
- Test both languages with a keyboard, a narrow viewport and a clean offline browser. Verify the last line of the license is reachable, Escape closes Help and keyboard focus returns to the trigger.
- Keep `src/app-info.json` aligned with `LICENSE`, the repository configuration and the actual distributed components. The builder reads these files locally through `scripts/expand-app-info.ps1`. Review the original attribution, license, notice, applicable source and distribution terms before changing a component or its recorded digest. Bundled text hashes use UTF-8 without BOM, trimmed and with LF line endings.

## v1.1.1 — Interaction requirements

Tab reaches the visible file picker once per action. Status messages stay clear of controls and allow clicks and taps through the message text. Pane separators report their current width. Status and pane controls follow language changes.

## v1.1.2 — Interaction requirements

Folders and Inspector now have distinct names for assistive technology.
