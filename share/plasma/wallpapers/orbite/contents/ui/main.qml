import QtQuick
import org.kde.plasma.plasmoid
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.private.battery as Power
import org.kde.plasma.private.mpris as Media
import org.kde.coreaddons as KCoreAddons

WallpaperItem {
    id: root
    property date now: new Date()
    readonly property bool live: power.pluggedIn || !power.hasBatteries
    property real phase: 0
    property real unit: Math.min(width/1920,height/1080)
    readonly property string image: String(root.configuration.Image || "")
    Rectangle {
        anchors.fill: parent
        visible: root.image === ""
        gradient: Gradient {
            GradientStop { position: 0; color: "#2B1D41" }
            GradientStop { position: 1; color: "#100C1B" }
        }
    }
    readonly property bool fr: Qt.locale().name.startsWith("fr")
    KCoreAddons.KUser { id: compte }
    readonly property string prenom: (String(root.configuration.Name || "") || String(compte.fullName || compte.loginName).split(" ")[0]).toUpperCase()
    Power.BatteryControlModel { id: power }
    Media.Mpris2Model { id: music }
    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage"; updateRateLimit: root.live ? 3000 : 15000 }
    Sensors.Sensor { id: ram; sensorId: "memory/physical/usedPercent"; updateRateLimit: root.live ? 4000 : 15000 }
    Sensors.Sensor { id: temp; sensorId: "cpu/all/averageTemperature"; updateRateLimit: 7000 }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now=new Date() }
    HoverHandler { id: mouse; blocking: false }
    Image {
        source: root.image
        visible: root.image !== ""
        width: root.width+30; height: root.height+30; fillMode: Image.PreserveAspectCrop
        x: -15 + (root.live && mouse.hovered ? (mouse.point.position.x/root.width-0.5)*22 : 0)
        y: -15 + (root.live && mouse.hovered ? (mouse.point.position.y/root.height-0.5)*15 : 0)
        Behavior on x { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#340b0624" }
            GradientStop { position: 0.6; color: "transparent" }
            GradientStop { position: 1; color: "#ad090518" }
        }
    }
    Rectangle { anchors.fill: parent; color: root.now.getHours() < 7 || root.now.getHours() >= 20 ? "#19180641" : "#09ff9672" }
    Timer {
        repeat: true; interval: 100; running: root.live && root.visible
        onTriggered: root.phase = (root.phase + 0.005) % (2*Math.PI)
    }
    Repeater {
        model: 17
        Rectangle {
            required property int index
            property real t: root.phase + index*4.39
            x: root.width*(0.05+((index*73)%97)/108)+10*Math.sin(t)
            y: root.height*(0.12+((index*43)%83)/110)+23*Math.cos(t)
            width: index%3+1; height: width; radius: width
            color: "#fff1ff"; opacity: 0.34+0.29*Math.sin(t)
        }
    }
    component Label: Text {
        color: "#fbf5ff"; font.family: "IBM Plex Mono"; font.pixelSize: 15
        font.letterSpacing: 2; style: Text.Raised; styleColor: "#620d0324"
        textFormat: Text.PlainText
    }
    Column {
        x: root.width*0.095; y: root.height*0.25
        scale: root.unit; transformOrigin: Item.TopLeft
        Label { text: root.now.toLocaleDateString(Qt.locale(),"dddd  d  MMMM").toUpperCase(); font.letterSpacing: 4 }
        Row {
            spacing: 24
            Repeater {
                model: ["hh","mm"]
                Text {
                    required property string modelData
                    text: Qt.formatTime(root.now,modelData)
                    font.family: "Ubuntu Sans"; font.weight: Font.Light; font.pixelSize: 128
                    font.letterSpacing: -6; color: modelData==="hh" ? "#fffaff" : "#efbaff"
                }
            }
        }
        Row {
            spacing: 15
            Rectangle { width: 40; height: 2; color: "#f895e9"; anchors.verticalCenter: parent.verticalCenter }
            Label { text: (root.fr ? (root.now.getHours()<18 ? "BONJOUR" : "BONSOIR") : (root.now.getHours()<12 ? "GOOD MORNING" : root.now.getHours()<18 ? "GOOD AFTERNOON" : "GOOD EVENING"))+" "+root.prenom; font.pixelSize: 13; font.letterSpacing: 3 }
        }
    }
    Row {
        x: root.width*0.05; y: root.height*0.89; spacing: 28
        scale: root.unit; transformOrigin: Item.TopLeft
        Repeater {
            model: [cpu,ram,temp]
            Column {
                required property int index
                required property var modelData
                visible: modelData.value != null && isFinite(Number(modelData.value))
                spacing: 9
                Label { font.pixelSize: 13; font.letterSpacing: 1; text: ["CPU   ","RAM   ","TEMP  "][index]+Math.round(modelData.value)+(index===2 ? "°" : "%") }
                Rectangle { width: 94; height: 3; color: "#42dac6ff"; radius: 2
                    Rectangle { width: parent.width*Math.min(1,Math.max(0,Number(modelData.value)||0)/100); height: 3; radius: 2; color: ["#bdadff","#f58de5","#9de8ed"][index] }
                }
            }
        }
    }
    Row {
        readonly property var player: music.currentPlayer
        visible: !!player && player.playbackStatus===Media.PlaybackStatus.Playing
        anchors.right: parent.right; anchors.rightMargin: root.width*0.05
        y: root.height*0.86; spacing: 16; scale: root.unit; transformOrigin: Item.TopRight
        Image { source: parent.visible && String(parent.player.artUrl).startsWith("file:") ? parent.player.artUrl : ""; visible: status===Image.Ready; width: 62; height: 62; fillMode: Image.PreserveAspectCrop }
        Column {
            spacing: 6
            Label { width: 290; elide: Text.ElideRight; text: parent.parent.player?.track ?? ""; font.letterSpacing: 0 }
            Label { width: 290; elide: Text.ElideRight; text: parent.parent.player?.artist ?? ""; color: "#e1b5ff"; font.pixelSize: 13 }
        }
    }
}
