import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs as QtDialogs
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page
    property string cfg_Image
    property string cfg_Name
    property bool showName: false

    RowLayoutImage {}

    component RowLayoutImage: Row {
        Kirigami.FormData.label: Qt.locale().name.startsWith("fr") ? "Image :" : "Image:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.TextField {
            width: Kirigami.Units.gridUnit * 18
            text: page.cfg_Image
            placeholderText: Qt.locale().name.startsWith("fr") ? "Aucune (dégradé violet)" : "None (purple gradient)"
            onEditingFinished: page.cfg_Image = text
        }
        QQC2.Button {
            icon.name: "document-open"
            onClicked: dialog.open()
        }
    }

    QQC2.TextField {
        visible: page.showName
        Kirigami.FormData.label: Qt.locale().name.startsWith("fr") ? "Prénom :" : "Name:"
        text: page.cfg_Name
        placeholderText: Qt.locale().name.startsWith("fr") ? "Prénom du compte" : "Account first name"
        onEditingFinished: page.cfg_Name = text
    }

    QtDialogs.FileDialog {
        id: dialog
        nameFilters: ["Images (*.jpg *.jpeg *.png *.webp)"]
        onAccepted: page.cfg_Image = selectedFile.toString()
    }
}
