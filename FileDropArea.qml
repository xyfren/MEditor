import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts

Item {
    id: root

    signal audioDroped(string audioPath)
    Rectangle {
        anchors.fill: parent
        color: "#f0f0f0"
        DropArea {
            anchors.fill: parent
            onDropped: function(drop) {
                if (drop.hasUrls) {
                    if (drop.urls.length == 1){
                        var localpath = drop.urls[0].toString();
                        localpath = localpath.replace(/^(file:\/{3})/,"");
                        root.audioDroped(localpath);
                    }
                }
            }
        }

        Text {
            anchors.centerIn: parent
            text: "Перетащите сюда файлы"
            font.pointSize: 18
            color: "gray"
        }
    }
}
