# Better Icon Tasks

An icons-only task manager for KDE Plasma 6.8, based on Plasma's own Icons-Only Task Manager.

**[Get it from the KDE Store](https://store.kde.org/p/2385606/)** or from the [releases page](https://github.com/MrArgparse/better-icon-tasks/releases/latest).

![Better Icon Tasks on a vertical panel: the window list on the left, thumbnails on the right](artwork/preview.png)

![The three badges: unread messages at the top right, open windows at the bottom left, sound at the bottom right](artwork/badges.png)

## Main features

1. **See how many windows are open.** Grouped icons show the number of open windows, like in Xfce, instead of just a "+".
2. **One consistent window list.** In Plasma's own widget, with window previews turned off, hovering over a group shows one kind of list and clicking it can show another, with a different look and different controls. Here, both show exactly the same list.
3. **A more compact list.** The rows take up less space, and each one has a close button.

Also different:

- Open windows, unread messages and sound each have a badge in their own corner, so they do not cover each other. You can choose their corners and colors in the settings, under Badges.
- Clicking a group opens the list by default.
- A clearer sound badge that appears sooner. Click it to mute.
- The sound badge also works for groups of apps like SMPlayer, where each window is a separate process.
- Discover is not pinned by default.

Prefer thumbnails? They are on by default and work as in Plasma, with media controls below them. To get the window list on hover instead, turn off "Show small window previews when hovering over tasks" in the settings.

Just like in Plasma's own, you can drag icons on the panel and windows in the list to reorder them, and mute single windows from the list.

## Requirements

Plasma 6.8. The widget is based on the 6.8.4 source and uses private parts of Plasma's task manager, so a new Plasma release may break it until it is updated. Plasma's own task manager has to stay installed.

## Install

Download the `.plasmoid` file from the [KDE Store](https://store.kde.org/p/2385606/) or the [releases page](https://github.com/MrArgparse/better-icon-tasks/releases/latest), then run this in the folder where you saved it:

```sh
kpackagetool6 -t Plasma/Applet -i better-icon-tasks.plasmoid
```

Use `-u` instead of `-i` to update, then restart Plasma:

```sh
systemctl --user restart plasma-plasmashell
```

To use it, right-click your current task manager, choose "Show Alternatives…" and pick Better Icon Tasks.

## Good to know

- Unread badges come from the apps themselves. To hide them, turn off notification badges for the app in System Settings, under Notifications.
- Browsers play the sound of all their windows from one process, so every window shows the speaker and muting one mutes them all.
- Media players show the sound badge right away. Other sounds have to last 1.5 seconds first, so that notifications do not flash it.

## Build

```sh
./build.sh
```

This creates `better-icon-tasks.plasmoid`.

### Why the minimum version says 6.6

The widget needs Plasma 6.8. But the widget list in Plasma 6.8 compares against a fixed 6.6 instead of the version that is running, so it calls every widget that asks for more "unsupported".

### Why `X-Plasma-RootPath` ends in `.so`

The widget uses types that are compiled into Plasma's own task manager, and those only exist once its library is loaded. `X-Plasma-RootPath` in `metadata.json` makes Plasma load it. Without the `.so`, Plasma would also use the QML files inside that library and ignore the ones in this package. With it, the library is still found, but the files are not. Please do not remove it.

## Credits and license

Created, designed and directed by [MrArgparse](https://github.com/MrArgparse), who wanted a better taskbar, decided how every part of it should work, and put each version through its paces on a real Plasma 6.8 desktop until it was right.

Coding sidekick: [Claude](https://claude.com), an AI model by Anthropic, which wrote parts of the new code.

Based on the task manager from [plasma-desktop](https://invent.kde.org/plasma/plasma-desktop) by Eike Hein, Kai Uwe Broulik, Nate Graham and other KDE contributors. The authors are listed at the top of each file. This project is not affiliated with KDE.

GPL-2.0-or-later. Some files are LGPL-2.0-or-later, as marked in each file. See [LICENSES](LICENSES).
