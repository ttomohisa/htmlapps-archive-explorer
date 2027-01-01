# Changelog

## 1.1.3 - 2027-01-01

- Keep encrypted RAR5 files visible when their names are readable. Exclude them from previews, downloads, ZIP exports and extractable counts.
- Show SVG markup as escaped code with the 4 MiB text preview limit.
- Honor the configured startup language and localize the export dialog, close buttons, search, type filter and view navigation.
- Align the static Help introduction, bundled credits and footer documentation with the app.

## 1.1.2 - 2026-12-27

- Folders and Inspector now have distinct names for assistive technology.

## 1.1.1 - 2026-12-26

- Tab reaches the visible file picker once per action. Status messages stay clear of controls and allow clicks and taps through the message text. Pane separators report their current width. Status and pane controls follow language changes.
- Place the version and app license in the desktop footer. Make version details, source and the license available offline in Help on phones and desktops.
- Add a version-only copy action with a manual fallback when clipboard access is denied.

## 1.1.0 - 2026-11-15

- Select folders recursively from the file list or desktop folder tree; show partial and unavailable states, deduplicate overlapping choices, and save folder-origin selections as ZIP even for a single remaining file.
- Cancel outdated archive parsing, extraction, ZIP exports and password prompts when a newer archive is opened; keep the newer archive visible and allow reselecting the same file.
- Prevent exported ZIPs from including file/directory prefix collisions and avoid inflating huge compressed binary/solid 7z streams solely for Hex previews.
- Restore appropriate mobile list/inspector state after opening a different or nested archive; enlarge phone selection tap targets.

- Verify ZIP entry CRC32 and uncompressed length before extraction, and reject truncated ZIP data or false end-of-directory signatures in comments.
- Interpret PAX and GNU TAR long-name metadata without showing metadata headers as files; treat TAR link entries as non-extractable.
- Distinguish entries with identical paths during selection, preview, keyboard navigation and extraction.
- Remove unsafe path segments and resolve name collisions when packaging selected files into ZIP, with explicit ZIP32 export limits.
- Show unavailable compression metadata for individual TAR.GZ entries rather than misleading 0% savings.
- Add archive-fixture regression tests for these cases.
- Simplify Japanese/English hero and header descriptions, keep title typography consistent across language changes, and replace the drop-zone symbol with a tray-and-arrow SVG.
- Hide the local-processing badge on phones and remove excess top spacing in Help.
- Automatically create a version tag and GitHub Release with downloadable single-HTML builds after changes reach main.
- Hide the informational footer on phone layouts while preserving archive navigation, workspace clearance, and the desktop footer.

## 1.0.3 - 2026-10-11

- Keep Help, manifest export and password titles/actions visible while their bodies scroll on short screens; make the Help body keyboard-focusable.
- Prevent background page scrolling while a native modal dialog is open.
- Keep mobile filters within the viewport when opened or resized, with internal scrolling on short screens.
- Use a decorative shield for the fully local processing badge.
- Add source and release-artifact dialog layout checks to the repository validation.

## 1.0.2 - 2026-10-09

- Add an English UI screenshot for catalog validation.

## 1.0.1 - 2026-10-07

- Standardize the privacy badge as 完全ローカル処理 / Fully local processing.
- Keep EN / JA language targets and add localized accessible action labels and tooltips.
- Synchronize the displayed semantic version with the release configuration.

## 1.0.0 - 2026-08-23

First stable release of Archive Explorer.

### Highlights

- Inspect archives locally before extracting files to folders.
- Browse ZIP / 7z / RAR5 / TAR / GZIP / CAB / ISO / LZH archives in a single-HTML Browser Kitty app.
- Use a three-pane desktop Explorer with a compact folder tree, sortable file list and Inspector tabs.
- Search with patterns such as `*.png`, `>10MB` and `ext:js`, plus filters for size, encryption and notes.
- Preview images, text, code and unknown binaries with a 4 KiB Hex view and magic-signature detection.
- Visualize archive structure with Archive Map, type distribution and size analysis.
- Detect notable findings such as path traversal, absolute paths, executable/script files, double extensions, extreme compression ratios, encryption and nested archives.
- Open supported nested archives in place and return to the parent archive.
- Extract individual files or package multiple selected files into a new ZIP.
- Export JSON / CSV / TXT manifests.
- Show extraction capability status for the current archive and for each entry.
- Virtualize large file lists for smooth browsing while keeping full-result search, sort and keyboard navigation.
- Prompt for a password only when needed for traditional ZipCrypto ZIP entries; keep it in memory only until the current archive is closed.
- Keep all processing local in the browser with runtime network access blocked by CSP.
