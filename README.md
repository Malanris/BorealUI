# BorealUI

**A customizable interface for World of Warcraft Retail.**  
**Настраиваемый интерфейс для World of Warcraft Retail.**

[English](#english) · [Русский](#русский) · [Wiki / Справка](https://github.com/Malanris/BorealUI/wiki)

---

## English

BorealUI is a World of Warcraft Retail interface based on ShestakUI. It gives action bars, unit frames, chat, and tooltips a consistent style, with in-game settings for layout, appearance, and everyday automation.

### Features

- **Action bars and chat** — switch pages on the main action bar with arrow buttons and open Blizzard’s emote menu next to the General chat tab.
- **Cursor tooltips** — keep tooltips next to the pointer all the time or only while holding Shift.
- **Automatic loot rolls** — configure Greed or Disenchant separately for green, blue, and purple items, with a filter for BoE and BoP drops. Automatic rolls are off by default.
- **Druid Flight Form** — an optional button that lets you recast Travel Form with a middle click when switching from ground form to flight is possible.
- **Profiles and layout** — move interface elements, assign keybindings, and export settings from the in-game configuration panel.

### ElvUI-inspired appearance and layout

Open `/cfg` → **Skins**. Select **ElvUI** under **Interface style** for dark flat frames, square icons and plain status bars. Independently select **ElvUI** under **Layout preset** for the classic centered combat layout, top-right minimap and left-side group frames. Apply to reload. Existing enabled modules, dimensions, bindings and automation remain unchanged; turn on chat backgrounds and the second chat frame in Chat if desired. Each preset has its own `/moveui` positions; choose **Original** to return to the previous placement. Layout exports/imports apply to the active preset. Blizzard UI ignores the preset. No ElvUI installation required.

### Installation

1. On GitHub, select **Code → Download ZIP** and extract the archive.
2. Copy both `BorealUI` and `BorealUI_Config` into `World of Warcraft/_retail_/Interface/AddOns/`.
3. Enable **BorealUI** and **BorealUI Config** in the game’s AddOns list. If you’re switching from ShestakUI, disable **ShestakUI** and **ShestakUI Config** before logging in.

### Quick commands

| Command | Action |
| --- | --- |
| `/cfg` | Open BorealUI settings |
| `/moveui` | Move interface elements |
| `/bk` | Assign keybindings by hovering over action buttons |
| `/reload` | Reload the interface |

[Read the BorealUI Wiki](https://github.com/Malanris/BorealUI/wiki)

---

## Русский

BorealUI — интерфейс для World of Warcraft Retail на базе ShestakUI. Он оформляет панели действий, рамки персонажей, чат и подсказки в едином стиле. Расположение элементов, внешний вид и автоматизация настраиваются прямо в игре.

### Возможности

- **Панели действий и чат** — стрелки переключают страницы первой панели, а кнопка рядом с вкладкой «Общий» открывает меню эмоций Blizzard.
- **Подсказки у курсора** — показываются рядом с указателем постоянно или только при зажатом Shift.
- **Авторозыгрыш добычи** — отдельный режим для зелёных, синих и фиолетовых предметов и фильтр по привязке БоЕ или БоП. По умолчанию авторозыгрыш выключен.
- **Летающий облик друида** — опциональная кнопка для повторного применения «Походного облика» средним кликом, когда можно перейти из наземной формы в летающую.
- **Профили и расположение** — можно перемещать элементы интерфейса, назначать клавиши наведением и экспортировать настройки из игры.

### Оформление и расположение в стиле ElvUI

Откройте `/cfg` → **Стилизация**. Выберите **ElvUI** в «Стиль интерфейса» для плоских тёмных рамок, квадратных иконок и однотонных полос. Независимо выберите **ElvUI** в «Пресет расположения» для центральных боевых панелей, миникарты в правом верхнем углу и группы слева. Нажмите «Применить». Размеры, включённые модули, привязки клавиш и автоматизация не меняются; фон и второе окно чата можно включить отдельно. Перемещения `/moveui` сохраняются для каждого пресета; «Исходный» вернёт прежнюю раскладку. Экспорт и импорт перемещений относятся к активному пресету. Стиль Blizzard UI игнорирует пресет. Устанавливать сам ElvUI не требуется.

### Установка

1. Нажмите **Code → Download ZIP** на GitHub и распакуйте архив.
2. Скопируйте папки `BorealUI` и `BorealUI_Config` в `World of Warcraft/_retail_/Interface/AddOns/`.
3. Включите **BorealUI** и **BorealUI Config** в списке аддонов. Если переходите с ShestakUI, отключите **ShestakUI** и **ShestakUI Config** перед входом в игру.

### Быстрые команды

| Команда | Действие |
| --- | --- |
| `/cfg` | Открыть настройки BorealUI |
| `/moveui` | Переместить элементы интерфейса |
| `/bk` | Назначить клавиши наведением на кнопки панели |
| `/reload` | Перезагрузить интерфейс |

[Открыть справку BorealUI](https://github.com/Malanris/BorealUI/wiki)

---

## Credits / Авторы

BorealUI is maintained by the **BorealUI Team**. The original ShestakUI was created by **Shestak** and **Wetxius**.

BorealUI развивает **команда BorealUI**. Авторы исходного ShestakUI — **Shestak** и **Wetxius**.

[Original ShestakUI / Исходный ShestakUI](https://github.com/Wetxius/ShestakUI) · [Licenses / Лицензии](BorealUI/Licenses)
