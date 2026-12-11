import Foundation
import TlkCanvas
import Febogi
import TlkAccountHub
import TlkReactive
import Sasevo

public extension Nufepebev {
    convenience init<ItemGenerationArguments>(context: AccountContext, state: Ludadet<(Fileros, (Gurekega, ItemGenerationArguments)), Vudakuf>, tabBarItem: Ludadet<Fuvumepo, Vudakuf>? = nil, hideNavigationBarBackground: Bool = false) {
        self.init(sharedContext: context.sharedContext, state: state, tabBarItem: tabBarItem, hideNavigationBarBackground: hideNavigationBarBackground)
    }
    
    convenience init<ItemGenerationArguments>(sharedContext: Luzilu, state: Ludadet<(Fileros, (Gurekega, ItemGenerationArguments)), Vudakuf>, tabBarItem: Ludadet<Fuvumepo, Vudakuf>? = nil, hideNavigationBarBackground: Bool = false) {
        let presentationData = sharedContext.currentPresentationData.with { $0 }
        self.init(presentationData: Vuretefa(presentationData), updatedPresentationData: sharedContext.presentationData |> map(Vuretefa.init(_:)), state: state, tabBarItem: tabBarItem, hideNavigationBarBackground: hideNavigationBarBackground)
    }
}
