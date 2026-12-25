# BorealUI

## 12.1.7-r12

### Русский

- Добавлены независимые стиль и раскладка ElvUI. Сам ElvUI устанавливать не нужно. Выберите оба варианта в настройках стилизации и выполните `/reload`.
- В раскладке ElvUI центральные ряды содержат 8, 8, 12 и 9 кнопок. Остальные слоты перенесены вправо. Редактор панелей сохраняет ручную настройку. На рамках игрока и цели показаны проценты здоровья и ресурса.
- Обновлена стандартная раскладка BorealUI. Для экранов 16:9 предусмотрены более компактные панели. Позиции `/moveui` сохраняются отдельно по раскладкам.
- Добавлено окно добычи справа. Включайте его через `/cfg` → Чат. ПКМ по заголовку открывает фильтры и настройку шрифта. Второй чат имеет приоритет.
- Увеличен шрифт нижних информационных полос. Фон чата растягивается при Ctrl + клике по вкладке.
- Исправлены границы прокрутки заданий и расчёт оставшегося прогресса над врагами. Подсказки запоминают вклад противника в течение сеанса. Если точных данных нет, после одиночного убийства может появиться оценка со знаком ~.

### English

- Added an independent ElvUI-inspired skin and layout. No ElvUI installation is required. Select both in the skin settings and run `/reload`.
- The ElvUI layout centers four rows of 8, 8, 12 and 9 buttons. Remaining slots move to the right. The bar editor supports custom arrangements. Player and target frames show health and resource percentages.
- Updated the default BorealUI layout with more compact panels for 16:9 displays. Each layout keeps separate `/moveui` positions.
- Added a right-side loot feed under `/cfg` → Chat. Right-click its header to filter messages or change text size. A second chat window takes priority.
- Enlarged the bottom information text. Chat backgrounds now expand with Ctrl + click on a tab.
- Fixed quest scrolling and remaining objective progress on nameplates. Tooltips remember enemy contributions during the session. An estimate marked ~ may appear after an isolated kill when exact credit is unavailable.

## 12.1.7-r11

### Русский

#### Дашборд персонажей

Откройте **Esc → Дашборд** или введите `/bui`. Зайдите на каждого персонажа один раз, чтобы заполнить сводку.

- **Обзор.** Уровень, экипировка, золото, рейтинг M+, ключ и подземелье, Великое хранилище, валюты и недельные лимиты. Текущий персонаж временно появляется первым. Сохранённый порядок и состав первых N для фарма остаются прежними.
- **Фарм.** Отслеживайте несколько маунтов, игрушек, обликов и предметов. Наведите курсор на награду в коллекции и нажмите **+**. Дашборд предложит источник и сложность, если их удалось определить. Можно выбрать рейд, подземелье и босса вручную.
- **Статистика.** Исторические убийства из WoW отображаются отдельно от попыток, записанных BorealUI. При нескольких совпадениях нажмите на цель и выберите счётчик. Если в игре нет подходящей статистики, доступны только локальные попытки. Полученные маунты переносятся в архив.
- **Еженедельное.** Следите за прогрессом рейдов, подземелий, вылазок и других активностей открытого мира, завершёнными ключами, мировыми боссами и наградами хранилища. Добавляйте свои задачи по названию или через `#ID` задания. Отметки сбрасываются по расписанию региона.

#### Исправления

- Назначение клавиш больше не записывает данные в защищённые поля кнопок Blizzard. Убрано лишнее переключение страницы при входе. Эти изменения устраняют два возможных источника ошибок `SetCooldown`. Команда `/buicd` проверяет 96 кнопок и группирует результаты по панелям.
- Исправлена проверка скрытых значений WoW при появлении именных табличек.
- Дашборд сохраняет последние корректные данные о золоте и уровне экипировки при выходе из игры и повторно запрашивает уровень экипировки после загрузки.

**Установка.** Распакуйте обе папки из `BorealUI-12.1.7-r11.zip` в `_retail_/Interface/AddOns` и перезапустите игру.

---

### English

#### Character dashboard

Open **Esc → Dashboard** or type `/bui`. Log in once on each character to populate the overview.

- **Overview.** See level, equipped item level, gold, Mythic+ rating, keystone level and dungeon, Great Vault progress, currencies and weekly caps. Your current character appears first without changing the saved order or which characters count toward a goal's limit.
- **Farm.** Track multiple mounts, toys, appearances and items. Hover over a reward in Collections and click **+**. The dashboard suggests a source and difficulty when available. You can also select the raid, dungeon and boss manually.
- **Statistics.** Historical WoW kills appear separately from attempts recorded by BorealUI. If several statistics match, click the goal to select one. When WoW has no matching statistic, only locally tracked attempts are available. Collected mounts move to the archive.
- **Weekly.** Review raid, dungeon, delve and outdoor progress, completed keys, saved world bosses and Great Vault rewards. Add recurring tasks by name or enter `#questID`. Checkmarks reset on your region's weekly schedule.

#### Fixes

- Hover binding no longer writes to protected Blizzard action button fields. The main bar skips a redundant page change at login. These changes address two potential sources of `SetCooldown` errors. Use `/buicd` to check 96 buttons and see findings grouped by bar.
- Fixed a restricted-value check when nameplates appear.
- The dashboard preserves the last valid gold and equipped item level at logout and checks gear again after loading.

**Installation.** Extract both folders from `BorealUI-12.1.7-r11.zip` into `_retail_/Interface/AddOns` and restart the game.

## 12.1.7-r10

- Action bar timers now match the format used by player buffs. They show whole minutes from 5 minutes up, minutes and seconds below 5 minutes, and seconds below 1 minute.
- Fixed the default pet bar appearing horizontally when Hide Pet Bar was enabled.
- Restored automatic acceptance of group invitations from friends and guild members after the invite event changed.

## 12.1.7-r9

- Fixed an overlap with the Currency tab when opening Character Audit. Character Audit now hides the previous tab and displays its own window title.

## 12.1.7-r8 (2026-12-14)

- Added visibility settings for action bars 7 and 8 in BorealUI. Blizzard Edit Mode applies the saved visibility rules.
- Removed the custom combat visibility override for action bar 7.
- Fixed an oUF raid-frame initialization error when a group header creates children after its visibility settings change.

## 12.1.7-r7 (2026-12-09)

- Added an option to keep showing BorealUI Lua errors while other error popups are hidden. Suppressed the excessive-error warning before it opens.
- Fixed automatic invite acceptance when the inviter's player GUID is unavailable. Test UI now skips unavailable test commands.
- Kept the minimap zone label hidden after layout updates. Moved the top-right minimap menu above the action bars and added an option to open it below the map.
- Kept enabled action bar 7 visible in combat when Edit Mode applies its out-of-combat rule. Updated main-bar icons on mount and quest transitions and left protected cooldown updates to Blizzard.
- Improved quest progress and level labels on nameplates, including percentage objectives.
- Used the native Warband bank purchase prompt and guarded bag updates against restricted cooldown values and protected layouts.
- Isolated Character Audit from native character tabs and reduced interference with Blizzard quest tracker controls, map tooltips, and tooltip widgets.

## 12.1.7-r6

- Equipped bags can now be replaced or removed from the bag window footer. Empty bag slots remain visible.
- Quest tracker Focus keeps the currently super-tracked quest visible, even in another zone or when it is ready to turn in.
- Fixed an Auctionator skin error when the optional bug report link is missing.
- Fixed missing fishing rod and profession equipment icons by preserving Blizzard's slot textures.

## 12.1.7-r5

- Added a thicker yellow border for active quest targets on nameplates, with its own toggle.
- Added a compact quest objective counter with a skull for kills and a bag for collection objectives. Removed the exclamation mark and updated the setting labels.
- Restored the native quest item button in the objective tracker and removed a Blizzard function override to reduce blocked actions.
- Updated main action bar paging for vehicles and temporary quest forms. Applied cooldown styling directly to action buttons, with charge countdowns following the game setting.
- Spread the current-instance wardrobe set scan across frames to reduce stalls.
- Removed the extra UI panel hook and left power-widget positioning, status bars, text widgets, and the minimum level for tooltip item levels to Blizzard.

## 12.1.7-r4

- Added a style selector for BorealUI, ShestakUI, and Blizzard UI. Existing ShestakUI preferences migrate to the new selector.
- Blizzard UI uses the native frames, fonts, and Edit Mode while keeping BorealUI automation, quest tracker Focus, minimap enlargement, and the configured status displays.
- Added categories and search to the character, Warband, and guild banks. Character and Warband bank categories combine purchased tabs in a single view.
- Sped up junk selling and kept the queue moving after a temporary pause or an item that fails to sell.
- Fixed the duplicate oGlow registration error, matched the Character Audit tab and main menu button to the Blizzard style, and replaced unsupported separators in some labels.
- Moved the Blizzard group loot banner toggle to the Loot settings and clarified which notification it hides.
- Renamed the expansion report button setting so it applies to any expansion.
- Anchored cast labels to the timer so long boss spell names stay clear of the countdown.

## 12.1.7-r3

- Reworked the built-in bags with movable layout, compact category columns, saved collapse and visibility preferences, and case-insensitive search by item or category.
- Added separate groups for pets and mounts, Warband gear, legacy gear tokens, old crafting materials, and junk. Added editable junk exceptions and item-level, consumable, and token rules.
- Added automatic selling from the Junk category and a separate group for items the vendor will not buy. Added shared auto-repair and auto-sell toggles in Automation and the bag menu.
- Added separate bag and reagent capacity counters, compact bag icons, tracked currencies, and item-level updates for equipment loaded asynchronously.
- Updated the bottom status bar typography and spacing, and kept the bag counters, location, and coordinates at the bottom right.
- Matched NPC dialogue styling to quest windows and corrected the position of selected tab labels in Collections and the Wardrobe.
- Added an optional Wardrobe Sets filter for the current raid or dungeon, using set labels and appearance sources, and fixed duplicate registration of its menu entry.
- Fixed missing vendor icons and updated Inspect and Trainer skin compatibility.

## 12.1.7-r2

- Updated mail attachment highlighting and oGlow to use the current Blizzard mail methods.
- Fixed startup errors in the minimap and script error window skins.
- Updated the Toy Box progress tracker, profession book, and crafting link button skins.
- Updated mailbox navigation, the group finder, and the flight map for Blizzard UI changes.
- Restored Character Audit and fixed character tab alignment and header sizing.
- Guarded restricted values in tooltips, statistics, cooldowns, and group buff checks.

## 12.1.7-r1

- Updated both addon manifests for World of Warcraft Retail 12.1.7 (Interface 120107).

## 12.1.5-r3 (2026-12-02)

- Added quest tracker Focus mode with location and completion filters, manual quest pins, and a saved per-character toggle.
- Added a large translucent minimap on hold. The default shortcut is Shift+Space, and opacity and key binding are configurable.
- Added movement speed to the bottom HUD, anchored beside the action bars and refreshed every 0.1 seconds.
- Added Ctrl+left-click on a chat tab to expand or restore the chat window.
- Introduced IBM Plex Sans, rounded action icons, frost accents, and updated HUD and quest dialog styling. The ShestakUI style remains available.
- Updated cooldown and buff timers to show minutes and seconds below five minutes. Added countdown numbers for ability charge recovery.
- Fixed startup positioning of LibDBIcon buttons on the square minimap and reduced taint in world quest tooltip layout.

## 12.1.5-r2 (2026-12-01)

- Added a Character Audit tab for equipped item level, missing enchants, and empty sockets.
- Added current-spec gear verdicts with primary stat first and configurable secondary-stat priorities per spec.
- Added a Mythic+ summary for completion time, group deaths, and personal gear drops. Use `/borealkey` to reopen the last summary for the session.
- Added optional flask, food, and augment rune status during ready checks.
- Fixed cursor positioning for item and action-bar tooltips with support for Shift-only mode.
- Made chat URLs, including the welcome message wiki link, clickable for copying.
- Updated automatic summon acceptance and improved automatic loot-roll handling.
- Improved settings scrolling and profile handling.

## ShestakUI changelog

## [11.2.6](https://github.com/Wetxius/ShestakUI/tree/11.2.6) (2026-10-14)
[Full Changelog](https://github.com/Wetxius/ShestakUI/compare/11.2.5...11.2.6) [Previous Releases](https://github.com/Wetxius/ShestakUI/releases)

- Updated version to 11.2.6.  
- Dev tool.  
- Cleanup.  
- [LiteStats] Updated currency for midnight.  
- Added check for GetCurrencyInfo info.  
- [Skins] Adjusted Achievement buttons.  
- [Skins] Adjusted AddonList buttons.  
- SetMovePoint => SetNewPoint. Added new function for SetMovePoint  
- Cleanup.  
- [Bags] Allow with middle-click on close button to find cheapest BoP item in bags and destroy it.  
- [Tooltip] Reworked MountSource. Now show info when mouseover unit.  
- Updated oUF.  
- Update checkout action version to v7  
- Typo in position for overlay portrait.  
- Allow to show Blizzard edit mode with shift click.  
- Fixed class icon for portraits.  
- Tweak position overlay and icon portraits.  
- Prevent moving portrait when select overlay.  
- Fixed error when Filger is disabled.  
- Prevent portrait error in instances.  
