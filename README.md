# Better Icon Tasks

![Better Icon Tasks on a vertical panel, with its window list open](artwork/store-screenshot.png)

An icons-only task manager for KDE Plasma 6.8, based on Plasma's own Icons-Only Task Manager.

## What is different

- **Window count:** grouped icons show how many windows are open, instead of a "+".
- **One window list:** hovering an icon and clicking a group show the same plain list. You can close windows, mute them and drag them into a different order from there.
- **Clearer sound badge:** the speaker sits on the corner of the icon and lights up under the mouse. Click it to mute.
- **Sound badge for every window in a group:** the speaker also shows up for apps that run each window as its own process, such as SMPlayer.

## Requirements

Plasma 6.8. The widget is based on the 6.8.4 source and uses private parts of Plasma's task manager, so a new Plasma release may break it until it is updated. Plasma's own task manager has to stay installed.

## Install

Download the `.plasmoid` file from the releases page, then run:

```sh
kpackagetool6 -t Plasma/Applet -i better-icon-tasks.plasmoid
```

Use `-u` instead of `-i` to update, then restart Plasma:

```sh
systemctl --user restart plasma-plasmashell
```

To use it, right-click your current task manager, choose "Show Alternatives…" and pick Better Icon Tasks.

## Good to know

- To get Plasma's popup with a volume slider and playback buttons when hovering an app with sound, turn on "Show media and volume controls instead of the window list" in the settings.
- Browsers play the sound of all their windows from one process, so every window shows the speaker and muting one mutes them all.
- Media players show the sound badge right away. Other sounds have to last 1.5 seconds first, so that notifications do not flash it.
- The list replaces window thumbnails, so the "Show small window previews" setting has little effect.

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

Based on the task manager from [plasma-desktop](https://invent.kde.org/plasma/plasma-desktop) by Eike Hein, Kai Uwe Broulik, Nate Graham and other KDE contributors. The authors are listed at the top of each file. This project is not affiliated with KDE.

GPL-2.0-or-later. Some files are LGPL-2.0-or-later, as marked in each file. See [LICENSES](LICENSES).
