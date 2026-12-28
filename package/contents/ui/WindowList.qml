/*
    The list of an app's windows. This one file is what you see when you hover
    an icon and when you click a grouped one, so the two always look the same.

    SPDX-FileCopyrightText: 2026 MrArgparse
    SPDX-License-Identifier: GPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQml.Models

import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

PlasmaComponents3.ScrollView {
    id: root

    // ---- Things you may want to tweak -------------------------------------
    readonly property real iconSize: Math.max(Kirigami.Units.iconSizes.sizeForLabels, Math.round(Kirigami.Units.iconSizes.medium * 0.85))
    readonly property real textSpacing: Kirigami.Units.smallSpacing
    readonly property bool closeButtons: true // on the row under the mouse
    readonly property real maximumWidth: Screen.width / 3
    readonly property real maximumHeight: Screen.height * 0.9
    // -----------------------------------------------------------------------

    required property Item groupTask // the icon on the panel this list belongs to
    required property Item tasksRoot // main.qml

    // Emitted after a window was chosen. Whoever shows the list closes it.
    signal picked()

    readonly property var tasksModel: tasksRoot.tasksModel
    // An app with one window is not a group: the icon itself is that window
    readonly property bool single: groupTask?.model?.IsGroupParent === false
    // Keeps room for the speaker on every row, so titles stay aligned
    readonly property bool audioButtons: (groupTask?.hasAudioStream ?? false) && Plasmoid.configuration.indicateAudioStreams
    readonly property alias view: view
    readonly property alias count: view.count
    readonly property alias frameMargins: frameMetrics.margins
    readonly property real rowHeight: Math.ceil(iconSize + frameMargins.top + frameMargins.bottom)
    readonly property bool overflowing: view.count * rowHeight > maximumHeight
    readonly property bool canReorder: tasksModel.sortMode === TaskManager.TasksModel.SortManual && count > 1

    property real textWidth: 0
    property var titles: [] // of all windows in the list

    implicitWidth: Math.ceil(Math.min(maximumWidth, Math.max(groupTask?.width ?? 0,
        frameMargins.left + iconSize + textSpacing + textWidth + frameMargins.right
        + (audioButtons ? textSpacing + iconSize : 0)
        + (closeButtons ? textSpacing + iconSize : 0)
        + (overflowing ? Kirigami.Units.gridUnit : 0))))
    implicitHeight: Math.ceil(Math.min(maximumHeight, view.count * rowHeight))

    PlasmaComponents3.ScrollBar.vertical.policy: overflowing ? PlasmaComponents3.ScrollBar.AsNeeded : PlasmaComponents3.ScrollBar.AlwaysOff
    PlasmaComponents3.ScrollBar.horizontal.policy: PlasmaComponents3.ScrollBar.AlwaysOff

    LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    function childIndex(row: int): var {
        const icon = groupTask?.index ?? -1;
        return single ? tasksModel.makeModelIndex(icon) : tasksModel.makeModelIndex(icon, row);
    }

    function measureText(): void {
        const newTitles = [];
        for (let i = 0; i < view.count; ++i) {
            newTitles.push(tasksModel.data(childIndex(i), Qt.DisplayRole) ?? "");
        }
        titles = newTitles;

        let widest = 0;
        for (let i = 0; i < Math.min(newTitles.length, 50); ++i) {
            textMetrics.text = newTitles[i];
            widest = Math.max(widest, textMetrics.advanceWidth);
        }
        textWidth = Math.ceil(widest) + 1;
    }

    // Firefox plays everything from one process, but names each stream after its tab:
    // "Some video - YouTube" belongs to "Some video - YouTube — Mozilla Firefox".
    function titleMatches(title: string, streamName: string): bool {
        const simplify = text => text.replace(/\s+/g, " ").trim(); // as KWin does with titles
        const name = simplify(streamName);
        const full = simplify(title);
        return name !== "" && (full === name || [" — ", " – ", " - "].some(dash => full.startsWith(name + dash)));
    }

    // Narrows down the streams of an app to those of one of its windows. A stream that
    // fits no title (a tab in the background, say) could be from any window, so windows
    // without a stream of their own keep it.
    function streamsOfWindow(streams: var, title: string): var {
        if (single || titles.length < 2) {
            return streams;
        }
        const own = streams.filter(stream => titleMatches(title, stream.name));
        return own.length > 0 ? own
            : streams.filter(stream => !titles.some(other => titleMatches(other, stream.name)));
    }

    // A timer rather than Qt.callLater, because it goes away with the list
    function queueMeasure(): void {
        measureTimer.restart();
    }
    Timer {
        id: measureTimer
        interval: 0
        onTriggered: root.measureText()
    }

    function activate(row: int, modifiers: int): void {
        const index = childIndex(row);
        const get = role => tasksModel.data(index, role);

        if (modifiers & Qt.ShiftModifier) {
            tasksModel.requestNewInstance(index);
        } else if (get(TaskManager.AbstractTasksModel.IsMinimized)) {
            tasksModel.requestToggleMinimized(index);
            tasksModel.requestActivate(index);
        } else if (get(TaskManager.AbstractTasksModel.IsActive) && Plasmoid.configuration.minimizeActiveTaskOnClick) {
            tasksModel.requestToggleMinimized(index);
        } else {
            tasksModel.requestActivate(index);
        }
        tasksRoot.cancelHighlightWindows();
        picked();
    }

    // ---- Reordering ---------------------------------------------------------
    // While dragging, rows are only shifted visually. The real order is changed
    // once, on release, so the list cannot be rebuilt under the cursor.

    property int dragFrom: -1        // row being dragged, -1 when idle
    property real dragGrabY: 0       // where it was grabbed, in content coordinates
    property real dragPointerY: 0    // where the cursor is now, in view coordinates
    property bool animateRows: false

    readonly property bool dragging: dragFrom >= 0
    readonly property real dragOffset: !dragging ? 0
        : Math.max(-dragFrom * rowHeight,
                   Math.min((count - 1 - dragFrom) * rowHeight, dragPointerY + view.contentY - dragGrabY))
    readonly property int dragTo: !dragging ? -1 : dragFrom + Math.round(dragOffset / rowHeight)

    // How far the given row is displaced while another one is dragged past it.
    function rowShift(row: int): real {
        if (!dragging) {
            return 0;
        } else if (row === dragFrom) {
            return dragOffset;
        } else if (row > dragFrom && row <= dragTo) {
            return -rowHeight;
        } else if (row < dragFrom && row >= dragTo) {
            return rowHeight;
        }
        return 0;
    }

    function startDrag(row: int, pressY: real): void {
        dragGrabY = pressY + view.contentY;
        dragPointerY = pressY;
        dragFrom = row;
        animateRows = true;
    }

    function finishDrag(): void {
        const from = dragFrom;
        const to = dragTo;
        cancelDrag();
        if (from >= 0) {
            moveWindow(from, to);
        }
    }

    function cancelDrag(): void {
        animateRows = false;
        dragFrom = -1;
    }

    function moveWindow(from: int, to: int): void {
        if (!canReorder || from === to || to < 0 || to >= count) {
            return;
        }
        const groupRow = groupTask.index;
        const group = tasksModel.makePersistentModelIndex(groupRow);
        if (!tasksModel.move(from, to, tasksModel.makeModelIndex(groupRow))) {
            return;
        }
        // A group is sorted by its first window, so changing which one is first
        // can carry the whole icon along the panel. Put it back if that happens.
        if (group.valid && group.row !== groupRow) {
            tasksModel.move(group.row, groupRow);
        }
        view.currentIndex = to;
    }

    // Windows opening or closing mid-drag make the row numbers meaningless.
    onCountChanged: {
        cancelDrag();
        queueMeasure();
    }
    onGroupTaskChanged: queueMeasure()
    Component.onCompleted: measureText()

    Timer { // Scroll long lists when dragging near their edges
        interval: 16
        repeat: true
        running: root.dragging && root.overflowing
        onTriggered: {
            const edge = root.rowHeight / 2;
            const step = root.dragPointerY < edge ? -6 : root.dragPointerY > view.height - edge ? 6 : 0;
            view.contentY = Math.max(0, Math.min(view.contentHeight - view.height, view.contentY + step));
        }
    }

    TextMetrics {
        id: textMetrics
        font: Kirigami.Theme.defaultFont
    }

    KSvg.FrameSvgItem {
        id: frameMetrics
        visible: false
        imagePath: "widgets/tasks"
        prefix: "normal"
    }

    DelegateModel {
        id: groupWindows
        model: root.tasksModel
        rootIndex: root.tasksModel.makeModelIndex(root.groupTask?.index ?? -1)
        delegate: WindowListRow {
            list: root
        }
    }

    contentItem: ListView {
        id: view

        // Dragging with the mouse moves rows; the wheel still scrolls.
        acceptedButtons: Qt.NoButton
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0
        reuseItems: false
        cacheBuffer: root.rowHeight * 50

        model: root.single ? 1 : groupWindows
        delegate: WindowListRow {
            list: root
        }

        function step(event: var, offset: int): void {
            const target = currentIndex + offset;
            if ((event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.ShiftModifier)) {
                root.moveWindow(currentIndex, target);
            } else if (target >= 0 && target < count) {
                currentIndex = target;
            }
        }
        Keys.onUpPressed: event => step(event, -1)
        Keys.onDownPressed: event => step(event, 1)
        Keys.onReturnPressed: event => root.activate(currentIndex, event.modifiers)
        Keys.onEnterPressed: event => root.activate(currentIndex, event.modifiers)
        Keys.onSpacePressed: event => root.activate(currentIndex, event.modifiers)
    }
}
