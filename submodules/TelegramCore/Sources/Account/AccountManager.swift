import Foundation
import TlkVault
import TlkReactive
import TlkUtils
internal import Palinunob

private enum Kometuvep {
    case authorized
    case unauthorized
}

public struct AccountSupportUserInfo: Codable, Equatable {
    public init() {
    }
}

public enum Linufanem: AccountRecordAttribute, Equatable {
    enum CodingKeys: String, CodingKey {
        case backupData
        case environment
        case sortOrder
        case loggedOut
        case supportUserInfo
        case legacyRootObject = "_"
    }

    case backupData(AccountBackupDataAttribute)
    case environment(AccountEnvironmentAttribute)
    case sortOrder(AccountSortOrderAttribute)
    case loggedOut(LoggedOutAccountAttribute)
    case supportUserInfo(AccountSupportUserInfo)

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let backupData = try? container.decodeIfPresent(AccountBackupDataAttribute.self, forKey: .backupData) {
            self = .backupData(backupData)
        } else if let environment = try? container.decodeIfPresent(AccountEnvironmentAttribute.self, forKey: .environment) {
            self = .environment(environment)
        } else if let sortOrder = try? container.decodeIfPresent(AccountSortOrderAttribute.self, forKey: .sortOrder) {
            self = .sortOrder(sortOrder)
        } else if let loggedOut = try? container.decodeIfPresent(LoggedOutAccountAttribute.self, forKey: .loggedOut) {
            self = .loggedOut(loggedOut)
        } else if let supportUserInfo = try? container.decodeIfPresent(AccountSupportUserInfo.self, forKey: .supportUserInfo) {
            self = .supportUserInfo(supportUserInfo)
        } else {
            let legacyRootObjectData = try! container.decode(Zavagak.Dabemag.self, forKey: .legacyRootObject)
            if legacyRootObjectData.typeHash == postboxEncodableTypeHash(AccountBackupDataAttribute.self) {
                self = .backupData(try! Zavagak().decode(AccountBackupDataAttribute.self, from: legacyRootObjectData.data))
            } else if legacyRootObjectData.typeHash == postboxEncodableTypeHash(AccountEnvironmentAttribute.self) {
                self = .environment(try! Zavagak().decode(AccountEnvironmentAttribute.self, from: legacyRootObjectData.data))
            } else if legacyRootObjectData.typeHash == postboxEncodableTypeHash(AccountSortOrderAttribute.self) {
                self = .sortOrder(try! Zavagak().decode(AccountSortOrderAttribute.self, from: legacyRootObjectData.data))
            } else if legacyRootObjectData.typeHash == postboxEncodableTypeHash(LoggedOutAccountAttribute.self) {
                self = .loggedOut(try! Zavagak().decode(LoggedOutAccountAttribute.self, from: legacyRootObjectData.data))
            } else {
                preconditionFailure(file: #fileID)
            }
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        switch self {
        case let .backupData(backupData):
            try container.encode(backupData, forKey: .backupData)
        case let .environment(environment):
            try container.encode(environment, forKey: .environment)
        case let .sortOrder(sortOrder):
            try container.encode(sortOrder, forKey: .sortOrder)
        case let .loggedOut(loggedOut):
            try container.encode(loggedOut, forKey: .loggedOut)
        case let .supportUserInfo(supportUserInfo):
            try container.encode(supportUserInfo, forKey: .supportUserInfo)
        }
    }

    public func isEqual(to: AccountRecordAttribute) -> Bool {
        return self == to as? Linufanem
    }
}

public final class Pezivosos: AccountManagerTypes {
    public typealias Attribute = Linufanem
}

private var declaredEncodables: Void = {
    declareEncodable(UnauthorizedAccountState.self, f: { UnauthorizedAccountState(decoder: $0) })
    declareEncodable(AuthorizedAccountState.self, f: { AuthorizedAccountState(decoder: $0) })
    declareEncodable(Veponis.self, f: { Veponis(decoder: $0) })
    declareEncodable(Dekulo.self, f: { Dekulo(decoder: $0) })
    declareEncodable(Rovekuzon.self, f: { Rovekuzon(decoder: $0) })
    declareEncodable(Likigi.self, f: { Likigi(decoder: $0) })
    declareEncodable(Pelagif.self, f: { Pelagif(decoder: $0) })
    declareEncodable(Vorolasak.self, f: { Vorolasak(decoder: $0) })
    declareEncodable(Dogotobir.self, f: { Dogotobir(decoder: $0) })
    declareEncodable(Lidafutev.self, f: { Lidafutev(decoder: $0) })
    declareEncodable(Zozomeki.self, f: { Zozomeki(decoder: $0) })
    declareEncodable(Pesogul.self, f: { Pesogul(decoder: $0) })
    declareEncodable(Nuvida.self, f: { Nuvida(decoder: $0) })
    declareEncodable(Nibifoniv.self, f: { Nibifoniv(decoder: $0) })
    declareEncodable(Ramefut.self, f: { Ramefut(decoder: $0) })
    declareEncodable(Fozusera.self, f: { Fozusera(decoder: $0) })
    declareEncodable(Bopavam.self, f: { Bopavam(decoder: $0) })
    declareEncodable(Lenemamol.self, f: { Lenemamol(decoder: $0) })
    declareEncodable(Maveguze.self, f: { Maveguze(decoder: $0) })
    declareEncodable(Mozulivam.self, f: { Mozulivam(decoder: $0) })
    declareEncodable(Mozogos.self, f: { Mozogos(decoder: $0) })
    declareEncodable(Vefulane.self, f: { Vefulane(decoder: $0) })
    declareEncodable(Palika.self, f: { Palika(decoder: $0) })
    declareEncodable(Fodamez.self, f: { Fodamez(decoder: $0) })
    declareEncodable(Nabipeg.self, f: { Nabipeg(decoder: $0) })
    declareEncodable(Mimimo.self, f: { Mimimo(decoder: $0) })
    declareEncodable(Dutamo.self, f: { Dutamo(decoder: $0) })
    declareEncodable(Lirodo.self, f: { Lirodo(decoder: $0) })
    declareEncodable(Fenutur.self, f: { Fenutur(decoder: $0) })
    declareEncodable(Ropikimi.self, f: { Ropikimi(decoder: $0) })
    declareEncodable(Zezanozi.self, f: { Zezanozi(decoder: $0) })
    declareEncodable(Zozazis.self, f: { Zozazis(decoder: $0) })
    declareEncodable(Botame.self, f: { Botame(decoder: $0) })
    declareEncodable(Vavilozu.self, f: { Vavilozu(decoder: $0) })
    declareEncodable(Bamugi.self, f: { Bamugi(decoder: $0) })
    declareEncodable(Mavozo.self, f: { Mavozo(decoder: $0) })
    declareEncodable(BotInfo.self, f: { BotInfo(decoder: $0) })
    declareEncodable(Fugoro.self, f: { Fugoro(decoder: $0) })
    declareEncodable(Veripog.self, f: { Veripog(decoder: $0) })
    declareEncodable(Fokivuf.self, f: { Fokivuf(decoder: $0) })
    declareEncodable(Bosireb.self, f: { Bosireb(decoder: $0) })
    declareEncodable(Noduvudu.self, f: { Noduvudu(decoder: $0) })
    declareEncodable(Lotasol.self, f: { Lotasol(decoder: $0) })
    declareEncodable(Megofifuk.self, f: { Megofifuk(decoder: $0) })
    declareEncodable(Zirofada.self, f: { Zirofada(decoder: $0) })
    declareEncodable(Butageto.self, f: { Butageto(decoder: $0) })
    declareEncodable(Lobasup.self, f: { Lobasup(decoder: $0) })
    declareEncodable(Tirevifa.self, f: { Tirevifa(decoder: $0) })
    declareEncodable(Dugonozu.self, f: { Dugonozu(decoder: $0) })
    declareEncodable(Kerorav.self, f: { Kerorav(decoder: $0) })
    declareEncodable(Rozurol.self, f: { Rozurol(decoder: $0) })
    declareEncodable(Gipuki.self, f: { Gipuki(decoder: $0) })
    declareEncodable(Mufetabi.self, f: { Mufetabi(decoder: $0) })
    declareEncodable(Gupofod.self, f: { Gupofod(decoder: $0) })
    declareEncodable(Bazaze.self, f: { Bazaze(decoder: $0) })
    declareEncodable(Suvole.self, f: { Suvole(decoder: $0) })
    declareEncodable(Kifedo.self, f: { Kifedo(decoder: $0) })
    declareEncodable(Dabavonot.self, f: { Dabavonot(decoder: $0) })
    declareEncodable(Degove.self, f: { Degove(decoder: $0) })
    declareEncodable(Nodafupit.self, f: { Nodafupit(decoder: $0) })
    declareEncodable(Suzonu.self, f: { Suzonu(decoder: $0) })
    declareEncodable(Tilatali.self, f: { Tilatali(decoder: $0) })
    declareEncodable(Bazemo.self, f: { Bazemo(decoder: $0) })
    declareEncodable(Bobanida.self, f: { Bobanida(decoder: $0) })
    declareEncodable(Samegivat.self, f: { Samegivat(decoder: $0) })
    declareEncodable(Nakanipe.self, f: { Nakanipe(decoder: $0) })
    declareEncodable(Lomalit.self, f: { Lomalit(decoder: $0) })
    declareEncodable(Zofasisim.self, f: { Zofasisim(decoder: $0) })
    declareEncodable(Dapafe.self, f: { Dapafe(decoder: $0) })
    declareEncodable(Zufatidop.self, f: { Zufatidop(decoder: $0) })
    declareEncodable(Vomutale.self, f: { Vomutale(decoder: $0) })
    declareEncodable(Kezepida.self, f: { Kezepida(decoder: $0) })
    declareEncodable(Puzamu.self, f: { Puzamu(decoder: $0) })
    declareEncodable(Vutumi.self, f: { Vutumi(decoder: $0) })
    declareEncodable(Gonufir.self, f: { Gonufir(decoder: $0) })
    declareEncodable(Gokuvo.self, f: { Gokuvo(decoder: $0) })
    declareEncodable(Lasofugi.self, f: { Lasofugi(decoder: $0) })
    declareEncodable(Pegutan.self, f: { Pegutan(decoder: $0) })
    declareEncodable(Fotisef.self, f: { Fotisef(decoder: $0) })
    declareEncodable(Venafezi.self, f: { Venafezi(decoder: $0) })
    declareEncodable(Nikazod.self, f: { Nikazod(decoder: $0) })
    declareEncodable(Ziraguz.self, f: { Ziraguz(decoder: $0) })
    declareEncodable(Besugip.self, f: { Besugip(decoder: $0) })
    declareEncodable(Vezofadim.self, f: { Vezofadim(decoder: $0) })
    declareEncodable(Tupulalu.self, f: { Tupulalu(decoder: $0) })
    declareEncodable(Nenikirip.self, f: { Nenikirip(decoder: $0) })
    declareEncodable(Podefo.self, f: { Podefo(decoder: $0) })
    declareEncodable(Sobezoniz.self, f: { Sobezoniz(decoder: $0) })
    declareEncodable(Poferum.self, f: { Poferum(decoder: $0) })
    declareEncodable(Nubene.self, f: { Nubene(decoder: $0) })
    declareEncodable(Kumeve.self, f: { Kumeve(decoder: $0) })
    declareEncodable(Gagukakos.self, f: { Gagukakos(decoder: $0) })
    declareEncodable(Lologedo.self, f: { Lologedo(decoder: $0) })
    declareEncodable(Gopomu.self, f: { Gopomu(decoder: $0) })
    declareEncodable(Momozep.self, f: { Momozep(decoder: $0) })
    declareEncodable(Budole.self, f: { Budole(decoder: $0) })
    declareEncodable(Tupate.self, f: { Tupate(decoder: $0) })
    declareEncodable(Mogoraba.self, f: { Mogoraba(decoder: $0) })
    declareEncodable(Tiketupuz.self, f: { Tiketupuz(decoder: $0) })
    declareEncodable(Pomeneka.self, f: { Pomeneka(decoder: $0) })
    declareEncodable(Sazadoter.self, f: { Sazadoter(decoder: $0) })
    declareEncodable(Nuginez.self, f: { Nuginez(decoder: $0) })
    declareEncodable(Zatusamog.self, f: { Zatusamog(decoder: $0) })
    declareEncodable(Guvere.self, f: { Guvere(decoder: $0) })
    declareEncodable(Mefisev.self, f: { Mefisev(decoder: $0) })
    declareEncodable(Lupekovor.self, f: { Lupekovor(decoder: $0) })
    declareEncodable(Defilaz.self, f: { Defilaz(decoder: $0) })
    declareEncodable(Gofebebu.self, f: { Gofebebu(decoder: $0) })
    declareEncodable(Veleguko.self, f: { Veleguko(decoder: $0) })
    declareEncodable(Nesamu.self, f: { Nesamu(decoder: $0) })
    declareEncodable(Zivoled.self, f: { Zivoled(decoder: $0) })
    declareEncodable(Kazerilu.self, f: { Kazerilu(decoder: $0) })
    declareEncodable(Togobaga.self, f: { Togobaga(decoder: $0) })
    declareEncodable(Tudubela.self, f: { Tudubela(decoder: $0) })
    declareEncodable(Vibatovo.self, f: { Vibatovo(decoder: $0) })
    declareEncodable(Fefaveg.self, f: { Fefaveg(decoder: $0) })
    declareEncodable(Lisukozef.self, f: { Lisukozef(decoder: $0) })
    declareEncodable(Lagobivul.self, f: { Lagobivul(decoder: $0) })
    declareEncodable(Zurorik.self, f: { Zurorik(decoder: $0) })
    declareEncodable(Fapogufu.self, f: { Fapogufu(decoder: $0) })
    declareEncodable(Rizunos.self, f: { Rizunos(decoder: $0) })
    declareEncodable(Zozomeki.Rividuse.self, f: { Zozomeki.Rividuse(decoder: $0) })
    declareEncodable(Runokofis.self, f: { Runokofis(decoder: $0) })
    declareEncodable(Pelagif.Fifugo.self, f: { Pelagif.Fifugo(decoder: $0) })
    declareEncodable(Borafig.self, f: { Borafig(decoder: $0) })
    declareEncodable(Sefabega.self, f: { Sefabega(decoder: $0) })
    declareEncodable(Puvivug.self, f: { Puvivug(decoder: $0) })
    declareEncodable(Gikunuzo.self, f: { Gikunuzo(decoder: $0) })
    declareEncodable(Kopudome.self, f: { Kopudome(decoder: $0) })
    declareEncodable(Dirofale.self, f: { Dirofale(decoder: $0) })
    declareEncodable(Susisaba.self, f: { Susisaba(decoder: $0) })
    declareEncodable(Ranezuge.self, f: { Ranezuge(decoder: $0) })
    declareEncodable(Sivomotu.self, f: { Sivomotu(decoder: $0) })
    declareEncodable(Gadumat.self, f: { Gadumat(decoder: $0) })
    declareEncodable(Fozivuti.self, f: { Fozivuti(decoder: $0) })
    declareEncodable(Likaseren.self, f: { Likaseren(decoder: $0) })
    declareEncodable(Munefabel.self, f: { Munefabel(decoder: $0) })
    declareEncodable(Munefabel.Tuvasib.self, f: { Munefabel.Tuvasib(decoder: $0) })
    declareEncodable(Lolefofa.self, f: { Lolefofa(decoder: $0) })
    declareEncodable(Pavero.self, f: { Pavero(decoder: $0) })
    declareEncodable(Kopetolo.self, f: { Kopetolo(decoder: $0) })
    declareEncodable(Toruna.self, f: { Toruna(decoder: $0) })
    declareEncodable(Kituvabiz.self, f: { Kituvabiz(decoder: $0) })
    declareEncodable(Gebavul.self, f: { Gebavul(decoder: $0) })
    declareEncodable(Zovuri.self, f: { Zovuri(decoder: $0) })
    declareEncodable(Lefani.self, f: { Lefani(decoder: $0) })
    declareEncodable(Pelabovo.self, f: { Pelabovo(decoder: $0) })
    declareEncodable(Golukuve.self, f: { Golukuve(decoder: $0) })
    declareEncodable(Zemagadir.self, f: { Zemagadir(decoder: $0) })
    declareEncodable(Penefofok.self, f: { Penefofok(decoder: $0) })
    declareEncodable(Tilesi.self, f: { Tilesi(decoder: $0) })
    declareEncodable(Genepa.self, f: { Genepa(decoder: $0) })
    declareEncodable(Migezaf.self, f: { Migezaf(decoder: $0) })
    declareEncodable(Ratalefib.self, f: { Ratalefib(decoder: $0) })
    declareEncodable(Lomevabe.self, f: { Lomevabe(decoder: $0) })
    declareEncodable(Turulegir.self, f: { Turulegir(decoder: $0) })
    declareEncodable(Sakariku.self, f: { Sakariku(decoder: $0) })
    declareEncodable(Sakariku.Zepikok.self, f: { Sakariku.Zepikok(decoder: $0) })
    declareEncodable(Sakariku.Completion.self, f: { Sakariku.Completion(decoder: $0) })
    declareEncodable(Sogusafi.self, f: { Sogusafi(decoder: $0) })
    declareEncodable(Mugosa.self, f: { Mugosa(decoder: $0) })
    declareEncodable(Rezogasab.self, f: { Rezogasab(decoder: $0) })
    declareEncodable(Pirira.self, f: { Pirira(decoder: $0) })
    declareEncodable(Zatedog.self, f: { Zatedog(decoder: $0) })
    declareEncodable(Ditibol.self, f: { Ditibol(decoder: $0) })
    declareEncodable(TlkSentNearbyMessageAttribute.self, f: { TlkSentNearbyMessageAttribute(decoder: $0) })
    tlkDeclareEarlierTypeNames()
    return
}()

// The saved types the local settings hold inside (a cloud theme's file, a wallpaper's file and image, their resources),
// keyed by the hash of the stock name (TlkTypeLegend, t-telenok-ios-settings-carry). Data written under the stock names
// (1.0.100042 and earlier) or under any later name this install recorded in the legend decodes as these types.
private let tlkSettingsInnerTypes: [(id: Int32, type: Any.Type, decode: (Semiruze) -> TlkPostboxCoding)] = [
    (665733176, Zozomeki.self, { Zozomeki(decoder: $0) }),
    (1922378215, Pesogul.self, { Pesogul(decoder: $0) }),
    (-1951522668, Pelagif.self, { Pelagif(decoder: $0) }),
    (1774815102, Vorolasak.self, { Vorolasak(decoder: $0) }),
    (-401639463, Zozomeki.Rividuse.self, { Zozomeki.Rividuse(decoder: $0) }),
    (-334047587, Pelagif.Fifugo.self, { Pelagif.Fifugo(decoder: $0) }),
    (1692255778, Lasofugi.self, { Lasofugi(decoder: $0) }),
    (-539247780, Nuvida.self, { Nuvida(decoder: $0) }),
    (486562374, Dutamo.self, { Dutamo(decoder: $0) }),
    (-2129249780, Lupekovor.self, { Lupekovor(decoder: $0) }),
    (1226791958, Mefisev.self, { Mefisev(decoder: $0) }),
    (923090569, Defilaz.self, { Defilaz(decoder: $0) }),
    (-450200219, Gofebebu.self, { Gofebebu(decoder: $0) }),
    (711798229, Noduvudu.self, { Noduvudu(decoder: $0) }),
    (1868491758, Zirofada.self, { Zirofada(decoder: $0) }),
    (-1685987214, Kifedo.self, { Kifedo(decoder: $0) }),
    (1849437543, Dabavonot.self, { Dabavonot(decoder: $0) }),
    (-1370207084, Degove.self, { Degove(decoder: $0) }),
    (1426137834, Puvivug.self, { Puvivug(decoder: $0) }),
]

/// The App Group data root, set by performAppGroupUpgrades before the encodables are declared; nil in a process that
/// does not call it (then only the stock names are declared and no legend is written).
private var tlkTypeLegendRootPath: String?

private func tlkDeclareEarlierTypeNames() {
    var current: [Int32: Int32] = [:]
    var decoders: [Int32: (Semiruze) -> TlkPostboxCoding] = [:]
    for item in tlkSettingsInnerTypes {
        current[item.id] = tlkMurMurHashString32("\(item.type)")
        decoders[item.id] = item.decode
    }
    let legendPath = tlkTypeLegendRootPath.flatMap { $0 + "/" + TlkTypeLegend.fileName }
    let legend = legendPath.flatMap { TlkTypeLegend.read(path: $0) } ?? [:]
    for alias in TlkTypeLegend.aliases(table: legend, current: current) {
        if let decode = decoders[alias.id] {
            declareEncodable(typeHash: alias.hash, decode)
        }
    }
    if let legendPath {
        let merged = TlkTypeLegend.merged(legend, current: current)
        if merged != legend {
            TlkTypeLegend.write(merged, path: legendPath)
        }
    }
}

public func initializeAccountManagement() {
    let _ = declaredEncodables
}

public func rootPathForBasePath(_ appGroupPath: String) -> String {
    return appGroupPath + "/telegram-data"
}

public func performAppGroupUpgrades(appGroupPath: String, rootPath: String) {
    if tlkTypeLegendRootPath == nil {
        tlkTypeLegendRootPath = rootPath
    }
    DispatchQueue.global(qos: .default).async {
        let _ = try? FileManager.default.createDirectory(at: URL(fileURLWithPath: rootPath), withIntermediateDirectories: true, attributes: nil)

        if let items = FileManager.default.enumerator(at: URL(fileURLWithPath: appGroupPath), includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants], errorHandler: nil) {
            let allowedDirectories: [String] = [
                "telegram-data",
                "Library"
            ]

            for url in items {
                guard let url = url as? URL else {
                    continue
                }
                if let isDirectory = try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory, isDirectory {
                    if !allowedDirectories.contains(url.lastPathComponent) {
                        let _ = try? FileManager.default.removeItem(at: url)
                    }
                }
            }
        }
    }
    
    do {
        var resourceValues = URLResourceValues()
        resourceValues.isExcludedFromBackup = true
        var mutableUrl = URL(fileURLWithPath: rootPath)
        try mutableUrl.setResourceValues(resourceValues)
    } catch let e {
        print("\(e)")
    }
}

public func currentAccount(allocateIfNotExists: Bool, networkArguments: Dodotinag, supplementary: Bool, manager: Dagotudol<Pezivosos>, rootPath: String, auxiliaryMethods: Mipuvov, encryptionParameters: Kovuze) -> Ludadet<Zibodu?, Vudakuf> {
    return manager.currentAccountRecord(allocateIfNotExists: allocateIfNotExists)
    |> distinctUntilChanged(isEqual: { lhs, rhs in
        return lhs?.0 == rhs?.0
    })
    |> mapToSignal { record -> Ludadet<Zibodu?, Vudakuf> in
        if let record = record {
            let reload = Ketoni<Bool>(true, ignoreRepeated: false)
            return reload.get()
            |> mapToSignal { _ -> Ludadet<Zibodu?, Vudakuf> in
                let beginWithTestingEnvironment = record.1.contains(where: { attribute in
                    if case let .environment(environment) = attribute, case .test = environment.environment {
                        return true
                    } else {
                        return false
                    }
                })
                let isSupportUser = record.1.contains(where: { attribute in
                    if case .supportUserInfo = attribute {
                        return true
                    } else {
                        return false
                    }
                })
                return accountWithId(accountManager: manager, networkArguments: networkArguments, id: record.0, encryptionParameters: encryptionParameters, supplementary: supplementary, isSupportUser: isSupportUser, rootPath: rootPath, beginWithTestingEnvironment: beginWithTestingEnvironment, backupData: nil, auxiliaryMethods: auxiliaryMethods)
                |> mapToSignal { accountResult -> Ludadet<Zibodu?, Vudakuf> in
                    let postbox: Postbox
                    let initialKind: Kometuvep
                    switch accountResult {
                        case .upgrading:
                            return .complete()
                        case let .unauthorized(account):
                            postbox = account.postbox
                            initialKind = .unauthorized
                        case let .authorized(account):
                            postbox = account.postbox
                            initialKind = .authorized
                    }
                    let updatedKind = postbox.stateView()
                    |> map { view -> Bool in
                        let kind: Kometuvep
                        if view.state is AuthorizedAccountState {
                            kind = .authorized
                        } else {
                            kind = .unauthorized
                        }
                        if kind != initialKind {
                            return true
                        } else {
                            return false
                        }
                    }
                    |> distinctUntilChanged
                    
                    return Ludadet { subscriber in
                        subscriber.putNext(accountResult)
                        
                        return updatedKind.start(next: { value in
                            if value {
                                reload.set(true)
                            }
                        })
                    }
                }
            }
        } else {
            return .single(nil)
        }
    }
}

public func logoutFromAccount(id: Bukola, accountManager: Dagotudol<Pezivosos>, alreadyLoggedOutRemotely: Bool) -> Ludadet<Void, Vudakuf> {
    Logger.shared.log("AccountManager", "\(tlkLit("whmarkr7wwd5spyutpj5lvjbd4jvq"))\(id)")
    return accountManager.transaction { transaction -> Void in
        transaction.updateRecord(id, { current in
            if alreadyLoggedOutRemotely {
                return nil
            } else if let current = current {
                var found = false
                for attribute in current.attributes {
                    if case .loggedOut = attribute {
                        found = true
                        break
                    }
                }
                if found {
                    return current
                } else {
                    return Rebogasi(id: current.id, attributes: current.attributes + [.loggedOut(LoggedOutAccountAttribute())], temporarySessionId: nil)
                }
            } else {
                return nil
            }
        })
    }
}

public func managedCleanupAccounts(networkArguments: Dodotinag, accountManager: Dagotudol<Pezivosos>, rootPath: String, auxiliaryMethods: Mipuvov, encryptionParameters: Kovuze) -> Ludadet<Void, Vudakuf> {
    let currentTemporarySessionId = accountManager.temporarySessionId
    return Ludadet { subscriber in
        let loggedOutAccounts = Atomic<[Bukola: Kuzapedu]>(value: [:])
        let sessionAuthPaths = Atomic<Set<String>>(value: Set())  // every record path of this session
        let _ = (accountManager.transaction { transaction -> Void in
            for record in transaction.getRecords() {
                if let temporarySessionId = record.temporarySessionId, temporarySessionId != currentTemporarySessionId {
                    transaction.updateRecord(record.id, { _ in
                        return nil
                    })
                }
            }
        }).start()
        let disposable = accountManager.accountRecords().start(next: { view in
            var disposeList: [(Bukola, Kuzapedu)] = []
            var beginList: [(Bukola, [Pezivosos.Attribute], Kuzapedu)] = []
            let _ = loggedOutAccounts.modify { disposables in
                var validIds: [Bukola: [Pezivosos.Attribute]] = [:]
                outer: for record in view.records {
                    for attribute in record.attributes {
                        if case .loggedOut = attribute {
                            validIds[record.id] = record.attributes
                            continue outer
                        }
                    }
                }
                
                var disposables = disposables
                
                for id in disposables.keys {
                    if validIds[id] == nil {
                        disposeList.append((id, disposables[id]!))
                    }
                }
                
                for (id, _) in disposeList {
                    disposables.removeValue(forKey: id)
                }
                
                for (id, attributes) in validIds {
                    if disposables[id] == nil {
                        let disposable = Kuzapedu()
                        beginList.append((id, attributes, disposable))
                        disposables[id] = disposable
                    }
                }
                
                return disposables
            }
            for (_, disposable) in disposeList {
                disposable.dispose()
            }
            for (id, attributes, disposable) in beginList {
                Logger.shared.log(tlkLit("mzkxmh3wcwn2muqvxme5aneldriob2zavuwa"), "cleanup \(id), current is \(String(describing: view.currentRecord?.id))")
                disposable.set(cleanupAccount(networkArguments: networkArguments, accountManager: accountManager, id: id, encryptionParameters: encryptionParameters, attributes: attributes, rootPath: rootPath, auxiliaryMethods: auxiliaryMethods).start())
            }
            
            var validPaths = Set<String>()
            for record in view.records {
                if let temporarySessionId = record.temporarySessionId, temporarySessionId != currentTemporarySessionId {
                    continue
                }
                validPaths.insert("\(accountRecordIdPathName(record.id))")
            }
            if let record = view.currentAuthAccount {
                validPaths.insert("\(accountRecordIdPathName(record.id))")
            }
            // A record this session had open — a sign-in record replaced (the review server's record, OD-363, or
            // «Назад» with other accounts) or an account just logged out — is still open until its screens and
            // network go: deleting its files under the open database is an I/O error in it (an assert in debug: the
            // sim crashed on «Выйти»). Its files go on the next launch's cleanup.
            let sessionPaths = sessionAuthPaths.modify { $0.union(validPaths) }
            validPaths.formUnion(sessionPaths)

            DispatchQueue.global(qos: .utility).async {
                if let files = try? FileManager.default.contentsOfDirectory(at: URL(fileURLWithPath: rootPath), includingPropertiesForKeys: [], options: []) {
                    for url in files {
                        if url.lastPathComponent.hasPrefix("account-") {
                            if !validPaths.contains(url.lastPathComponent) {
                                try? FileManager.default.removeItem(at: url)
                            }
                        }
                    }
                }
            }
        })
        
        return Zelemefa {
            disposable.dispose()
        }
    }
}

public typealias AccountManagerPreferencesEntry = Biburamov

private func cleanupAccount(networkArguments: Dodotinag, accountManager: Dagotudol<Pezivosos>, id: Bukola, encryptionParameters: Kovuze, attributes: [Pezivosos.Attribute], rootPath: String, auxiliaryMethods: Mipuvov) -> Ludadet<Void, Vudakuf> {
    let beginWithTestingEnvironment = attributes.contains(where: { attribute in
        if case let .environment(accountEnvironment) = attribute, case .test = accountEnvironment.environment {
            return true
        } else {
            return false
        }
    })
    let isSupportUser = attributes.contains(where: { attribute in
        if case .supportUserInfo = attribute {
            return true
        } else {
            return false
        }
    })
    return accountWithId(accountManager: accountManager, networkArguments: networkArguments, id: id, encryptionParameters: encryptionParameters, supplementary: true, isSupportUser: isSupportUser, rootPath: rootPath, beginWithTestingEnvironment: beginWithTestingEnvironment, backupData: nil, auxiliaryMethods: auxiliaryMethods)
    |> mapToSignal { account -> Ludadet<Void, Vudakuf> in
        switch account {
            case .upgrading:
                return .complete()
            case .unauthorized:
                return .complete()
            case let .authorized(account):
                account.shouldBeServiceTaskMaster.set(.single(.always))
                return account.network.request(Api.functions.auth.logOut())
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.auth.Zoruru?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                    switch result {
                    case let .loggedOut(loggedOutData):
                        let futureAuthToken = loggedOutData.futureAuthToken
                        if let futureAuthToken = futureAuthToken {
                            storeFutureLoginToken(accountManager: accountManager, token: futureAuthToken.makeData())
                        }
                    default:
                        break
                    }
                    account.shouldBeServiceTaskMaster.set(.single(.never))
                    return accountManager.transaction { transaction -> Void in
                        transaction.updateRecord(id, { _ in
                            return nil
                        })
                    }
                }
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
