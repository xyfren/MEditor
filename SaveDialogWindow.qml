import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Dialogs
import QtQuick.Layouts
import Qt.labs.platform 1.1
import pathchecker



ApplicationWindow {
    id: root
    width: 250
    height: 130
    title: "Coхранить как"
    flags: Qt.Dialog | Qt.WindowTitleHint | Qt.WindowCloseButtonHint
    modality:Qt.ApplicationModal
    maximumHeight: height
    maximumWidth: width
    minimumHeight: height
    minimumWidth: width
    signal save(string filePath,string fileName,string fileFormat)
    GridLayout{
        anchors.margins: 10
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        rows: 3
        columns: 3
        Text{
            Layout.row: 0
            Layout.column: 0
            Layout.alignment: Qt.AlignRight
            horizontalAlignment: Text.AlignRight
            text:"Формат:"
        }
        ComboBox {
            id:format
            Layout.row: 0
            Layout.column: 1
            Layout.preferredWidth: 140

            model: ["mp3", "wav"]
        }
        Text{
            Layout.row: 1
            Layout.column: 0
            Layout.alignment: Qt.AlignRight
            horizontalAlignment: Text.AlignRight
            text:"Имя файла:"
        }

        TextField{
            id:filename
            Layout.row: 1
            Layout.column: 1
            Layout.fillWidth: true

        }
        Text{
            Layout.row: 2
            Layout.column: 0
            Layout.alignment: Qt.AlignRight
            horizontalAlignment: Text.AlignRight
            text:"Путь:"
        }
        TextField{
            id:path
            Layout.row: 2
            Layout.column: 1
            Layout.fillWidth: true

        }
        Button {
            Layout.row: 2
            Layout.column: 2
            Layout.preferredWidth: 25
            text: "..."
            onClicked: folderDialog.open()
        }
    }
    Row{
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.margins:5
        spacing: 30
        Button {
            text: "Cохранить"
            onClicked:{
                root.saveFile(path.text,filename.text,format.currentText)
            }
        }
        Button {
            text: "Отмена"
        }

    }


    FolderDialog {
        id: folderDialog
        title: "Выберите файл для сохранения"
        onAccepted:{
            var localpath = folderDialog.currentFolder.toString();
            localpath = localpath.replace(/^(file:\/{3})/,"");
            path.text = localpath;
        }

    }

    PathChecker{
        id :checker
    }

    function saveFile(filePath,fileName,fileFormat) {
        var exists = checker.pathExists(filePath);
        if (exists){
            // Последняя должна быть / ДОДЕЛАТЬ
            if (filePath[-1]!='/'){
                filePath+='/';
            }
            save(filePath,fileName,fileFormat)
            root.close()
        }
        else{
            console.log("Указанный путь "+filePath+" не существует")
        }
    }
}
