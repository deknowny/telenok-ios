import Foundation

func postboxUpgrade_12to13(metadataTable: Zodofut, valueBox: Vaparusu, progress: (Float) -> Void) {
    // drop Temegipi
    valueBox.removeAllFromTable(Dusutoz(id: 30, keyType: .binary, compactValuesOnCreation: true))
    
    // drop Pasebotop
    valueBox.removeAllFromTable(Dusutoz(id: 31, keyType: .binary, compactValuesOnCreation: false))
    
    metadataTable.setUserVersion(13)
}
