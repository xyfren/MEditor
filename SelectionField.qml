import QtQuick 2.15

Rectangle {
    id: selectionField
    color: "#00000000"

    property real startSelection: selection.x
    property real endSelection: selection.x + selection.width
    property real sizeSelection: selection.width
    property bool resizing: false
    property bool sizing: false
    property bool selected: selection.visible

    property real predictionStartSelection: 0

    signal contextMenuCall

    MouseArea{
        anchors{
            fill: parent
        }
        cursorShape: Qt.IBeamCursor

        onDoubleClicked:{
            selection.visible = true
            selection.x = selectionField.x
            selection.width = selectionField.width
        }

        onPressed:(mouse)=> {
            selectionField.sizing = true
            drag.axis = Drag.XAxis
            selectionField.predictionStartSelection = mouse.x
        }
        onPositionChanged:{
            if (pressed) {
                if (mouseX - selectionField.predictionStartSelection >= 20){
                    var newWidth = mouseX - selectionField.predictionStartSelection
                    // console.log(mouseX)
                    if (newWidth >= 20 && newWidth <= selectionField.width-selection.x) {
                        selection.visible = true
                        selection.x = selectionField.predictionStartSelection
                        selection.width = newWidth

                    }
                }
            }
        }
        onReleased:(mouse)=> {
            selectionField.sizing = false
            if (selectionField.predictionStartSelection == mouse.x && (mouse.x < selection.x || (selection.x + selection.width) < mouse.x )){
                selection.visible= false
            }
        }

    }

    Rectangle{
        id:selection
        visible:false
        color: "#550000ff"
        border.color: "blue"
        border.width: 1
        x: 100
        width: 100
        height:selectionField.height
        // Перемещение области
        // MouseArea {
        //     anchors{
        //         fill: parent
        //         leftMargin: 10
        //         rightMargin:10
        //     }
        //     cursorShape: Qt.SizeHorCursor
            // drag{
            //     target: selection
            //     axis: Drag.XAxis
            //     minimumX: 0
            //     maximumX: selectionField.width - selection.width
            // }
        // }
        // states: State {
        //     when: resizeHandler.containsMouse || root.resizing
        //     PropertyChanges {
        //         target: root
        //         border.color: "darkblue"
        //         border.width: 3
        //     }
        // }
        //CONTEXTMENUCALLER
        MouseArea{
            anchors.fill:parent
            acceptedButtons: Qt.RightButton
            onClicked:{
                selectionField.contextMenuCall();
            }
        }
        transitions: Transition {
            PropertyAnimation {
                properties: "border.color, border.width"
                duration: 20
            }
        }
        //MARKERS
        Rectangle{
            id:markerL
            anchors{
                horizontalCenter: selection.left
            }
            width: 10
            height: selectionField.height
            color:"#00000000"
            MouseArea{
                id: resizeHandlerL
                anchors.fill: parent
                cursorShape: Qt.SplitHCursor
                onPressed: {
                    selectionField.resizing = true
                    drag.axis = Drag.XAxis
                }
                onPositionChanged: {
                    if (pressed) {
                        var newWidth = selection.width - mouseX
                        if (newWidth >= 20 && newWidth <= selection.x + selection.width) {
                            selection.x += mouseX
                            selection.width = newWidth

                        }
                    }
                }
                onReleased: {
                    selectionField.resizing = false
                }
            }
        }
        Rectangle{
            id:markerR
            anchors{
                horizontalCenter: selection.right
            }
            width: 10
            height: selectionField.height
            color:"#00000000"
            MouseArea{
                id: resizeHandlerR
                anchors.fill: parent
                cursorShape: Qt.SplitHCursor
                onPressed: {
                    selectionField.resizing = true
                    drag.axis = Drag.XAxis
                }
                onPositionChanged: {
                    if (pressed) {
                        var newWidth = selection.width + mouseX
                        if (newWidth >= 20 && newWidth <= selectionField.width-selection.x) {
                            selection.width = newWidth

                        }
                    }
                }
                onReleased: {
                    selectionField.resizing = false
                }
            }
        }
    }
}

    // Правая ручка для изменения ширины
    // Rectangle {
    //     width: 8
    //     height: parent.height
    //     anchors.right: parent.right
    //     anchors.verticalCenter: parent.verticalCenter
    //     color: "white"
    //     opacity: 0.7
    //     radius: 2

    //     MouseArea {
    //         id: resizeHandler
    //         anchors.fill: parent
    //         cursorShape: Qt.SizeHorCursor
    //         hoverEnabled: true

    //         onPressed: {
    //             root.resizing = true
    //             drag.axis = Drag.XAxis
    //         }

    //         onPositionChanged: {
    //             if (pressed) {
    //                 var newWidth = root.width + mouseX
    //                 if (newWidth >= root.minWidth && newWidth <= root.maxWidth) {
    //                     root.width = newWidth
    //                     root.widthChanged(newWidth)
    //                 }
    //             }
    //         }

    //         onReleased: {
    //             root.resizing = false
    //         }
    //     }


    // Эффект при наведении

