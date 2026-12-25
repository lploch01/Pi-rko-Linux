import "Tiles.js" as Tiles
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC
import org.kde.plasma.plasmoid
import org.kde.plasma.core as Core
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: root
    preferredRepresentation: compactRepresentation
    Plasmoid.icon: "piorko"
    Plasmoid.backgroundHints: Core.Types.NoBackground
    compactRepresentation: MouseArea {
        Layout.minimumWidth: height
        Layout.preferredWidth: height
        hoverEnabled: true
        Rectangle { anchors.fill: parent; radius: 5; color: Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, 0.2); visible: parent.containsMouse || root.expanded }
        Kirigami.Icon { anchors.fill: parent; anchors.margins: 4; source: "piorko" }
        onClicked: root.expanded = !root.expanded
    }
    Kicker.RootModel {
        id: catalog
        appletInterface: root
        flat: true
        sorted: true
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: false
        showTopLevelItems: true
        showSeparators: false
    }
    Kicker.SystemModel { id: power }
    fullRepresentation: Rectangle {
        id: pane
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.Window
        color: Kirigami.Theme.backgroundColor
        readonly property color ink: Kirigami.Theme.textColor
        readonly property color accent: Kirigami.Theme.highlightColor
        readonly property bool dark: color.hslLightness < 0.5
        readonly property color hover: blend(accent, dark ? 0.25 : 0.16)
        readonly property color subtle: blend(ink, 0.73)
        readonly property color surface: blend(ink, 0.065)
        function blend(tone, amount) {
            return Qt.tint(pane.color,Qt.rgba(tone.r,tone.g,tone.b,amount))
        }
        Layout.minimumWidth: 552
        Layout.minimumHeight: 420
        Layout.preferredWidth: 608
        Layout.preferredHeight: 506
        focus: true
        property var layout: Tiles.restore(Plasmoid.configuration.tileLayout)
        property string dragging: ""
        property string selected: ""
        property bool sessionMenu: false
        readonly property var selection: layout.find(t => t.app === selected)
        function change(app,size,x,y) {
            popup.visible = false
            const next = Tiles.place(layout,app,size,x,y)
            Plasmoid.configuration.tileLayout = JSON.stringify(next)
            layout = next
            query.forceActiveFocus()
        }
        function context(app, point, session) {
            selected = app
            sessionMenu = !!session
            popup.x = Math.min(point.x,width-popup.width-8)
            popup.anchorY = point.y
            popup.visible = true
        }
        function launch(source,row) {
            if (source && row >= 0) {
                source.trigger(row,"",null)
                root.expanded = false
            }
        }
        function reset() {
            query.clear()
            dragging = ""
            popup.visible = false
            list.positionViewAtBeginning()
            list.currentIndex = -1
            query.forceActiveFocus()
        }
        Connections {
            target: root
            function onExpandedChanged() { if (root.expanded) Qt.callLater(pane.reset) }
        }
        Component.onCompleted: Qt.callLater(reset)
        Keys.onEscapePressed: {
            if (popup.visible) popup.visible = false
            else root.expanded = false
        }
        Rectangle { anchors.fill: parent; anchors.margins: -6; color: pane.color }
        Kirigami.Icon { x: 14; y: 13; width: 26; height: 26; source: "piorko" }
        Text { x: 49; y: 16; text: "Piórko"; font.pixelSize: 16; font.weight: Font.DemiBold; color: pane.ink }
        QQC.TextField {
            id: query
            x: 12; y: 52; width: list.width; height: 33
            placeholderText: "Szukaj programu…"
            placeholderTextColor: pane.subtle
            color: pane.ink; leftPadding: 10
            background: Rectangle {
                color: pane.surface
                Rectangle { width: parent.width; height: 2; anchors.bottom: parent.bottom; color: pane.accent; visible: query.activeFocus }
            }
            onTextChanged: {
                popup.visible = false
                list.currentIndex = -1
                list.positionViewAtBeginning()
            }
            Keys.onDownPressed: list.next(1)
            Keys.onUpPressed: list.next(-1)
            onAccepted: {
                if (list.currentIndex < 0) list.next(1)
                if (list.currentItem && list.currentItem.visible) pane.launch(list.model,list.currentIndex)
            }
        }
        ListView {
            id: list
            x: 12; y: 94; width: Math.round(pane.width*0.39); height: pane.height-y-116
            model: catalog.count ? catalog.modelForRow(0) : null
            clip: true
            cacheBuffer: 15000
            QQC.ScrollBar.vertical: QQC.ScrollBar { width: 5 }
            function next(step) {
                for (let k=1; k<=count; ++k) {
                    let i=((currentIndex < 0 && step < 0 ? 0 : currentIndex)+step*k+count)%count
                    if (itemAtIndex(i)?.height > 0) {
                        currentIndex=i
                        positionViewAtIndex(i,ListView.Contain)
                        return
                    }
                }
            }
            delegate: Rectangle {
                width: list.width
                readonly property string title: model.display || ""
                readonly property string app: String(model.favoriteId || "").replace(/^applications:/,"")
                visible: title.toLocaleLowerCase().includes(query.text.trim().toLocaleLowerCase())
                height: visible ? 35 : 0
                color: hit.containsMouse || ListView.isCurrentItem ? pane.hover : "transparent"
                Rectangle {
                    y: 3; width: 29; height: 29; color: pane.surface
                    Kirigami.Icon { anchors.centerIn: parent; width: 21; height: 21; source: model.decoration }
                }
                Text { x: 39; width: parent.width-51; anchors.verticalCenter: parent.verticalCenter; text: parent.title; color: pane.ink; elide: Text.ElideRight }
                MouseArea {
                    id: hit
                    anchors.fill: parent; hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton) pane.launch(list.model,index)
                        else if (parent.app) pane.context(parent.app,mapToItem(pane,mouse.x,mouse.y))
                    }
                }
            }
        }
        Text { x: 18; y: 102; visible: list.contentHeight === 0; text: "Brak wyników"; color: pane.subtle }
        Column {
            x: list.x; y: pane.height-108
            Repeater {
                model: ["Pliki", "Ustawienia", "Zasilanie i sesja"]
                delegate: Rectangle {
                    width: list.width; height: 34; color: shortcut.containsMouse ? pane.hover : "transparent"
                    Kirigami.Icon { x: 5; y: 7; width: 20; height: 20; isMask: true; color: pane.ink; source: ["folder-symbolic", "settings-configure", "system-shutdown"][index] }
                    Text { x: 39; anchors.verticalCenter: parent.verticalCenter; color: pane.ink; text: modelData }
                    MouseArea {
                        id: shortcut
                        anchors.fill: parent; hoverEnabled: true
                        onClicked: {
                            if (index === 2) pane.context("",mapToItem(pane,0,height),true)
                            else {
                                const app = index ? "systemsettings.desktop" : "org.kde.dolphin.desktop"
                                for (let i=0; i<icons.count; ++i)
                                    if (icons.itemAt(i)?.app === app) { pane.launch(list.model,i); return }
                            }
                        }
                    }
                }
            }
        }
        Text { x: grid.x; y: 19; text: "Przypięte"; color: pane.ink; font.pixelSize: 14 }
        Flickable {
            id: grid
            x: list.width+29; y: 52; width: pane.width-x-9; height: pane.height-y-6
            readonly property int cell: Math.floor(width/Tiles.columns)
            contentWidth: width
            contentHeight: Math.max(height,cell*(pane.layout.reduce((n,t) => Math.max(n,t.y+Tiles.heights[t.size]),0)+1))
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            QQC.ScrollBar.vertical: QQC.ScrollBar { width: 4 }
            Text {
                visible: pane.layout.length === 0
                width: grid.width-20; wrapMode: Text.WordWrap; color: pane.subtle
                text: "Kliknij program prawym przyciskiem myszy i wybierz „Przypnij do menu”."
            }
            Repeater {
                id: icons
                model: list.model
                delegate: Rectangle {
                    id: tile
                    readonly property string app: String(model.favoriteId || "").replace(/^applications:/,"")
                    readonly property var slot: pane.layout.find(t => t.app === app)
                    readonly property int scaleIndex: slot?.size ?? 1
                    visible: !!slot
                    x: (slot?.x ?? 0)*grid.cell; y: (slot?.y ?? 0)*grid.cell
                    width: Tiles.widths[scaleIndex]*grid.cell-4
                    height: Tiles.heights[scaleIndex]*grid.cell-4
                    readonly property color tone: ["#096bb3","#087d97","#1564b0","#1876af","#385699","#685199","#14649e","#235681","#137e80"][index%9]
                    color: pane.blend(tone,pane.dark ? 0.68 : 0.24)
                    opacity: pane.dragging === app ? 0.4 : 1
                    border.width: tileHit.containsMouse ? 2 : 0; border.color: pane.accent
                    Kirigami.Icon {
                        width: Math.min(64,parent.height*0.46); height: width
                        anchors.centerIn: parent; anchors.verticalCenterOffset: tile.scaleIndex ? -6 : 0
                        source: model.decoration
                    }
                    Text {
                        visible: tile.scaleIndex !== 0
                        x: 7; width: parent.width-12; anchors.bottom: parent.bottom; anchors.bottomMargin: 6
                        font.pixelSize: 12; color: pane.ink; elide: Text.ElideRight
                        text: (model.display || "").replace("Ustawienia systemowe","Ustawienia").replace("Monitor systemowy","Monitor")
                    }
                    QQC.ToolTip.visible: tileHit.containsMouse && !tileHit.pressed && !popup.visible && tile.scaleIndex === 0
                    QQC.ToolTip.text: model.display || ""
                    MouseArea {
                        id: tileHit
                        anchors.fill: parent; hoverEnabled: true; preventStealing: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        property point origin
                        onPressed: mouse => origin = Qt.point(mouse.x,mouse.y)
                        onPositionChanged: mouse => {
                            if (!(pressedButtons & Qt.LeftButton)) return
                            if (!pane.dragging && Math.hypot(mouse.x-origin.x,mouse.y-origin.y)<8) return
                            pane.dragging = tile.app
                            preview.size = tile.scaleIndex
                            preview.offset = origin
                            preview.cursor = mapToItem(grid,mouse.x,mouse.y)
                        }
                        onCanceled: pane.dragging = ""
                        onReleased: mouse => {
                            if (pane.dragging) {
                                if (preview.inside) pane.change(tile.app,tile.scaleIndex,preview.col,preview.row)
                                pane.dragging = ""
                            } else if (containsMouse) {
                                if (mouse.button === Qt.RightButton) pane.context(tile.app,mapToItem(pane,mouse.x,mouse.y))
                                else pane.launch(list.model,index)
                            }
                        }
                    }
                }
            }
            Rectangle {
                id: preview
                property int size
                property point offset
                property point cursor
                readonly property bool inside: cursor.x>=0 && cursor.x<grid.width && cursor.y>=0 && cursor.y<grid.height
                readonly property int col: Math.max(0, Math.min(Tiles.columns-Tiles.widths[size], Math.round((cursor.x-offset.x)/grid.cell)))
                readonly property int row: Math.max(0, Math.round((cursor.y+grid.contentY-offset.y)/grid.cell))
                visible: !!pane.dragging && inside
                x: col*grid.cell; y: row*grid.cell
                width: Tiles.widths[size]*grid.cell-4; height: Tiles.heights[size]*grid.cell-4
                color: Qt.rgba(pane.accent.r,pane.accent.g,pane.accent.b,0.4); border.color: pane.accent; border.width: 2; z: 2
                Timer {
                    interval: 60; repeat: true; running: preview.visible
                    onTriggered: grid.contentY = Math.max(0,Math.min(grid.contentHeight-grid.height,
                        grid.contentY+(preview.cursor.y<22 ? -12 : preview.cursor.y>grid.height-22 ? 12 : 0)))
                }
            }
        }
        MouseArea {
            anchors.fill: parent; visible: popup.visible
            acceptedButtons: Qt.AllButtons
            onPressed: popup.visible = false
            onWheel: wheel => wheel.accepted = true
        }
        Rectangle {
            id: popup
            property real anchorY
            y: Math.max(6, Math.min(anchorY, pane.height-height-8))
            visible: false; width: 207; height: entries.height+10
            color: pane.surface; border.color: pane.blend(pane.ink,0.28)
            Column {
                id: entries
                x: 5; y: 5; width: parent.width-10
                Repeater {
                    model: pane.sessionMenu ? power : null
                    delegate: QQC.Button {
                        width: entries.width; height: 34; text: model.display
                        onClicked: pane.launch(power,index)
                    }
                }
                Repeater {
                    model: pane.sessionMenu ? [] : pane.selection ? ["Odepnij od menu","Mały","Średni","Szeroki","Duży"] : ["Przypnij do menu"]
                    delegate: Rectangle {
                        width: entries.width; height: 34; color: choice.containsMouse ? pane.hover : "transparent"
                        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; color: pane.ink; text: modelData }
                        Text { x: 168; y: 7; color: pane.ink; text: pane.selection?.size === index-1 ? "✓" : "" }
                        MouseArea {
                            id: choice
                            anchors.fill: parent; hoverEnabled: true
                            onClicked: pane.change(pane.selected,pane.selection ? index-1 : 1)
                        }
                    }
                }
            }
        }
    }
}
