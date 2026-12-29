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

    // Large numbers are made smaller, or else shortened, if another badge is next to this one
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

    function badgeWidth(text: string): real {
        return task.badgeWidth(metrics.advanceWidth(text));
    }

    // How much smaller the text has to be to fit
    function textScale(text: string): real {
        return badgeWidth(text) <= availableWidth ? 1 : (availableWidth - task.badgePadding) / metrics.advanceWidth(text);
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

    FontMetrics {
        id: metrics
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Math.round(task.badgeSize * 0.72)
        font.bold: true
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
        width: Math.max(height, Math.min(root.badgeWidth(text), root.availableWidth))
        radius: height / 2
        color: task.badgeColor(Plasmoid.configuration.unreadFillColor, Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.activeTextColor, 0.2))
        border.width: 1
        border.color: task.badgeColor(Plasmoid.configuration.unreadOutlineColor, Kirigami.Theme.activeTextColor)

        Text {
            id: label
            anchors.centerIn: parent
            text: badgeRect.text
            textFormat: Text.PlainText
            color: task.badgeContentColor(Plasmoid.configuration.unreadContentColor, Plasmoid.configuration.unreadFillColor, Kirigami.Theme.textColor)
            font.family: Kirigami.Theme.defaultFont.family
            font.pixelSize: Math.floor(metrics.font.pixelSize * root.textScale(text))
            font.bold: true
        }

        readonly property string text: {
            const full = root.fullText();
            const count = task.smartLauncherItem.count;
            const shorter = count > 99 ? ["99+", "9+", "•"] : count > 9 ? ["9+", "•"] : [];
            const texts = [full, ...shorter];
            return texts.find(text => root.textScale(text) >= 0.7) ?? texts[texts.length - 1];
        }
    }
}
