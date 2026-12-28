/*
    SPDX-FileCopyrightText: 2017 Kai Uwe Broulik <kde@privat.broulik.de>

    SPDX-License-Identifier: GPL-2.0-or-later

    Modified in December 2026 for Better Icon Tasks.
*/

import QtQuick

import org.kde.plasma.plasmoid
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.private.mpris as Mpris

Item {
    id: audioStreamIconBox

    width: Math.round(Math.min(Math.min(iconBox.width, iconBox.height) * 0.4, Kirigami.Units.iconSizes.smallMedium))
    height: width
    anchors {
        top: iconBox.top
        right: iconBox.right
        rightMargin: -2
        topMargin: -2
    }

    readonly property real indicatorScale: 0.75

    activeFocusOnTab: true

    // Media players tell Plasma that they are playing, so their badge shows up right away.
    // Any other sound could be a short one, like a notification, and has to last for
    // a moment first. Otherwise the badge would flash.
    readonly property int shortSoundDuration: 1000
    property bool confirmed: false

    function isMediaPlaying(): bool {
        return task.audioStreams.some(stream => !stream.corked && [stream.pid, stream.parentPid, task.pid].some(pid =>
            pid > 0 && mpris2Source.playerForLauncherUrl(task.model.LauncherUrlWithoutIcon, pid)?.playbackStatus === Mpris.PlaybackStatus.Playing));
    }

    // Asks repeatedly, because players may announce it slightly after the sound starts
    Timer {
        property int elapsed: 0
        interval: 50
        repeat: true
        triggeredOnStart: true
        running: !audioStreamIconBox.confirmed && (task.playingAudio || task.muted)
        onRunningChanged: elapsed = 0
        onTriggered: {
            if (elapsed >= audioStreamIconBox.shortSoundDuration || audioStreamIconBox.isMediaPlaying()) {
                audioStreamIconBox.confirmed = true;
            }
            elapsed += interval;
        }
    }

    // Start over once the badge is gone, not on every short pause
    onVisibleChanged: {
        if (!visible) {
            confirmed = false;
        }
    }

    // No need to wait if the app was already playing, such as after switching desktops
    Component.onCompleted: {
        if (!task.delayAudioStreamIndicator) {
            confirmed = true;
        }
    }

    // Using States rather than a simple Behavior we can apply different transitions,
    // which allows us to delay showing the icon but hide it instantly still.
    states: [
        State {
            name: "playing"
            when: audioStreamIconBox.confirmed && task.playingAudio && !task.muted
            PropertyChanges {
                audioStreamIconBox.opacity: 1
                audioStreamIcon.source: "audio-volume-high-symbolic" + (Application.layoutDirection === Qt.RightToLeft ? "-rtl" : "")
            }
        },
        State {
            name: "muted"
            when: audioStreamIconBox.confirmed && task.muted
            PropertyChanges {
                audioStreamIconBox.opacity: 1
                audioStreamIcon.source: "audio-volume-muted-symbolic" + (Application.layoutDirection === Qt.RightToLeft ? "-rtl" : "")
            }
        }
    ]

    transitions: [
        Transition {
             to: ""
             SequentialAnimation {
                 PauseAnimation {
                     // don't trigger on double click fullscreen in video players
                     duration: inPopup ? 0 : Application.styleHints.mouseDoubleClickInterval
                 }
                NumberAnimation {
                    property: "opacity"
                    duration: Kirigami.Units.longDuration
                }
             }
        }
    ]

    opacity: 0
    visible: opacity > 0

    Keys.onReturnPressed: event => toggleMuted()
    Keys.onEnterPressed: event => Keys.returnPressed(event);
    Keys.onSpacePressed: event => Keys.returnPressed(event);

    Accessible.checkable: true
    Accessible.checked: task.muted
    Accessible.name: task.muted ? i18ndc("plasma_applet_org.kde.plasma.taskmanager", "@action:button", "Unmute") : i18ndc("plasma_applet_org.kde.plasma.taskmanager", "@action:button", "Mute")
    Accessible.description: task.muted ? i18ndc("plasma_applet_org.kde.plasma.taskmanager", "@info:tooltip %1 is the window title", "Unmute %1", model.display) : i18ndc("plasma_applet_org.kde.plasma.taskmanager", "@info:tooltip %1 is the window title", "Mute %1", model.display)
    Accessible.role: Accessible.Button

    HoverHandler {
        id: hoverHandler
        enabled: Plasmoid.configuration.interactiveMute
    }

    TapHandler {
        id: tapHandler
        gesturePolicy: TapHandler.ReleaseWithinBounds // Exclusive grab
        enabled: Plasmoid.configuration.interactiveMute
        onTapped: (eventPoint, button) => toggleMuted()
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        radius: height / 2
        color: hoverHandler.hovered ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor
        border.width: 1
        border.color: Kirigami.Theme.highlightColor
    }

    PlasmaExtras.Highlight {
        visible: false // the badge lights up instead
        anchors.fill: audioStreamIcon
        hovered: hoverHandler.hovered || parent.activeFocus
        pressed: tapHandler.pressed
    }

    Kirigami.Icon {
        id: audioStreamIcon

        // Need audio indicator twice, to keep iconBox in the center.
        readonly property real requiredSpace: Math.min(iconBox.width, iconBox.height)
            + Math.min(Math.min(iconBox.width, iconBox.height), Kirigami.Units.iconSizes.smallMedium) * 2

        source: "audio-volume-high-symbolic" + (Application.layoutDirection === Qt.RightToLeft ? "-rtl" : "")
        selected: tapHandler.pressed

        height: Math.round(Math.min(parent.height * audioStreamIconBox.indicatorScale, Kirigami.Units.iconSizes.smallMedium))
        width: height

        anchors {
            verticalCenter: parent.verticalCenter
            horizontalCenter: parent.horizontalCenter
        }

        states: [
            State {
                name: "verticalIconsOnly"
                when: false

                PropertyChanges {
                    audioStreamIconBox.anchors.rightMargin: Math.round(taskFrame.margins.right * indicatorScale)
                }
            },

            State {
                name: "horizontal"
                when: frame.width > audioStreamIcon.requiredSpace

                AnchorChanges {
                    target: audioStreamIconBox

                    anchors.top: undefined
                    anchors.verticalCenter: frame.verticalCenter
                }

                PropertyChanges {
                    audioStreamIconBox.width: Kirigami.Units.iconSizes.roundedIconSize(Math.min(Math.min(iconBox.width, iconBox.height), Kirigami.Units.iconSizes.smallMedium))
                    audioStreamIcon.height: audioStreamIcon.parent.height
                    audioStreamIcon.width: audioStreamIcon.parent.width
                }
            },

            State {
                name: "vertical"
                when: frame.height > audioStreamIcon.requiredSpace

                AnchorChanges {
                    target: audioStreamIconBox

                    anchors.right: undefined
                    anchors.horizontalCenter: frame.horizontalCenter
                }

                PropertyChanges {
                    audioStreamIconBox.anchors.topMargin: taskFrame.margins.top
                    audioStreamIconBox.width: Kirigami.Units.iconSizes.roundedIconSize(Math.min(Math.min(iconBox.width, iconBox.height), Kirigami.Units.iconSizes.smallMedium))
                    audioStreamIcon.height: audioStreamIcon.parent.height
                    audioStreamIcon.width: audioStreamIcon.parent.width
                }
            }
        ]
    }
}
