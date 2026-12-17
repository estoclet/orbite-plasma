import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root
    property date now: new Date()
    readonly property string image: String(root.configuration.Image || "")
    Rectangle {
        anchors.fill: parent
        visible: root.image === ""
        gradient: Gradient {
            GradientStop { position: 0; color: "#2B1D41" }
            GradientStop { position: 1; color: "#100C1B" }
        }
    }
    Timer { interval: 1000; repeat: true; running: true; onTriggered: root.now = new Date() }
    Image {
        anchors.fill: parent
        source: root.image
        visible: root.image !== ""
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle { anchors.fill: parent; color: "#450b0521" }
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height*0.115
        spacing: 4
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            font.family: "IBM Plex Mono"; font.pixelSize: root.height*0.018
            font.letterSpacing: 4; color: "#fff3ff"
            text: root.now.toLocaleDateString(Qt.locale(), "dddd d MMMM").toUpperCase()
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            font.family: "Ubuntu Sans"; font.weight: Font.Light; font.pixelSize: root.height*0.143
            color: "#fffaff"; textFormat: Text.StyledText
            text: Qt.formatTime(root.now,"hh") + " <font color='#efbaff'>" + Qt.formatTime(root.now,"mm") + "</font>"
        }
    }
}
