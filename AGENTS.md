# BorealUI development

## Project structure

- Run commands from the repository root. BorealUI contains the Retail addon. BorealUI_Config contains the configuration UI. Check both TOCs and XML load order when adding files.
- Keep Lua compatible with WoW and Lua 5.1. Preserve UTF-8, including Russian text. Add English and Russian labels for new settings.
- Follow the existing T, C, L module structure. Define defaults in Config/Settings.lua and keep the options UI and saved profile keys consistent.

## Interface changes

- Keep skin and layout selection independent. Preserve per-character and account positions, action bindings and manual editor settings. Avoid writing runtime layout overrides into saved profiles.
- Check BorealUI and ElvUI at 16:9 and ultrawide ratios. Verify that the player and target frames, chat, minimap and action bars do not overlap. Check the Blizzard UI and ShestakUI fallbacks.
- Respect combat lockdown and secret values. Check accessibility before comparing or branching on restricted data. Avoid writes to Blizzard action button state. Test changes to shared button logic across bars, class forms and vehicle pages.
- Keep personal saved variables, credentials and local installation paths out of commits. Do not overwrite the player's WTF folder.

## Verification and releases

- Run lua5.1 tests/layout_presets.lua from the repository root. Syntax-check changed Lua files, accounting for optional UTF-8 BOMs. Review git diff --check.
- In WoW, check /reload, /cfg, /moveui, entering and leaving combat, and the changed feature. Report which checks actually ran. Mock tests cannot verify rendering or combat taint.
- For a requested release, check remote branches, tags and published versions. Match both TOC versions to the release tag. Update BorealUI/CHANGELOG.md in Russian and English.
- Package only BorealUI/ and BorealUI_Config/ directly at the ZIP root, including media licenses. Verify archive contents and test extraction. Use a fast-forward push where possible. Verify the published tag, notes and downloadable asset.
