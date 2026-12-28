/*
    One window in WindowList.qml: icon, title, clicks and dragging.

    SPDX-FileCopyrightText: 2026 MrArgparse
    SPDX-License-Identifier: GPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager
import plasma.applet.org.kde.plasma.taskmanager as TaskManagerApplet

Item {
    id: row

    required property int index
    required property var model
    required property Item list // WindowList

    // This window's data: title, icon, whether it is minimized and so on
    readonly property var window: (list.single ? list.groupTask?.model : model) ?? ({})

    readonly property string title: window.display ?? ""
    readonly property bool dragged: list.dragFrom === index
    readonly property bool highlighted: list.dragging ? dragged
        : hover.hovered || (ListView.isCurrentItem && list.view.activeFocus)

    // ---- Sound --------------------------------------------------------------
    readonly property string appId: window.AppId ?? ""
    readonly property int pid: window.AppPid ?? 0
    readonly property string appName: window.AppName ?? ""
    property var audioStreams: []
    readonly property bool playingAudio: audioStreams.some(stream => !stream.corked)
    readonly property bool muted: audioStreams.length > 0 && audioStreams.every(stream => stream.muted)

    function updateAudioStreams(): void {
        // pulseAudio lives in main.qml. Plasma-PA might not be available
        const streams = pulseAudio.item?.streamsForWindow(appId, pid, appName) ?? [];
        audioStreams = list.streamsOfWindow(streams, title);
    }
    function toggleMuted(): void {
        const mute = !muted;
        audioStreams.forEach(stream => mute ? stream.mute() : stream.unmute());
    }
    onAppIdChanged: updateAudioStreams()
    onPidChanged: updateAudioStreams()
    onAppNameChanged: updateAudioStreams()
    Component.onCompleted: updateAudioStreams()
    Connections {
        target: pulseAudio.item
        ignoreUnknownSignals: true
        function onStreamsChanged(): void {
            row.updateAudioStreams();
        }
    }
    Connections {
        target: row.list
        function onTitlesChanged(): void {
            row.updateAudioStreams();
        }
    }
    // -------------------------------------------------------------------------

    // Also called by MouseHandler.qml, when a file is dragged over the list.
    function modelIndex(): var {
        return list.childIndex(index);
    }

    width: list.view.width
    height: list.rowHeight
    z: dragged ? 1 : 0
    opacity: dragged ? 0.85 : 1

    onTitleChanged: list.queueMeasure()

    Accessible.role: Accessible.Button
    Accessible.name: title
    Accessible.onPressAction: list.activate(index, Qt.NoModifier)

    property real shift: list.rowShift(index)
    Behavior on shift {
        enabled: row.list.animateRows && !row.dragged
        NumberAnimation {
            duration: Kirigami.Units.shortDuration
            easing.type: Easing.OutQuad
        }
    }
    transform: Translate {
        y: row.shift
    }

    KSvg.FrameSvgItem {
        anchors.fill: parent
        imagePath: "widgets/tasks"

        readonly property string state_: row.window.IsDemandingAttention ? "attention"
            : row.window.IsMinimized ? "minimized"
            : row.window.IsActive ? "focus"
            : "normal"
        prefix: row.highlighted && Plasmoid.configuration.taskHoverEffect
            ? TaskManagerApplet.TaskTools.taskPrefixHovered(state_, Plasmoid.location)
            : TaskManagerApplet.TaskTools.taskPrefix(state_, Plasmoid.location)
    }

    Kirigami.Icon {
        id: icon
        anchors {
            left: parent.left
            leftMargin: row.list.frameMargins.left
            verticalCenter: parent.verticalCenter
        }
        width: row.list.iconSize
        height: row.list.iconSize
        source: row.window.decoration
        roundToIconSize: false // or in-between sizes are drawn at the next smaller standard one
        active: row.highlighted
    }

    PlasmaComponents3.Label {
        anchors {
            left: icon.right
            leftMargin: row.list.textSpacing
            // The space is kept free on every row, so titles do not jump
            right: row.list.audioButtons ? muteButton.left : row.list.closeButtons ? closeButton.left : parent.right
            rightMargin: row.list.audioButtons || row.list.closeButtons ? row.list.textSpacing : row.list.frameMargins.right
            verticalCenter: parent.verticalCenter
        }
        text: row.title
        textFormat: Text.PlainText
        elide: Text.ElideRight
        maximumLineCount: 1
        Accessible.ignored: true
    }

    PlasmaComponents3.ToolButton {
        id: muteButton
        anchors {
            right: row.list.closeButtons ? closeButton.left : parent.right
            rightMargin: row.list.closeButtons ? row.list.textSpacing : row.list.frameMargins.right
            verticalCenter: parent.verticalCenter
        }
        width: row.list.iconSize
        height: row.list.iconSize
        visible: row.list.audioButtons && (row.playingAudio || row.muted)
        enabled: Plasmoid.configuration.interactiveMute
        focusPolicy: Qt.NoFocus
        icon.name: (row.muted ? "audio-volume-muted-symbolic" : "audio-volume-high-symbolic")
            + (Application.layoutDirection === Qt.RightToLeft ? "-rtl" : "")
        icon.width: Kirigami.Units.iconSizes.small
        icon.height: Kirigami.Units.iconSizes.small
        Accessible.name: row.muted ? i18ndc("plasma_applet_org.kde.plasma.taskmanager", "@action:button", "Unmute") : i18ndc("plasma_applet_org.kde.plasma.taskmanager", "@action:button", "Mute")
        onClicked: row.toggleMuted()
    }

    PlasmaComponents3.ToolButton {
        id: closeButton
        anchors {
            right: parent.right
            rightMargin: row.list.frameMargins.right
            verticalCenter: parent.verticalCenter
        }
        width: row.list.iconSize
        height: row.list.iconSize
        visible: row.list.closeButtons
        // Not "visible", which would drop the space reserved for it
        opacity: row.highlighted && !row.list.dragging ? 1 : 0
        enabled: opacity > 0 // or a tap on a touchscreen could hit it unseen
        focusPolicy: Qt.NoFocus
        icon.name: "window-close"
        icon.width: Kirigami.Units.iconSizes.small
        icon.height: Kirigami.Units.iconSizes.small
        Accessible.name: i18ndc("plasma_applet_org.kde.plasma.taskmanager", "@info:tooltip Close this window", "Close window")
        onClicked: {
            row.list.tasksRoot.cancelHighlightWindows();
            row.list.tasksModel.requestClose(row.modelIndex());
        }
    }

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (hovered && !row.list.dragging) {
                row.list.view.currentIndex = row.index;
            }
            // Only does something if "Hide other windows when hovering" is on
            row.list.tasksRoot.windowsHovered((row.window.WinIdList ?? []).map(id => String(id)), hovered);
        }
    }

    DragHandler {
        id: drag
        target: null
        enabled: row.list.canReorder
        acceptedButtons: Qt.LeftButton

        function pointerY(scenePosition: point): real {
            return row.list.view.mapFromItem(null, scenePosition.x, scenePosition.y).y;
        }
        onActiveChanged: {
            if (active) {
                row.list.startDrag(row.index, pointerY(centroid.scenePressPosition));
            } else if (row.list.dragging) {
                // Not right away: reordering may destroy this very row
                Qt.callLater(row.list.finishDrag);
            }
        }
        onCentroidChanged: {
            if (active) {
                row.list.dragPointerY = pointerY(centroid.scenePosition);
            }
        }
        onCanceled: row.list.cancelDrag()
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton
        onTapped: row.list.activate(row.index, point.modifiers)
    }

    TapHandler {
        acceptedButtons: Qt.RightButton
        // The menu belongs to the panel icon, so it outlives this list
        onTapped: row.list.tasksRoot.createContextMenu(row.list.groupTask, row.modelIndex()).show()
    }

    TapHandler {
        acceptedButtons: Qt.MiddleButton
        onTapped: {
            const tasksModel = row.list.tasksModel;
            const index = row.modelIndex();
            switch (Plasmoid.configuration.middleClickAction) {
            case TaskManagerApplet.Backend.Close:
                tasksModel.requestClose(index);
                break;
            case TaskManagerApplet.Backend.NewInstance:
                tasksModel.requestNewInstance(index);
                break;
            case TaskManagerApplet.Backend.ToggleMinimized:
                tasksModel.requestToggleMinimized(index);
                break;
            case TaskManagerApplet.Backend.ToggleGrouping:
                tasksModel.requestToggleGrouping(index);
                break;
            case TaskManagerApplet.Backend.BringToCurrentDesktop:
                // virtualDesktopInfo lives in main.qml
                tasksModel.requestVirtualDesktops(index, [virtualDesktopInfo.currentDesktopByScreenGeometry(
                    tasksModel.data(index, TaskManager.AbstractTasksModel.ScreenGeometry))]);
                break;
            }
        }
    }
}
