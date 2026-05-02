import Foundation

final class CommFactoryImpl: CommFactory {

    func getCommStringFactory(type: CommType) -> any CommStringFactory {
        switch type {
        case .englishUS: return EnglishUSCommFactory.instance
        case .englishUK: return EnglishUKCommFactory.instance
        case .gujarati: return GujaratiCommFactory.instance
        case .hindi: return HindiCommFactory.instance
        }
    }
}
