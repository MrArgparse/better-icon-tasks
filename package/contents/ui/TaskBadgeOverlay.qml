/*
    SPDX-FileCopyrightText: 2016 Kai Uwe Broulik <kde@privat.broulik.de>

    SPDX-License-Identifier: GPL-2.0-or-later

    Modified in December 2026 for Better Icon Tasks.
*/

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.graphicaleffects as KGraphicalEffects
import org.kde.plasma.plasmoid

Item {
    id: root

    readonly property int offset: Math.round(Math.max(Kirigami.Units.smallSpacing / 2, badgeMask.width / 32))

    readonly property int corner: Plasmoid.configuration.unreadCorner

    // Leaves room for a badge next to this one
    readonly property real availableWidth: {
        const beside = otherCorner => Math.floor(otherCorner / 2) === Math.floor(corner / 2);
        const room = iconBox.width + 5;
        if (task.windowCountBadge?.visible && beside(Plasmoid.configuration.windowCountCorner)) {
            return room - task.windowCountBadge.width;
        } else if (task.audioStreamIcon?.visible && beside(Plasmoid.configuration.soundCorner)) {
            return room - task.audioStreamIcon.width;
        }
        return Infinity;
    }

    function fullText(): string {
        let unreadCount = task.smartLauncherItem.count;
        if (unreadCount > 9999) {
            return i18ndc("plasma_applet_org.kde.plasma.taskmanager", "'k' is a suffix for 'thousand'; keep to one character or else the badge could overflow!", "9k+");
        } else if (unreadCount > 999) {
            let rounded = Math.floor(unreadCount / 1000);
            return i18ndc("plasma_applet_org.kde.plasma.taskmanager", "'k' is a suffix for 'thousand'; keep to one character or else the badge could overflow!", "%1k", rounded);
        } else {
           return unreadCount.toLocaleString(Qt.locale(), 'f', 0);
        }
    }

    Item {
        id: badgeMask
        anchors.fill: parent

        Rectangle {

            x: badgeRect.x - root.offset
            y: badgeRect.y - root.offset

            visible: task.smartLauncherItem.countVisible
            width: badgeRect.width + root.offset * 2
            height: badgeRect.height + root.offset * 2
            radius: height

            // Badge changes width based on number.
            onWidthChanged: maskShaderSource.scheduleUpdate()
            onVisibleChanged: maskShaderSource.scheduleUpdate()
            onXChanged: maskShaderSource.scheduleUpdate()
            onYChanged: maskShaderSource.scheduleUpdate()
        }
    }

    ShaderEffectSource {
        id: iconShaderSource
        sourceItem: icon
        hideSource: GraphicsInfo.api !== GraphicsInfo.Software
    }

    ShaderEffectSource {
        id: maskShaderSource
        sourceItem: badgeMask
        hideSource: true
        live: false
    }

    KGraphicalEffects.BadgeEffect {
        id: shader

        anchors.fill: parent
        source: iconShaderSource
        mask: maskShaderSource

        onWidthChanged: maskShaderSource.scheduleUpdate()
        onHeightChanged: maskShaderSource.scheduleUpdate()
    }

    // Looks like Kirigami.Badge, which cannot be given a size
    Rectangle {
        id: badgeRect

        x: task.badgeX(root.corner, width)
        y: task.badgeY(root.corner)

        visible: task.smartLauncherItem.countVisible

        height: task.badgeSize
        width: label.badgeWidth
        radius: height / 2
        color: task.badgeColor(Plasmoid.configuration.unreadFillColor, Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.activeTextColor, 0.2))
        border.width: 1
        border.color: task.badgeColor(Plasmoid.configuration.unreadOutlineColor, Kirigami.Theme.activeTextColor)

        BadgeNumber {
            id: label
            badgeTask: task
            count: task.smartLauncherItem.count
            fullText: root.fullText()
            availableWidth: root.availableWidth
            color: task.badgeContentColor(Plasmoid.configuration.unreadContentColor, Plasmoid.configuration.unreadFillColor, Kirigami.Theme.textColor)
        }
    }
}
