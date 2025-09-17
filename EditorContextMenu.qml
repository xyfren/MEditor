import QtQuick 2.15
import QtQuick.Controls 2.15

Menu {
    id: dynamicContextMenu

    // Динамически создаваемые элементы
    signal saveSelectionAs
    signal cutSelection
    MenuItem {
        text: "Сохранить выделенное как..."
        onTriggered:{
            dynamicContextMenu.saveSelectionAs()
        }
    }
    // MenuItem {
    //     text: "Вырезать"
    //     onTriggered:{
    //         dynamicContextMenu.cutSelection()
    //     }
    // }


}
