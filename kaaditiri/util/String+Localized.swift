import Foundation
import RswiftResources

struct AppStrings {

    // MARK: -
    // MARK: - R.string.localizable strings

    /// Misc
    static let appName = R.string.localizable.app_name()
    static let usernameEmpty = R.string.localizable.username_empty()
    static let pleaseEnterValidEmail = R.string.localizable
        .txt_please_enter_valid_email_to_continue()
    static let passwordResetEmailSent = R.string.localizable.txt_password_reset_email_sent()
    static let emailNotValid = R.string.localizable.email_not_valid()
    static let passwordTooShort = R.string.localizable.password_too_short()
    static let loginSuccessful = R.string.localizable.txt_login_successful()
    static let signupSuccessful = R.string.localizable.txt_signup_successful()
    static let howToPlay = R.string.localizable.txt_how_to_play()
    static let confirm = R.string.localizable.txt_confirm()
    static let cancel = R.string.localizable.txt_cancel()
    static let done = R.string.localizable.txt_done()
    static let updateAvailable = R.string.localizable.txt_update_available()
    static let updateAvailableMessage = R.string.localizable.txt_update_available_message()
    static let later = R.string.localizable.txt_later()
    static let updateNow = R.string.localizable.btn_update_now()

    /// Onboarding
    static let onboardingTitle = R.string.localizable.txt_onboarding_screen_title()
    static let onboardingSubtitle = R.string.localizable.txt_onboarding_screen_subtitle()
    static let next = R.string.localizable.txt_next()
    static let skip = R.string.localizable.txt_skip()
    static let onboardingPointsScreenTitle = R.string.localizable
        .txt_onboarding_points_screen_title()
    static let onboardingPointsScreenSubtitle = R.string.localizable
        .txt_onboarding_points_screen_subtitle()
    static let onboardingBiddingScreenTitle = R.string.localizable
        .txt_onboarding_bidding_screen_title()
    static let onboardingBiddingScreenSubtitle = R.string.localizable
        .txt_onboarding_bidding_screen_subtitle()
    static let onboardingBidWinnerScreenTitle = R.string.localizable
        .txt_onboarding_bid_winner_title()
    static let onboardingBidWinnerScreenSubtitle = R.string.localizable
        .txt_onboarding_bid_winner_subtitle()
    static let onboardingPlayRoundScreenTitle = R.string.localizable
        .txt_onboarding_play_round_title()
    static let onboardingPlayRoundScreenSubtitle = R.string.localizable
        .txt_onboarding_play_round_subtitle()
    static let onboardingPlayRoundInformation = R.string.localizable
        .txt_onboarding_play_round_information()
    static let onboardingWinConditionTitle = R.string.localizable
        .txt_onboarding_win_condition_title()
    static let onboardingWinConditionSubtitle = R.string.localizable
        .txt_onboarding_win_condition_subtitle()
    static let onboardingWinContentBid = R.string.localizable.txt_onboarding_win_content_bid()
    static let bidderTeamScore = R.string.localizable.txt_bidder_team_score()
    static let letsPlay = R.string.localizable.txt_let_s_play()

    /// Auth
    static let welcomeBack = R.string.localizable.txt_welcome_back()
    static let usernameField = R.string.localizable.txt_username()
    static let emailField = R.string.localizable.txt_email()
    static let passwordField = R.string.localizable.txt_password()
    static let forgotPassword = R.string.localizable.txt_forgot_password()
    static let loginButton = R.string.localizable.btn_login()
    static let dontHaveAnAccountSignUp = R.string.localizable.txt_don_t_have_an_account_sign_up()
    static let createAnAccount = R.string.localizable.txt_create_an_account()
    static let signUpButton = R.string.localizable.btn_sign_up()
    static let alreadyHaveAnAccountLogin = R.string.localizable.txt_already_have_an_account_login()

    /// Home
    static let homeTitle = R.string.localizable.txt_home_title()
    static let joinRoom = R.string.localizable.txt_join_room()
    static let hostYou = R.string.localizable.txt_host_you()
    static let host = R.string.localizable.txt_host()
    static let you = R.string.localizable.txt_you()
    static let allAvailableRooms = R.string.localizable.txt_all_available_rooms_to_join()
    static let allJoinedRooms = R.string.localizable.txt_all_joined_rooms()
    static let rooms = R.string.localizable.txt_rooms()
    static let history = R.string.localizable.txt_history()
    static let profile = R.string.localizable.txt_profile()
    static let openRooms = R.string.localizable.txt_open_rooms()
    static let searchByRoomOrHost = R.string.localizable.txt_search_by_room_or_host()
    static let noRoomsAvailable = R.string.localizable.txt_no_rooms_available()
    static let plus = R.string.localizable.txt_plus()
    static let newRoom = R.string.localizable.txt_new_room()
    static let noRoomsJoined = R.string.localizable.txt_no_rooms_joined()

    /// Profile
    static let resetPassword = R.string.localizable.txt_reset_password()
    static let save = R.string.localizable.txt_save()
    static let logout = R.string.localizable.txt_logout()
    static let deleteAccount = R.string.localizable.txt_delete_account()
    static let logoutTitle = R.string.localizable.txt_log_out_title()
    static let logoutMessage = R.string.localizable.txt_log_out_message()
    static let deleteAccountTitle = R.string.localizable.txt_delete_account_title()
    static let deleteAccountMessage = R.string.localizable.txt_delete_account_message()
    static let selectAnImage = R.string.localizable.txt_select_an_image()
    static let voiceComms = R.string.localizable.txt_voice_comms()
    static let testVoiceMessage = R.string.localizable.txt_test_voice_message()
    static let language = R.string.localizable.txt_language()
    static let selectCharacterVoice = R.string.localizable.txt_select_character_voice()

    /// Waiting
    static let waitingForHostToSetup = R.string.localizable.txt_waiting_for_host_to_setup_game()
    static let checkCardsBelow = R.string.localizable.txt_you_can_check_your_cards_below()
    static let roomCode = R.string.localizable.txt_room_code()
    static let startGame = R.string.localizable.txt_start_game()
    static let needAtLeast4PlayersToStart = R.string.localizable
        .txt_need_at_least_4_players_to_start()
    static let waitingForHostToStart = R.string.localizable.txt_waiting_for_host_to_start()
    static let leaveRoom = R.string.localizable.txt_leave_room()

    /// Game
    static let yourTurn = R.string.localizable.txt_your_turn()
    static let tableEmpty = R.string.localizable.txt_table_empty()
    static let yourHand = R.string.localizable.txt_your_hand()
    static let winner = R.string.localizable.txt_winner()
    static let notYourTurn = R.string.localizable.txt_not_your_turn()
    static let mustFollowSuit = R.string.localizable.txt_you_must_follow_suit()
    static let friends = R.string.localizable.txt_friends()
    static let gameDetails = R.string.localizable.txt_game_details()
    static let trump = R.string.localizable.txt_trump()

    /// Bidding
    static let biddingPhase = R.string.localizable.txt_bidding_phase()
    static let youPassedThisRound = R.string.localizable.txt_you_have_passed_for_this_round()
    static let placeBid = R.string.localizable.txt_place_bid()
    static let pass = R.string.localizable.txt_pass()
    static let waitingForPlayersToBid = R.string.localizable.txt_waiting_for_players_to_bid()
    static let pleaseEnterValidBid = R.string.localizable.txt_please_enter_a_valid_bid()
    static let bidMustBeMultipleOf5 = R.string.localizable.txt_bid_must_be_a_multiple_of_5()
    static let cannotBidAgain = R.string.localizable.txt_you_cannot_bid_again()

    /// Trump selection
    static let selectTrumpSuit = R.string.localizable.txt_select_trump_suit()
    static let selectFirstPlayer = R.string.localizable.txt_select_first_player()
    static let startRound = R.string.localizable.txt_start_round()

    /// Voting
    static let votingPhase = R.string.localizable.txt_voting_phase()
    static let allPlayersPassed = R.string.localizable.txt_all_players_passed()
    static let reshuffle = R.string.localizable.txt_reshuffle()
    static let reBid = R.string.localizable.txt_bid_with_current_cards()
    static let waitingForOtherVotes = R.string.localizable.txt_waiting_for_other_votes()

    /// Results
    static let finalStandings = R.string.localizable.txt_final_standings()
    static let teamBidder = R.string.localizable.txt_team_bidder()
    static let teamNonBidder = R.string.localizable.txt_team_non_bidder()
    static let gameOver = R.string.localizable.txt_game_over()
    static let unknownFriend = R.string.localizable.txt_unknown_friend()

    /// Voice comms
    static let sendAMessage = R.string.localizable.txt_send_a_message()

    /// Dialogs
    static let forgotPasswordDialogMessage = R.string.localizable
        .txt_forgot_password_dialog_message()
    static let errorCreateRoom = R.string.localizable.error_create_room()
    static let errorDuplicateFriendCards = R.string.localizable.error_duplicate_friend_cards()
    static let joinRoomTitle = R.string.localizable.txt_join_room_title()
    static let joinRoomMessage = R.string.localizable.txt_join_room_message()

    /// No internet
    static let noInternetTitle = R.string.localizable.no_internet_title()
    static let noInternetDescription = R.string.localizable.no_internet_description()
    static let exitButton = R.string.localizable.btn_exit()
    static let questionMark = R.string.localizable.txt_question_mark()

    /// Update
    static let updateRequired = R.string.localizable.txt_update_required_to_continue_playing()

    // MARK: -
    // MARK: - Computed strings

    static func cardPointsTitle(point: Int, postString: String) -> String {
        R.string.localizable.txt_onboarding_points_screen_card_points_title(point, postString)
    }

    static func roomAndCode(_ code: String) -> String {
        R.string.localizable.txt_room_and_code(code)
    }

    static func hostAndName(_ name: String) -> String {
        R.string.localizable.txt_host_and_name(name)
    }

    static func playersTurn(_ name: String) -> String {
        R.string.localizable.txt_players_turn(name)
    }

    static func playerWonThisRound(_ name: String) -> String {
        R.string.localizable.txt_player_won_this_round(name)
    }

    static func highestBidder(_ name: String) -> String {
        R.string.localizable.txt_highest_bidder(name)
    }

    static func participantsCount(_ count: Int) -> String {
        R.string.localizable.txt_participants_count(count)
    }

    static func currentBid(_ amount: Int) -> String {
        R.string.localizable.txt_current_bid(amount)
    }

    static func bidder(_ name: String) -> String {
        R.string.localizable.txt_bidder(name)
    }

    static func yourBidMax(_ max: Int) -> String {
        R.string.localizable.txt_your_bid_max(max)
    }

    static func bidMustBeHigherThan(_ amount: Int) -> String {
        R.string.localizable.txt_bid_must_be_higher_than(amount)
    }

    static func bidCannotExceed(_ max: Int) -> String {
        R.string.localizable.txt_bid_cannot_exceed_max_bid(max)
    }

    static func waitingForTrumpAndFriends(_ name: String) -> String {
        R.string.localizable.txt_waiting_for_to_select_trump_and_friends(name)
    }

    static func selectFriends(_ count: Int) -> String {
        R.string.localizable.txt_select_friends(count)
    }

    static func friendNth(_ n: Int) -> String {
        R.string.localizable.txt_friend_nth(n)
    }

    static func friendsCount(_ count: Int) -> String {
        R.string.localizable.txt_friends_count(count)
    }

    static func bonusFriendThreshold(_ threshold: Int) -> String {
        R.string.localizable.txt_bonus_friend_threshold(threshold)
    }

    static func votesCast(_ cast: Int, _ total: Int) -> String {
        R.string.localizable.txt_votes_cast(cast, total)
    }

    static func votedToBid(_ name: String) -> String {
        R.string.localizable.txt_voted_to_bid(name)
    }

    static func playersRemaining(_ remaining: Int, _ total: Int) -> String {
        R.string.localizable.txt_players_remaining(remaining, total)
    }

    static func teamWon(_ name: String) -> String {
        R.string.localizable.txt_team_won(name)
    }

    static func teamScore(_ score: Int) -> String {
        R.string.localizable.txt_team_score(score)
    }

    static func bidTarget(_ target: Int) -> String {
        R.string.localizable.txt_bid_target(target)
    }

    static func originalBid(_ amount: Int) -> String {
        R.string.localizable.txt_original_bid(amount)
    }

    static func myScore(_ score: Int) -> String {
        R.string.localizable.txt_my_score(score)
    }

    static func score(_ score: Int) -> String {
        R.string.localizable.txt_score(score)
    }

    static func playerPts(_ pts: Int) -> String {
        R.string.localizable.txt_player_pts(pts)
    }

    static func voiceType(_ n: Int) -> String {
        R.string.localizable.txt_voice_type(n)
    }

    static func joinRoomSubMessage(_ code: String) -> String {
        R.string.localizable.txt_join_room_sub_message(code)
    }
    
    static func newVersionAvailable(_ version: String) -> String {
        R.string.localizable.txt_new_version_available(version)
    }
}
