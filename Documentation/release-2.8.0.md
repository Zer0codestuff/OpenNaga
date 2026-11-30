# OpenNaga 2.8.0

OpenNaga 2.8.0 ships as a Universal macOS build (Apple Silicon and Intel) and adds standalone modifier keys, per-mouse scroll direction inversion, direct Mission Control / App Windows / Show Desktop execution, delayed input correlation under load, transactional profile backups and visual macro editing.

## What's new

- **Universal binary (Apple Silicon + Intel)**: `OpenNaga-v2.8.0.dmg` now contains both `arm64` and `x86_64` slices targeting macOS 13.0 or later, so Intel Macs can run the download directly without building from source.
- **Standalone modifier keys**: Assign Shift, Control, Option or Command (left or right) to a mouse button under **Keys > Modifiers**, or tap a modifier key in **Record Key**. While you hold the mouse button, OpenNaga holds the modifier and merges it into keys pressed on your separate keyboard and into mouse clicks, drags and scrolling. You can also combine extra modifiers (for example Ctrl+Shift on one button). Runs in software while OpenNaga is open.
- **Per-mouse scroll direction inversion**: Invert vertical wheel scrolling and/or horizontal wheel tilt in **Sensitivity > Scroll wheel** without changing your Mac trackpad's Natural Scrolling setting. Works together with fractional speed multipliers and resets cleanly with **Reset**. Runs in software while remapping is enabled.
- **Mission Control and Spaces reliability**: Mission Control, Show application windows and Show Desktop now trigger macOS's built-in Mission Control directly, so they work even when their macOS keyboard shortcuts are disabled or set to legacy F-keys. Move left/right a space and other arrow/F-key shortcuts preserve macOS's native secondary-Fn/numeric-pad flags and no longer treat macOS's intrinsic arrow-key Fn bit in `com.apple.symbolichotkeys` as an explicit Fn modifier.
- **Delayed input correlation under load** ([PR #10](https://github.com/Zer0codestuff/OpenNaga/pull/10)): HID edges are retained for 1 s (bounded to 128 per matcher) while keeping the 25 ms hardware-timestamp match window, reducing dropped remaps under CPU or game load without blocking mouse movement.
- **Profile protection, recovery and Undo/Redo**: Transactional profile saves with `profiles.backup.json`, explicit backup recovery (`Status > Profiles and recovery`), safe import preview defaulting to Keep Both, 12-step session Undo/Redo (`Option-Command-Z` / `Shift-Option-Command-Z`) and owner-only permissions.
- **Visual macro and text editing**: Build macros visually with key, text and delay steps (with Advanced JSON kept available), edit Text snippets directly, per-button macro restart, **Status > Stop Macros**, **Status > Restart Input Service** and sleep/wake input recovery.

## Validation and limits

- **1610 automated checks passed**, covering standalone left/right modifiers, event-tap modifier merging, inverted fractional scroll scaling, direct Mission Control and Spaces shortcut resolution, profile recovery and macro execution.
- The Universal (`x86_64` + `arm64`) release app bundle and DMG compiled cleanly with macOS 13.0 minimum deployment target on both slices. Both slices launched in an isolated home (`arm64` natively and `x86_64` via Rosetta 2), and the updated Modifiers, Mission Control and Scroll wheel UI screens were visually inspected in dark and light appearance.
- Not verified on physical hardware for this release: physical Intel Mac hardware, new standalone modifier / scroll inversion / direct Mission Control / macro / sleep-wake paths on the physical Naga mouse over USB or Bluetooth. No firmware writes were performed.

## Upgrade

Quit OpenNaga and replace `OpenNaga.app` in Applications. Profiles and mouse backups remain in `~/Library/Application Support/OpenNaga`. Public builds are ad-hoc signed and not notarized; on first launch right-click the app and choose Open (or run `xattr -dr com.apple.quarantine /Applications/OpenNaga.app`), and macOS may ask for Accessibility and Input Monitoring again after replacement. `SHA256SUMS.txt` contains the DMG checksum.
