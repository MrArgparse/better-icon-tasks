/*
    The number of open windows, shown on the icon of a group. Replaces the "+"
    drawn by Plasma's own GroupExpanderOverlay.qml.

    SPDX-FileCopyrightText: 2026 MrArgparse
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

// Created by Task.qml inside each icon, which is where "task" and "iconBox" come from
Rectangle {
    id: badge

    readonly property int windowCount: parent?.childCount ?? 0

    visible: windowCount > 1

    x: iconBox.x + task.badgeX(Plasmoid.configuration.windowCountCorner, width)
    y: iconBox.y + task.badgeY(Plasmoid.configuration.windowCountCorner)

    Component.onCompleted: task.windowCountBadge = badge

    height: task.badgeSize
    width: task.badgeWidth(metrics.advanceWidth(number.text))
    radius: height / 2

    // Dark with a light number in every theme, and without the accent color of the unread
    // badge, so that nobody takes the number of windows for a number of unread messages.
    // In a dark theme with a gray accent color the two would look alike, so it is light there.
    readonly property bool darkTheme: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark
    readonly property bool grayAccent: Kirigami.Theme.activeTextColor.hsvSaturation < 0.25
    readonly property bool useBackground: darkTheme && !grayAccent
    readonly property color numberColor: useBackground ? Kirigami.Theme.textColor : Kirigami.Theme.backgroundColor

    color: task.badgeColor(Plasmoid.configuration.windowCountFillColor, useBackground ? Kirigami.Theme.backgroundColor : Kirigami.Theme.textColor)
    border.width: 1
    border.color: task.badgeColor(Plasmoid.configuration.windowCountOutlineColor, numberColor)

    FontMetrics {
        id: metrics
        font: number.font
    }

    Text {
        id: number
        anchors.centerIn: parent
        text: badge.windowCount > 99 ? "99+" : badge.windowCount
        textFormat: Text.PlainText
        color: task.badgeContentColor(Plasmoid.configuration.windowCountContentColor, Plasmoid.configuration.windowCountFillColor, badge.numberColor)
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Math.round(badge.height * 0.72)
        font.bold: true
    }
}
