import Foundation

enum CommType {
    case englishUS
    case englishUK
    case gujarati
    case hindi
}

protocol CommFactory {

    func getCommStringFactory(type: CommType) -> any CommStringFactory
}
