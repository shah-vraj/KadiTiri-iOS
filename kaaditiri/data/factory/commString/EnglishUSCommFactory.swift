import Foundation

// MARK: - EnglishUSCommFactory

final class EnglishUSCommFactory: CommStringFactory {

    static let instance = EnglishUSCommFactory()

    private init() {}

    func getStrings() -> [String] {
        [
            "Hello everyone!",
            "Good luck!",
            "I literally got the worst cards!",
            "I'll pass",
            "Let's vote for reshuffle",
            "Oh my god, previous cards were better than this",
            "I promise I will be a good friend",
            "I bet you will win this",
            "I bet you will lose this",
            "Bid higher!",
            "Please don't bid higher",
            "Don't you dare take this hand",
            "Please leave this hand for me",
            "Is that all you've got?",
            "Yes",
            "No",
            "I was not expecting that!",
            "Please help me my friend!",
            "Can I get one of my friend on this?",
            "My turn?",
            "Your turn!",
            "Hurry up!",
            "I need a moment.",
            "Oops!",
            "Wow!",
            "Haha!",
            "Well played!",
            "Good one!",
        ]
    }
}
