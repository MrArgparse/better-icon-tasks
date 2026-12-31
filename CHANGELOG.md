# Changelog

## 1.5.1

- Numbers in badges are properly centered

## 1.5.0

- The fill, outline and number or symbol color of each badge can be chosen in the settings. Colors that are not chosen follow the theme and accent color, as before
- The badge settings, including the corners, have their own page called Badges
- Badges with the same number of digits have exactly the same size

## 1.4.0

- The window count has its own colors (dark with a light number and border, or the reverse where a gray accent color would make it look like the unread badge), so it no longer looks like a number of unread messages
- Fixed the list of windows sometimes opening too narrow to show any titles
- Unread messages stay at the top right unless you move them. The sound badge moved to the bottom right to make room
- Badges no longer overlap when an app has many unread messages or windows. A large number next to another badge gets smaller text, and is only shortened if it still does not fit
- All three badges have the same height
- The corner of each badge can be chosen in the settings, under Appearance

## 1.3.1

- Its own picture also shows in the "Show Alternatives…" menu

## 1.3.0

- "Show small window previews" now decides what hovering shows, for every app: Plasma's thumbnails when it is on (the default, as in Plasma), or the window list when it is off
- "Show media and volume controls in tooltip" works as in Plasma again: it adds the controls below the thumbnails, and never replaces the window list
- Discover is no longer pinned by default

## 1.2.5

- Hovering an app with sound now shows the window list too, like every other app. The popup with media and volume controls is still available in the settings

## 1.2.4

- Its own picture in Plasma's widget list

## 1.2.3

- Plasma's widget list no longer calls the widget unsupported

## 1.2.2

- Fixed the widget failing to load after a restart with 'module "plasma.applet.org.kde.plasma.taskmanager" is not installed'

## 1.2.1

- The sound badge also shows up for short clips that loop, and stays steady while they do
- Sounds that do not come from a media player now have to last 1.5 seconds, because many notification sounds are longer than one second

## 1.2.0

- The sound badge appears right away for media players, and after one second for other sounds, so that notifications do not flash it
- Muting one Firefox window mutes all of them again. Telling them apart only worked for the tab in front, which was confusing

## 1.1.0

- In the window list, Firefox windows only show the speaker when their own tab is playing, where Firefox names the tab
- Muting and unmuting shows right away, without waiting for the sound server

## 1.0.0

First release, based on the Icons-Only Task Manager from Plasma 6.8.4.

- Window count on grouped icons, instead of the "+"
- The same window list on hover and on click, with close and mute buttons
- Restyled sound badge that appears sooner
- Sound badge works for groups whose windows are separate processes
