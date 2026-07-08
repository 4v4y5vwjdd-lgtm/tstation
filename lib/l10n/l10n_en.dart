// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get price => 'Price';

  @override
  String get rewardAmount => 'Reward amount';

  @override
  String get orderAmount => 'Order amount';

  @override
  String get withinCircle => 'You must be within the circle on the map to apply for this deal';

  @override
  String get location => 'Location';

  @override
  String get taskMode => 'Task mode';

  @override
  String get continuousMode => 'Continuous (can be taken repeatedly)';

  @override
  String get singleMode => 'Single (one time)';

  @override
  String get content => 'Content';

  @override
  String get around => '~';

  @override
  String get anyLocation => 'Any Location';

  @override
  String get notProvided => 'Not Provided';

  @override
  String get apply => 'Apply';

  @override
  String get failDisplay => 'Failed to display';

  @override
  String get setting => 'Settings';

  @override
  String get payment => 'Transaction';

  @override
  String get create => 'Create';

  @override
  String get allRecords => 'All records';

  @override
  String get accept => 'Accept';

  @override
  String get keyword => 'Keyword';

  @override
  String get category => 'Category';

  @override
  String get searchCategory => 'Search categories';

  @override
  String get categoryAndTags => 'Category/Tags';

  @override
  String get specifyRange => 'Specify range';

  @override
  String get filterRange => 'Task range';

  @override
  String get sortNearestToMe => 'Nearest to me';

  @override
  String get distance500m => '500 m';

  @override
  String get distance800m => '800 m';

  @override
  String get distance1km => '1 km';

  @override
  String get region => 'Region';

  @override
  String get sorting => 'Sorting';

  @override
  String get extra => 'Extra';

  @override
  String get tenK => '10 K';

  @override
  String get k => 'k';

  @override
  String get locNotYetSelected => 'Location Not Yet Selected';

  @override
  String get selectedLocation => 'Selected Location';

  @override
  String get mapSearch => 'Map Search';

  @override
  String get mapView => 'Map';

  @override
  String get photo => 'Photo';

  @override
  String get title => 'Title';

  @override
  String get publish => 'Publish';

  @override
  String get pReply => 'Reply/Cancel';

  @override
  String get pComplete => 'Ongoing';

  @override
  String get pRate => 'Rate';

  @override
  String get pApply => 'Posted';

  @override
  String get pPost => 'Draft';

  @override
  String get applying => 'Applying';

  @override
  String get orderTitleAlert => 'At least 5 characters';

  @override
  String get required => 'Required';

  @override
  String get mapRange800 => 'Users must be within 800 meters of the location';

  @override
  String get addressNotFound => 'Address not found';

  @override
  String get inputNumber => 'Please input integer';

  @override
  String get age => ' years old';

  @override
  String get accSettings => 'Account settings';

  @override
  String get username15Char => 'Username cannot exceed 15 characters';

  @override
  String get username2Char => 'Username must contain at least 2 characters';

  @override
  String get usernameNoSpace => 'Username cannot contain spaces';

  @override
  String get usernameNoEmoji => 'Username cannot contain emojis';

  @override
  String get username => 'Username';

  @override
  String get birth => 'Birthday';

  @override
  String get mr => 'Mr';

  @override
  String get lastname => 'Last Name';

  @override
  String get firstname => 'First Name';

  @override
  String get validEmail => 'Please enter a valid email address';

  @override
  String get email => 'Email';

  @override
  String get des => 'Description';

  @override
  String get userProfUpdated => 'User profile has been updated';

  @override
  String get save => 'Save changes';

  @override
  String get changePhoneNo => 'Change Phone No.';

  @override
  String get changePw => 'Change Password';

  @override
  String get apply800Alert => 'This task must be within the scope before you can apply';

  @override
  String kmToEnterRange(String km) {
    return 'You have $km Km to enter the range';
  }

  @override
  String get kmToEnterRangeHint => 'Distance is updated in real time. When you enter the range, the \'Accept Task\' button will light up automatically.';

  @override
  String get inRangeClickToApply => 'Already in range, please click the button below to apply';

  @override
  String get close => 'Close';

  @override
  String get language => 'Language';

  @override
  String get platformGuide => 'Platform guide';

  @override
  String get playHow => 'How to play';

  @override
  String get logout => 'Logout';

  @override
  String get en => 'English';

  @override
  String get applied => 'Applied';

  @override
  String get searchCountry => 'Search Country';

  @override
  String get inProgress => 'Progress';

  @override
  String get hkd => 'HKD';

  @override
  String get editDeal => 'Edit Deal';

  @override
  String get draft => 'Save Draft';

  @override
  String get edit => 'Edit';

  @override
  String get cancelDeal => 'Cancel Deal';

  @override
  String get done => 'Done';

  @override
  String get dealDetail => 'Order details';

  @override
  String get doer => 'Seller';

  @override
  String get name => 'Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get createdAt => 'Created At';

  @override
  String get paymentNumber => 'Payment Number';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get paymentTime => 'Payment Time';

  @override
  String finishTimeLimit(Object mins) {
    return 'The <Complete deal> button will only be available after $mins minutes. If you\'ve completed the deal within $mins minutes please contact the buyer to confirm.';
  }

  @override
  String get proposeCancelDeal => 'Propose Cancel deal';

  @override
  String get mysterySellerUnableToComplete => 'Unable to complete';

  @override
  String get cancelDealConfirm => 'Are you sure to cancel the deal?';

  @override
  String get cancelDealRecordTip => '*Cancelling a deal will be recorded in your rating profile';

  @override
  String get no => 'No';

  @override
  String get yes => 'Yes';

  @override
  String get afterCancelDealTip => 'After cancelling the deal, the full payment amount will be refunded to your account.';

  @override
  String get cancelReasons => 'Cancel Reasons';

  @override
  String get comment => 'Comment...';

  @override
  String get considerBeforeSubmitting => 'Please consider before submitting';

  @override
  String get submit => 'Submit';

  @override
  String get selectReasonException => 'Please select the reason';

  @override
  String get ratingsRecord => 'Ratings Record';

  @override
  String get proposedReasons => 'Proposed Reasons';

  @override
  String get detailComment => 'Detail Comment';

  @override
  String get reject => 'Reject';

  @override
  String get propose => 'Propose ';

  @override
  String get notComplete => 'Not Complete';

  @override
  String get rate => 'Rate ';

  @override
  String get haveNo => 'No ';

  @override
  String get finishTime => 'Finish Time';

  @override
  String get confirmTime => 'Confirm Time';

  @override
  String get writeComment => 'Comment...';

  @override
  String get good => 'Good';

  @override
  String get mid => 'Mid';

  @override
  String get bad => 'Bad';

  @override
  String get cancelApply => 'Cancel Application';

  @override
  String get currentlyNoRecord => 'Currently No Record';

  @override
  String get marketTabAcceptTime => 'Sell your own time';

  @override
  String get marketTabBuyTime => 'Buy others\' time';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get privacy => 'Privacy';

  @override
  String get oldPwd => 'Old Password';

  @override
  String get newPwd => 'New Password';

  @override
  String get confirmPwd => 'Confirm Password';

  @override
  String get otp => 'OTP';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get finishImage => 'Finish Image';

  @override
  String get notCompleteReason => 'Not Complete Reason';

  @override
  String get notCompleteSubmitTip => 'Please communicate with the seller before submitting';

  @override
  String get closedDeal => 'Closed deal';

  @override
  String get closeTime => 'Close Time';

  @override
  String get failedVerification => 'Failed Verification';

  @override
  String get failedReason => 'Failed Reason';

  @override
  String get completedDeal => 'Order completed';

  @override
  String get failedDeal => 'Failed deal';

  @override
  String get refundTime => 'Refund Time';

  @override
  String get sureNotComplete => 'Are you sure to propose not complete?';

  @override
  String get sureApply => 'Are you sure to apply?';

  @override
  String get sureCancelApply => 'Are you sure to cancel the application?';

  @override
  String get cancelApplyTip => 'The same deal can only be applied twice';

  @override
  String get home => 'Home';

  @override
  String get search => 'Search';

  @override
  String get latest => 'Latest';

  @override
  String get nearby => 'Nearby';

  @override
  String get profile => 'Profile';

  @override
  String get register => 'Register';

  @override
  String get invalidPhoneNumber => 'Invalid Phone Number';

  @override
  String get welcome => 'Welcome';

  @override
  String get help => 'Help';

  @override
  String get proceed => 'Continue';

  @override
  String get agreeTerms1 => 'I agree to the ';

  @override
  String get encounteredProblem => 'Encontered Problem?';

  @override
  String get otpLogin => 'OTP Login';

  @override
  String get pwdLogin => 'Password Login';

  @override
  String get login => 'Login';

  @override
  String get agreeTermsValidate => 'You have to agree to the Terms and Conditions to continue';

  @override
  String get langSetting => 'Language Setting';

  @override
  String get newAccReg => 'Register a New Account';

  @override
  String get pwd => 'Password';

  @override
  String get sort => 'Sort By';

  @override
  String get distance => 'Distance';

  @override
  String get time => 'Time';

  @override
  String get area => 'Area';

  @override
  String get searchLocation => 'Search Location';

  @override
  String get confirm => 'Confirm';

  @override
  String get userTitle => 'Title';

  @override
  String get unpublish => 'Unpublish';

  @override
  String get extraFee => 'Extra Fee';

  @override
  String get userCloseDeal => 'Close deal';

  @override
  String get ageTitle => 'Age';

  @override
  String get profileMemberBasicUser => 'Basic';

  @override
  String get profileMemberUpgradeChevron => 'Upgrade';

  @override
  String get memberUpgradePageTitle => 'Upgrade membership';

  @override
  String get report => 'Report';

  @override
  String get share => 'Share';

  @override
  String get reportReason => 'Report Reason(s)';

  @override
  String get reportEvident => 'Photo Evidents (at most three pictures)';

  @override
  String get noCommentException => 'Please provide detail comment';

  @override
  String get userInfo => 'User Information';

  @override
  String get registerDate => 'Register Date';

  @override
  String get searchResult => 'Search Result';

  @override
  String get searchUser => 'Users';

  @override
  String get searchFilterReset => 'Reset';

  @override
  String get searchFilterCollapse => 'Collapse';

  @override
  String get searchFilterAny => 'Any';

  @override
  String searchResultEmptyForKeyword(String keyword) {
    return 'No results for \"$keyword\". Try a different keyword.';
  }

  @override
  String searchUserEmptyForKeyword(String keyword) {
    return 'No users found for \"$keyword\". Try a different keyword.';
  }

  @override
  String get searchUserComingSoon => 'User search is coming soon';

  @override
  String get filter => 'Filter';

  @override
  String application(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications',
      one: '1 application',
    );
    return '$_temp0';
  }

  @override
  String get view => 'View ';

  @override
  String get viewCurrentAreaOrders => 'View current area orders';

  @override
  String get currentAreaOrders => 'Current area orders';

  @override
  String get total => 'Total';

  @override
  String get chosenDoer => 'Chosen seller';

  @override
  String get selectPaymentMethod => 'Select the payment method';

  @override
  String get selectPaymentMethodException => 'Please select the payment method';

  @override
  String get ms => 'Ms.';

  @override
  String get cancel => 'Cancel';

  @override
  String get noConnection => 'No Internet Connection';

  @override
  String get deleteDeal => 'Delete';

  @override
  String get sureDelete => 'Are you sure to delete the deal? This action is irreversible.';

  @override
  String get notLoggedIn => 'You are not logged in';

  @override
  String get reason => 'Reason(s)';

  @override
  String get respond => 'Respond';

  @override
  String get pwdSet => 'Password set';

  @override
  String get generalFieldException => 'Please make sure you have entered the correct information';

  @override
  String get confirmPwdException => 'Entered password is not the same as the new password';

  @override
  String get pwdRequirement => 'Password must compose of 6-16 characters';

  @override
  String get pwdSetting => 'Password Setting';

  @override
  String get networkError => 'Network Error';

  @override
  String get enterPhoneNumber => 'Please enter a phone number';

  @override
  String get cannotApply => 'Cannot Apply';

  @override
  String get cannotApplyTip => 'You have already applied for this deal twice or cancelled this deal before';

  @override
  String priceLimit(Object price) {
    return 'Price must be at least \$$price';
  }

  @override
  String dealPriceTooHigh(String max) {
    return 'Amount must not exceed $max';
  }

  @override
  String get timeout => 'Timeout';

  @override
  String get failedToSearch => 'Failed To Search';

  @override
  String get noResult => 'No Matching Result';

  @override
  String get searchResultEmptyTryOtherTypes => 'Nothing in this category. Try another type below.';

  @override
  String get pressAgainToQuit => 'Press again to quit';

  @override
  String get googleServiceException => 'Google\'s service is temporarily unavailable.';

  @override
  String get unknownError => 'Unknown Error';

  @override
  String get dealWarned => 'This deal is warned by the admin as it failed the verification process.';

  @override
  String get dealWarnedEdit => 'the order violates the rules, check the reasons';

  @override
  String get selectLocation => 'Select Location';

  @override
  String get extraFeeAmount => 'Extra Fee Amount';

  @override
  String get enterFee => 'Enter the amount of fee...';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get closeDealTip => 'Once the deal is closed it can no longer be applied. \nThis action cannot be undone.';

  @override
  String get pwdEmpty => 'Password cannot be empty.';

  @override
  String get enterPwd => 'Enter your password';

  @override
  String get completeDeal => 'Complete order';

  @override
  String get completionInfo => 'Completion details';

  @override
  String get canAddPhoto => 'You can add photo';

  @override
  String get contactCs => 'Contact';

  @override
  String get reminded => 'Reminded';

  @override
  String get connectToInternet => 'Connect to the Internet before proceeding...';

  @override
  String get failToConnect => 'Failed to connect';

  @override
  String get retry => 'Retry';

  @override
  String get slowNetwork => 'Slow Network';

  @override
  String get dealer => 'Buyer';

  @override
  String get noDetailComment => 'No Detail Comment';

  @override
  String get response => 'Response';

  @override
  String get waitFor => 'Wait for ';

  @override
  String get orderRatings => 'Order Ratings';

  @override
  String get startTime => 'Start Time';

  @override
  String get dealerReview => 'Buyer review';

  @override
  String get doerReview => 'Seller review';

  @override
  String get rComment => 'Comment';

  @override
  String get noRComment => 'No Comment';

  @override
  String get proposeTime => 'Propose Time';

  @override
  String get dealerNoRespondTip => 'If you failed to respond within the timeframe, the system will automatically confirm that the order has been completed.';

  @override
  String get doerNoRespondTip => 'If you failed to respond within the timeframe, the system will automatically confirm that the order failed.';

  @override
  String get dealerWaitingRespondTip => 'Please wait patiently for the seller\'s response. If the seller does not respond, the system will automatically confirm that the order failed.';

  @override
  String get doerWaitingRespondTip => 'Please wait patiently for the buyer\'s response. If the buyer does not respond, the system will automatically confirm that the order is completed.';

  @override
  String waitingRespond(Object partner) {
    return 'Please wait for $partner\'s response';
  }

  @override
  String get doerAgreeNotCompleteTip => 'Accepting means that the deal has not been completed and therefore no task fee will be paid.';

  @override
  String get dealerAgreeNotCompleteTip => 'Accepting means that the order has been completed.';

  @override
  String get selectRatingException => 'Please select ratings';

  @override
  String get reviewSubmitted => 'Review Submitted';

  @override
  String get phoneUpdated => 'Phone Number Updated';

  @override
  String get pwdUpdated => 'Password Updated';

  @override
  String get langUpdated => 'Language Updated';

  @override
  String get doerComplete => 'Seller has completed';

  @override
  String get toBeAccepted => 'To Be Accepted';

  @override
  String get remindConfirm => 'Remind buyer';

  @override
  String get cantComplete => 'To be completed';

  @override
  String get findSomeGoodStuff => 'What to pick up today...';

  @override
  String get noMore => 'You\'ve reached the end';

  @override
  String get loading => 'Loading...';

  @override
  String get pullToLoadMore => 'Pull to load more';

  @override
  String get favorite => 'Favorite';

  @override
  String get favorited => 'Favorited';

  @override
  String get favoriteScreenTitle => 'My favorites';

  @override
  String get refreshed => 'Refreshed';

  @override
  String get profile2 => 'Profile';

  @override
  String get mapRangeSearch => 'You will have to be within the 800 meters of the location';

  @override
  String get searchDeal => 'Search deal';

  @override
  String get locationDisabled => 'Location services are disabled.';

  @override
  String get locationDenied => 'Location permissions are permanently denied.';

  @override
  String get enterNewPhone => 'Enter a New Phone Number';

  @override
  String get receiveOTP => 'You will receive a 6-digit one-time-passcode';

  @override
  String get captchaTip => 'Slide the puzzle to prove you\'re not a robot';

  @override
  String get enterOtp => 'Enter the OTP';

  @override
  String get didNotReceive => 'Did not receive the OTP?';

  @override
  String get authFailed => 'Failed Authentication';

  @override
  String get incorrectOtp => 'Incorrect OTP';

  @override
  String get resend => 'Resend';

  @override
  String get noFavorite => 'No favorites yet';

  @override
  String get inactiveFavorites => 'These deals are no longer active, they\'ll be remove automatically';

  @override
  String get unfavorite => 'Unfavorite';

  @override
  String get sureToUnfavorite => 'Are you sure you want to unfavorite?';

  @override
  String get sureUnpublish => 'The deal will be saved in draft, and the status will be updated to To Be Published.';

  @override
  String get selectAll => 'Select All';

  @override
  String get unpublished => 'Unpublished';

  @override
  String get published => 'Published';

  @override
  String get chooseInterest => 'Choose Interest';

  @override
  String maxInterest(Object count) {
    return 'You can choose $count interests at maximum';
  }

  @override
  String get skip => 'Skip';

  @override
  String get interest => 'Interest';

  @override
  String get keywordEmpty => 'Please enter a keyword';

  @override
  String get post => 'Post';

  @override
  String get paymentRecord => 'Payment Record';

  @override
  String get sellTimeOrder => 'Sell time order';

  @override
  String get buyTimeOrder => 'Buy time order';

  @override
  String jieBAccountPartner(String name) {
    return 'Jie-B account: $name';
  }

  @override
  String get pay => 'Pay';

  @override
  String get receive => 'Receive';

  @override
  String get refund => 'Refund';

  @override
  String get deal => 'Deal';

  @override
  String get reviewPublish => 'The user needs to leave you a review first, or wait 3 to 14 days before publishing it on their personal profile.';

  @override
  String get goToReview => 'Review Now';

  @override
  String get reportSubmitted => 'Report Submitted';

  @override
  String get reportTip => 'We will follow up on the report as soon as possible. If any more information is needed we will be in touch.';

  @override
  String get cancelTime => 'Cancel Time';

  @override
  String get failedTime => 'Failed Time';

  @override
  String get dealDeleted => 'This deal is deleted';

  @override
  String get publishedDeal => 'Published';

  @override
  String totalApplication(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Total: $count applications',
      one: 'Total: 1 application',
    );
    return '$_temp0';
  }

  @override
  String get buyerInformationShort => 'Buyer info';

  @override
  String get sellerInformationShort => 'Seller info';

  @override
  String get paymentDetails => 'Payment Details';

  @override
  String get selectDoer => 'Select seller';

  @override
  String get createNewTag => 'Create New Tag';

  @override
  String maxTags(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You can select $count tags at maximum',
      one: 'You can select 1 tag at maximum',
    );
    return '$_temp0';
  }

  @override
  String get tags => 'Tags';

  @override
  String get selectedTags => 'Selected Tags';

  @override
  String get searchTag => 'Search or Create Tag...';

  @override
  String get selectTagOrCategory => 'Select Tags/Categories';

  @override
  String get maxTagsException => 'Number of tags selected has reached the maximum.';

  @override
  String get tagNoSpecialChar => 'Tag cannot contain any special character or emoji.';

  @override
  String get confirmPayment => 'Confirm Payment';

  @override
  String get mysteryBuyerGoToStart => 'Get started';

  @override
  String get mysteryAwaitPartnerReviewStatus => 'Order completed';

  @override
  String get paymentDetails2 => 'Payment Details';

  @override
  String get paymentProcess => 'Payment process details';

  @override
  String get confirming => 'Confirm';

  @override
  String get back => 'Back';

  @override
  String get dealInactive => 'This deal is inactive or has been deleted.';

  @override
  String get refresh => 'Refresh';

  @override
  String get newVersionDeal => 'This deal has a newer version';

  @override
  String get dealerEdited => 'The buyer has updated the order details.';

  @override
  String get cantEdit => 'Cannot Edit';

  @override
  String get userApplying => 'There are users applying for this deal.';

  @override
  String get checkNow => 'Check Now';

  @override
  String get turnOnLocation => 'Please enable device\'s location permission';

  @override
  String get loginRegister => 'Login / Register';

  @override
  String get unregisterPhoneNumber => 'Unregistered phone number will be registered automatically once it is authenticated.';

  @override
  String get notification => 'Notifications';

  @override
  String get reviewFirst => 'Please leave the other user a review before viewing';

  @override
  String get checkAfterReview => 'After you review the other user, your review of this deal will be published in your personal profile.';

  @override
  String get cannotCancelApply => 'Cannot Cancel Application';

  @override
  String get selectedAsDoer => 'You have been selected as the seller.';

  @override
  String get cannotFinishDeal => 'Cannot Finish Deal';

  @override
  String get doerCancelled => 'The seller has cancelled the deal.';

  @override
  String get entire => 'Entire ';

  @override
  String get overallRating => 'Overall Rating';

  @override
  String get reviewer => 'Reviewer';

  @override
  String get notSelectedTip => 'Deal is in progress. You are currently a pending candidate and you can cancel your application during this period.';

  @override
  String get waitingCandidate => 'Waiting Candidate...';

  @override
  String get dealIsClosed => 'The deal is closed.';

  @override
  String get noPassword => 'You haven\'t set the password.';

  @override
  String get markAllAsRead => 'Mark All As Read';

  @override
  String get passwordRule => 'Password must contains both alphabets and number';

  @override
  String get pwdTip => '6-16 charatcers, must contains both alphabets and number';

  @override
  String get serviceFee => 'Service Fee';

  @override
  String get totalAmount => 'Total Amount';

  @override
  String get refundTip => 'The refund will be transferred to your payment account within 2 to 5 business days.';

  @override
  String get refundAmount => 'Refund Amount';

  @override
  String get refundId => 'Refund ID';

  @override
  String get cannotCancel => 'Cannot cancel deal';

  @override
  String get doerFinished => 'Seller has finished';

  @override
  String get dealerConfirmed => 'Buyer has confirmed';

  @override
  String get partnerCancelled => 'Your partner has cancelled the deal';

  @override
  String get cannotRemind => 'Cannot Remind';

  @override
  String get dealerNotComplete => 'Buyer has complained not completed';

  @override
  String get goToReply => 'Reply now';

  @override
  String get phoneAuth => 'Phone Number Authentication';

  @override
  String get pwdAuth => 'Password Authentication';

  @override
  String get noReview => 'No Review Yet';

  @override
  String get orderNotReviewedYet => 'This order has not been reviewed yet';

  @override
  String get cancelSuccess => 'Sucessfully cancelled deal';

  @override
  String get contPublishOrClose => 'Please select to continue publishing or close the deal';

  @override
  String get contPublish => 'Continue Publishing';

  @override
  String get cannotNotComplete => 'Cannot propose not complete';

  @override
  String get proposedReasons2 => 'Proposed Reasons';

  @override
  String get responseLimit => 'The response cannot be shorter than 10 characters.';

  @override
  String get disputeReplyHint => 'Please describe in detail (this may be used as jury evidence if enabled)';

  @override
  String get rejectNotCompleteConfirmMsg => 'Confirm that you reject and the submitted information is correct.';

  @override
  String get commentLimit => 'The comment cannot be shorter than 10 characters.';

  @override
  String get respondNow => 'Please respond now';

  @override
  String timeLeft(Object time) {
    return '$time left';
  }

  @override
  String get proposer => 'Proposer';

  @override
  String get you => 'You';

  @override
  String get partner => 'Partner';

  @override
  String get goToSettings => 'Go To Settings';

  @override
  String get cancelledPartner => 'Cancelled Partner';

  @override
  String get gotCancelled => 'Got Cancelled';

  @override
  String get orderCancelled => 'Order Cancelled';

  @override
  String get proposeCancellation => 'Proposed Cancellation';

  @override
  String get completedDeal2 => 'Completed';

  @override
  String get cancelDeal2 => 'Cancelled';

  @override
  String get failedDeal2 => 'Failed';

  @override
  String get confirmSubmit => 'Confirm submission';

  @override
  String get requestCsTip => 'Request customer service to review the dispute on this deal. Please note that customer service will contact you during the process.';

  @override
  String get customerService => 'Customer Service';

  @override
  String get csProcessing => 'Customer service is reviewing the dispute for this deal.';

  @override
  String get csProcessingTip => 'During this period, it is recommended that both parties negotiate and reach an agreement to reduce costs and time for both parties.';

  @override
  String get details => 'Details';

  @override
  String get noDetail => 'No Detail';

  @override
  String get acceptResponse => 'Accept Response';

  @override
  String get searchArea => 'Search Location...';

  @override
  String get popularArea => 'Popular Locations';

  @override
  String get currentSelection => 'Current Selection';

  @override
  String get useCurrentLocation => 'Use current location';

  @override
  String outOfCountry(Object country) {
    return 'You are currently not in $country.';
  }

  @override
  String get balance => 'Total Balance';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get topUp => 'Top Up';

  @override
  String get all => 'All';

  @override
  String get thisMonth => 'This Month';

  @override
  String get contactCs2 => 'Customer Support';

  @override
  String get underReview => 'This deal is currently under review.';

  @override
  String get inactiveUser => 'Your account is inactive as it is not verified.';

  @override
  String get cannotApply2 => 'Cannot Apply';

  @override
  String get cannotCreate => 'Cannot create order';

  @override
  String get cannotPublish => 'Cannot Publish';

  @override
  String get all2 => 'All of ';

  @override
  String get popularTags => 'Popular Tags';

  @override
  String get searchTabSpeed => 'Ace zone';

  @override
  String get instantCash => 'Instant cash-out';

  @override
  String get homeFeatureInstantCashSubtitle => 'Quick tasks, fast response';

  @override
  String get homeFeatureAceZoneTitle => 'Ace zone';

  @override
  String get homeFeatureAceZoneSubtitle => 'Premium service, priority exposure';

  @override
  String get instantCashDialogTitle => 'Instant cash-out orders';

  @override
  String get instantCashDialogDescription => 'No meetups or bookings required—work anytime, anywhere, get paid right away, and cash out with ease.';

  @override
  String get instantCashDialogInstruction => 'If you are posting this type of order, please turn on Instant cash-out.';

  @override
  String get instantCashDialogExamplesLabel => 'Order examples';

  @override
  String get instantCashDialogExamples => 'Casual phone chats\nUmbrella pickup in the rain\nNearby urgent small deliveries\nShort-term nearby item watch\nStreet-side quick helping hand\nNearby queue holding\nOn-the-way snack or drink runs\nOn-site quick errands help\nShort nearby rides\nRemote info lookup\nListening and emotional support\nOnline encouragement and company';

  @override
  String get buyTime => 'I want to buy others\' time';

  @override
  String get sellMystery => 'I want to sell my own time';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get person => 'Person';

  @override
  String get enterPrise => 'EnterPrise';

  @override
  String get welfare => 'Public Welfare';

  @override
  String get profileMineTabTimeSeller => 'Time Seller';

  @override
  String get profileMineTabTimeBuyer => 'Time Buyer';

  @override
  String get profileMineCardActiveOrders => 'My active orders';

  @override
  String get profileMineCardPassiveOrders => 'My Passive Orders';

  @override
  String get profileMineCardPostedTasks => 'My Posted Tasks';

  @override
  String get profileMineCardInvitedExperts => 'My Invited Experts';

  @override
  String get partnerTaPassiveOrders => 'TA\'s passive orders';

  @override
  String get partnerTaPostedTasks => 'TA\'s active orders';

  @override
  String get hourlyWage => 'Hourly Wage';

  @override
  String get miniDuration => 'Minimum Duration';

  @override
  String get maxPeople => 'Number of participants';

  @override
  String get delete => 'Delete';

  @override
  String get edit2 => 'Edit';

  @override
  String get buyMystery => 'Buy Mystery';

  @override
  String get mysteryArchived => 'Mystery Archived';

  @override
  String get noLimit => 'No Limit';

  @override
  String get terminationAccount => 'Permanently cancel your account';

  @override
  String get terminationCurrent => 'Cancel your current account';

  @override
  String get readAndAgree => 'Read And Agree';

  @override
  String get terminationNotice => 'Instructions for canceling or not JBJ accounts';

  @override
  String get terminationNotice2 => 'If you cancel your account, please read and agree to the following cancellation instructions';

  @override
  String terminationConfirm(String phone) {
    return 'Cancel the account linked to the mobile phone number $phone that you can\'t connect to the number.。';
  }

  @override
  String get terminationTip => 'Logging out of your account will clear all information and data\nPlease enter your password to confirm the logout';

  @override
  String get terminationTip2 => 'Please enter your login password to confirm';

  @override
  String get termination => 'termination';

  @override
  String get accountInfo => 'Account information and management';

  @override
  String get terminationTip3 => 'After the operation, the account information cannot be recovered, so please proceed with caution';

  @override
  String get registerUser => 'Register User';

  @override
  String get viewUserPlanDetails => '>>> View plan comparison • Pick wrong, regret for life! <<<';

  @override
  String get planPricePerYearSuffix => ' /yr';

  @override
  String get normalPlan => 'Normal Plan';

  @override
  String get vipPlan => 'Vip Plan';

  @override
  String get introducerPhone => 'Introducer Phone(Optional)';

  @override
  String get selectPayment => 'Select Payment';

  @override
  String get goToPay => 'Go To Pay';

  @override
  String get tabled => 'Tabled';

  @override
  String get limitTime => 'Available for a limited time';

  @override
  String get paymentFailed => 'Payment failed';

  @override
  String get paymentSuccess => 'Payment Success';

  @override
  String get paymentSuccessTip => 'Payment successful! You are automatically logged in';

  @override
  String get loadPaymentError => 'Unable to load payment method';

  @override
  String get jumpPaymentPage => 'Jumping to the payment page...';

  @override
  String get paymentCancel => 'The payment has been canceled';

  @override
  String get createOrderError => 'Failed to create a payment order, please try again later';

  @override
  String get syncingPayment => 'Syncing payment results...';

  @override
  String get paymentProcessed => 'While the payment is being processed, please check the account status later';

  @override
  String get cantPostTip => 'Star exclusive release is now open! Go and pick up star orders now, and the platform will be open to all users after it is officially launched.';

  @override
  String get cantApplyTip => 'Your account application is restricted, please contact the platform\'s customer service for information.';

  @override
  String get cantPostTitle => 'Publishing is not supported at this time';

  @override
  String get cantApplyTitle => 'Applying is not supported at this time';

  @override
  String get postTipTitle => 'Post compliance tips';

  @override
  String get postTip => 'According to the provisions of the National E-Commerce Law, this platform only supports individual users to carry out the following activities:\n\n· Selling self-produced agricultural and sideline products or cottage industry products\n· Provide unlicensed personal convenient services (such as repairs, housekeeping, etc.)\n· Make sporadic small transactions.\n\nPlease confirm that the content you are about to publish is strictly within the above personal behavior. ';

  @override
  String get postTipConfirm => 'I confirm and promise that I am a service provider, and the content of this release meets the personal exemption conditions stipulated by the above laws, the information is true, and I am willing to bear all legal responsibilities arising therefrom.';

  @override
  String get goToPost => 'Go to post';

  @override
  String get completeOrder => 'Complete Order';

  @override
  String get confirmFailedOrder => 'Confirm Order Failure';

  @override
  String get minimumTotal => 'Minimum';

  @override
  String get mysteryHourlyWage => 'service hourly wage';

  @override
  String hourUnit(int hour) {
    return '${hour}hours';
  }

  @override
  String personUnit(int person) {
    return '${person}Persons';
  }

  @override
  String get submitApplication => 'Submit an application';

  @override
  String cantLess(String amount) {
    return 'Minimum $amount';
  }

  @override
  String get participants => 'participants';

  @override
  String get pendingPayment => 'Pending Payment';

  @override
  String get cvCenter => 'Invite Center';

  @override
  String get inviteReward => 'Invite Rewards';

  @override
  String get buyTime2 => 'Buy Time';

  @override
  String get takeTime => 'Sell Time';

  @override
  String get buyService => 'Buy service';

  @override
  String get giveMystery => 'Sell-time mystery box (limit: one)';

  @override
  String get establishMystery => 'Sell time blind box';

  @override
  String get mystery => 'Mystery';

  @override
  String get findNewVersion => 'Find New Version';

  @override
  String newVersionTip(String version) {
    return 'The latest version $version is available，please update to get the latest features and fixes.';
  }

  @override
  String get later => 'later';

  @override
  String get updating => 'updating';

  @override
  String get mysteryTitleTip => 'Self-introduction (10-100)';

  @override
  String get serviceTitleTip => 'Please enter a title (5-30)';

  @override
  String get minPrice => 'Lowest price';

  @override
  String get minPriceTip => 'Please enter the price';

  @override
  String get titleEmptyTip => 'The title cannot be empty';

  @override
  String get defaultUnlimited => 'Unlimited by default';

  @override
  String get hour => 'hour';

  @override
  String get editService => 'Edit Service';

  @override
  String titleMaxTip(Object count) {
    return 'The title cannot exceed $count characters';
  }

  @override
  String titleMinTip(Object count) {
    return 'The title cannot be less than $count characters';
  }

  @override
  String photoWithNumber(Object count) {
    return 'Photos (up to $count)';
  }

  @override
  String get editMystery => 'Edit Mystery';

  @override
  String get reward => 'Reward';

  @override
  String get quote => 'Quote';

  @override
  String get purchaseItems => 'Purchase orders';

  @override
  String get purchaseAmount => 'Purchase Amount';

  @override
  String get purchaseDuration => 'Purchase duration';

  @override
  String get executionForm => 'Execution form';

  @override
  String get executionContent => 'Execution Content';

  @override
  String get executionContentTip => 'Please briefly describe your needs';

  @override
  String get chosePartner => 'Chose Partner';

  @override
  String get acceptCooperation => 'Accept cooperation';

  @override
  String get confirmCooperation => 'Confirm Cooperation';

  @override
  String get toBePaidPrepay => 'Awaiting buyer prepayment';

  @override
  String get waitBuyerConfirm => 'Awaiting buyer confirmation';

  @override
  String get form => 'From';

  @override
  String get orderNumber => 'Order Number';

  @override
  String get serviceDuration => 'Service Duration';

  @override
  String get serviceForm => 'Form';

  @override
  String get requireTip => 'Special Requirements (Optional)';

  @override
  String get servicePeoples => 'Number of people served';

  @override
  String get noLimit2 => 'No Limited';

  @override
  String get require => 'Requirement';

  @override
  String get noLimit1 => 'No limit on the number of people';

  @override
  String peopleCap(Object count) {
    return '$count people cap';
  }

  @override
  String get itemHourlyWage => 'Order hourly rate';

  @override
  String get baseInfo => 'Base Info';

  @override
  String get peopleTip => 'Please enter the number of people';

  @override
  String get durationTip => 'Please enter the duration';

  @override
  String get applyContentTip => 'Please fill in the application content';

  @override
  String get amountTip => 'Please enter the amount';

  @override
  String minDurationTip(Object duration) {
    return 'At least $duration hours';
  }

  @override
  String get requireHint => 'Please note if there are special times or conditions...';

  @override
  String amountCantLess(Object amountStr) {
    return 'The amount cannot be less than $amountStr';
  }

  @override
  String get formatError => 'Format Error';

  @override
  String maxRequireTip(Object count) {
    return 'Special requirements should not exceed $count words';
  }

  @override
  String minApplyTip(Object count) {
    return 'Too little, please enter at least $count words';
  }

  @override
  String maxApplyTip(Object count) {
    return 'Too much content, enter $count words at most';
  }

  @override
  String minParticipantsTip(Object count) {
    return 'At least $count people participated';
  }

  @override
  String maxParticipantsTip(Object count) {
    return 'Up to $count people participated';
  }

  @override
  String limitParticipantsHelper(Object count) {
    return 'Limit: 1-$count people';
  }

  @override
  String limitDurationHelper(Object count) {
    return 'minimum $count hours';
  }

  @override
  String get priceDesc => 'Price (high to low)';

  @override
  String get priceAsc => 'Price (low to high)';

  @override
  String get durationDesc => 'Duration (high to low)';

  @override
  String get durationAsc => 'Duration (low to high)';

  @override
  String get noApplicants => 'No Applicants';

  @override
  String get confirmAccept => 'Confirm Accept';

  @override
  String get playExplain => 'Play Explain';

  @override
  String get mysteryTran => 'Passive order';

  @override
  String get dealTran => 'Task order';

  @override
  String get membershipReg => 'Membership registration';

  @override
  String get cvBizJuryReward => 'Jury reward';

  @override
  String get postSuccess => 'Post Success';

  @override
  String get postFailed => 'Post Failed';

  @override
  String get saveSuccess => 'save Success';

  @override
  String get canceledApply => 'You have canceled your application';

  @override
  String get payFailedTip => 'Payment confirmation failed, please contact customer service';

  @override
  String get acceptCompleteTip => 'The other party has accepted order completion.';

  @override
  String get changeToPending => 'The task status has changed to Pending Evaluation';

  @override
  String get rating => 'Rating';

  @override
  String get applySuccessTip => 'Application submitted successfully! Waiting for review';

  @override
  String get applyFailedTip => 'Application failed! Unknown error';

  @override
  String get loadFailed => 'Load Failed';

  @override
  String get withdrawal => 'Withdrawal';

  @override
  String get completedOrder => 'Order Finished';

  @override
  String get reviewAccount => 'Review Account';

  @override
  String get accountBlockedTitle => 'Account blocked';

  @override
  String get accountBlockedMainLine => 'Your account has been blocked.';

  @override
  String get accountBlockedDetailPrefix => 'Details: ';

  @override
  String get accountBannedTip => 'Your account has been blocked, details below. If you have any questions, please contact customer service. ';

  @override
  String get accountBannedTip2 => 'Your account has been disabled, details are as follows:';

  @override
  String get known => 'Known';

  @override
  String get cancellationSuccess => 'Successful cancellation';

  @override
  String get deleteItem => 'Delete order';

  @override
  String get sureDeleteItem => 'Are you sure you want to delete this order? This action cannot be reversed.';

  @override
  String get dealerNoRespondTip2 => 'If you do not respond after the timeout, the system will automatically confirm the completion of the order.';

  @override
  String get doerNoRespondTip2 => 'If you do not respond after the timeout, the system will automatically confirm that the order failed.';

  @override
  String get dealerWaitingRespondTip2 => 'Please wait patiently for the seller to respond; if the seller does not respond after the timeout, the system will automatically confirm the order failure.';

  @override
  String get doerWaitingRespondTip2 => 'Please wait patiently for the buyer to respond, if the buyer does not respond after the timeout, the system will automatically confirm the order completion.';

  @override
  String get doerAgreeNotCompleteTip2 => 'Acceptance means the order is not completed and therefore no order fee will be charged';

  @override
  String get dealerAgreeNotCompleteTip2 => 'Accept confirms the order completion on your behalf';

  @override
  String get emptyChatTip => 'No chat history yet, go say hello';

  @override
  String get contact => 'Contact';

  @override
  String get timeTran => 'Time Transaction';

  @override
  String get returnIdleGoods => 'Back to Idle Goods';

  @override
  String get playMystery => 'Play Mystery';

  @override
  String get publishDealZoneLabel => 'Zone';

  @override
  String get searchDealCategoryFilter => 'Zone filter';

  @override
  String get searchType => 'Search Type';

  @override
  String get searchTypeAcceptTime => 'Accept tasks';

  @override
  String get searchTypeBuyTime => 'Buy time';

  @override
  String get failedOrder => 'Failed Order';

  @override
  String get acceptNotCompleted => 'The other party has accepted but not completed';

  @override
  String get changedToFailed => 'The task status has changed to Task Failed';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Select from Album';

  @override
  String fileTooLarge(Object size) {
    return 'The size of the image cannot exceed ${size}MB';
  }

  @override
  String get searchDealTip => 'Search for deal sheets';

  @override
  String get sureUnpublish2 => 'If there is an applicant, all will be invalid';

  @override
  String fromHour(Object count) {
    return 'From $count Hour';
  }

  @override
  String get sendMessage => 'send Message';

  @override
  String get orderNotification => 'Order';

  @override
  String get chatMessage => 'Message';

  @override
  String get systemNotification => 'Notification';

  @override
  String get mysteryPostTip => 'Each user may publish only one blind box—write a clear self-introduction. For multiple orders or selling your time, go to [I want to sell my time] to create a passive order.';

  @override
  String get mysteryApplyPrivacyBanner => 'After you submit, your details stay private until the seller accepts the order and you confirm the start—only then can the seller see the blind box task.';

  @override
  String get submitMysteryTask => 'Submit blind box task';

  @override
  String get mysteryDetailPrivacyBanner => 'Mystery task details stay private until the seller accepts the order and you confirm the start—only then can the seller view the content.';

  @override
  String get mysterySelectPartnerPrivacyBanner => 'Blind box task details stay private until you accept the order and the buyer confirms the start—only then can you view the content.';

  @override
  String get mysteryPublisherPassiveCardPrivacyBanner => 'Blind box task details stay confidential until the buyer confirms the start—then you can view them.';

  @override
  String get favoriteSuccess => 'Favorite Success';

  @override
  String get favoriteFailed => 'Favorite Failed';

  @override
  String get unFavoriteSuccess => 'unFavorite Success';

  @override
  String get unFavoriteFailed => 'unFavorite Failed';

  @override
  String get hadAccept => 'You had accept';

  @override
  String get sureCancelApply2 => 'Sure Cancel Apply?';

  @override
  String get myWallet => 'My Balance';

  @override
  String get withdrawAmountTip => 'Enter the withdrawal amount';

  @override
  String get withdrawAmountTip2 => 'Please enter the withdrawal amount';

  @override
  String get validAmountTip => 'Please enter a valid amount';

  @override
  String get minAmountTip => 'The withdrawal amount must be greater than 0';

  @override
  String minBalanceTip(Object amount) {
    return 'Minimum successful withdrawal of $amount yuan';
  }

  @override
  String get noBalanceTip => 'Insufficient balance';

  @override
  String get withdrawFee => 'withdrawal fee';

  @override
  String get finalAmount => 'final payment amount';

  @override
  String bankAndAccount(Object account_num, Object bankName) {
    return 'Beneficiary Bank: $bankName (account suffix $account_num)';
  }

  @override
  String get withdrawSuccess => 'withdraw successful';

  @override
  String get confirmWithdraw => 'confirm withdrawal';

  @override
  String get idVerify => 'authentication';

  @override
  String get identityVerifyIncomplete => 'Incomplete';

  @override
  String get idFullNameTip => 'ID card full name in English';

  @override
  String get idFullNameHint => 'Please enter your full name in English, e.g., CHAN Siu Ming';

  @override
  String minCharacters(Object count) {
    return 'at least $count characters';
  }

  @override
  String get idNumberTip => 'ID number';

  @override
  String get idNumberHint => 'e.g., A1234567';

  @override
  String get idNumberValid => 'Please enter the correct Hong Kong Identity Card format (e.g. A1234567)';

  @override
  String get idFrontImage => 'ID card front';

  @override
  String get idFrontImageValid => 'Please add an image of the front of the ID card';

  @override
  String get idFrontImageTip => 'Please upload a photo of the front of your ID card (supported formats: JPG, PNG, max: 5MB)';

  @override
  String get emailTip => 'email address';

  @override
  String get emailHint => 'Please enter your email address';

  @override
  String get emailValid => 'Please enter a valid email';

  @override
  String get bankName => 'bank name';

  @override
  String get bankName2 => 'bank name';

  @override
  String get otherBankNameTip => 'Custom Bank Name';

  @override
  String get otherBankNameHint => 'Please enter the name of the bank';

  @override
  String get bankCode => 'bank code';

  @override
  String get bankCodeHint => 'Please enter the 3-digit bank code';

  @override
  String get bankCodeValid => 'must be 3 digits';

  @override
  String get branchCode => 'branch code';

  @override
  String get branchCodeTip => 'Please enter the 3-digit branch code';

  @override
  String get bankAccount => 'bank account number';

  @override
  String get bankAccountTip => 'Please enter your bank account number';

  @override
  String get bankAccountValid => 'must be 7-12 digits';

  @override
  String get fpsAccount => 'FPS Number (Phone Number)';

  @override
  String get fpsAccountTip => 'Please enter FPS Identifier or Mobile Number';

  @override
  String get submitData => 'submitData';

  @override
  String get bankSelectTip => 'Please select a bank';

  @override
  String get buildWithdraw => 'Build Withdraw';

  @override
  String get reviewYourData => 'Please review your information before submission.';

  @override
  String get bankInfo => 'Bank Information';

  @override
  String get settingReceive => 'setting receive';

  @override
  String get closeItem => 'Close order';

  @override
  String get closeItemTip => 'Once the order is closed it can no longer be applied. \nThis action cannot be undone.';

  @override
  String get itemInactive => 'This order is inactive or has been removed.';

  @override
  String get auditingTip => 'During the data review, please wait patiently...';

  @override
  String get returnEdit => 'return Edit';

  @override
  String get asked => 'Asked';

  @override
  String get chatHistory => 'Chat history';

  @override
  String get itemFinishedChatTip => 'The order is completed and messages cannot be sent';

  @override
  String get csProcessing2 => 'Customer service is reviewing the dispute for this order';

  @override
  String get contactCs2Tip => 'Apply to customer service to re-review this account. Please note that customer service will contact you during the process. ';

  @override
  String get receivingAccount => 'Receiving Account';

  @override
  String get reportResult => 'Report Result';

  @override
  String get reportInfo => 'Reporting Information';

  @override
  String get verificationResult => 'audit result';

  @override
  String get pendingVerification => 'Pending Audit';

  @override
  String get showActualAge => 'show actual age';

  @override
  String get showRangeAge => 'Show age range';

  @override
  String get cannotModifyTip => 'You have passed real-name authentication and cannot modify this information.';

  @override
  String get settingBank => 'Receiving account';

  @override
  String get cannotVerifyBank => 'Unable to verify bank information';

  @override
  String get cannotVerifyBankTip => 'Banking information cannot be done without authentication';

  @override
  String get gotoVerify => 'go to verify';

  @override
  String get ageShowModel => 'Age display method';

  @override
  String get verify => 'under review';

  @override
  String get confirmed => 'certified';

  @override
  String get jiebActivatedBadgeTip => 'JieB activated';

  @override
  String get rejected => 'rejected';

  @override
  String get selfie => 'personal recent photo';

  @override
  String get rejectedTip => 'The review failed, please fill it in';

  @override
  String rejectedTip2(Object rejectReason) {
    return 'Failed: $rejectReason';
  }

  @override
  String get selfieTip => 'Personal Recent Photos Usage Description';

  @override
  String get selfieTip2 => 'The photo is only used for transactions that require offline meetings, and will not be made public for both parties to verify their identities when meeting.';

  @override
  String get selfieTip3 => 'Ensure the safety of both parties: such as face-to-face transactions, door-to-door service, etc., if the appearance does not match, please be vigilant or terminate the transaction.';

  @override
  String get selectDob => 'select date of birth';

  @override
  String get dateOfBirth => 'date of birth';

  @override
  String get selectDobTip => 'Please select date of birth';

  @override
  String get male => 'male';

  @override
  String get female => 'female';

  @override
  String get gender => 'gender';

  @override
  String get selfiePostTip => 'Please upload a recent personal photo';

  @override
  String get confirmedSubmit => 'confirm submission';

  @override
  String get returnSubmit => 'Resubmit';

  @override
  String get bankVerifyConfirmedTip => 'You have been verified, please resubmit if you need to make changes';

  @override
  String get bankVerifyConfirmed => 'Bank account verified';

  @override
  String get verifyNCollection => 'Authentication & Collection';

  @override
  String get cvCenter2 => 'contribution value center';

  @override
  String get cv => 'contribution value';

  @override
  String get totalCv => 'Look at total contributions';

  @override
  String get reviewBound => 'evaluation reward';

  @override
  String get cvHistoryTabTrade => 'Trade';

  @override
  String get cvHistoryTabReview => 'Reviews';

  @override
  String get cvHistoryTabReward => 'Rewards';

  @override
  String get goodReviewBound => 'Praise Reward';

  @override
  String get verifyTip => 'To ensure the security of the transaction, please complete identity verification first.';

  @override
  String get juryDisputeConfirmTitle => 'Start jury ruling';

  @override
  String get juryDisputeConfirmMsg => 'You are about to enter the jury ruling process. This dispute will be decided by juror vote. Once a result is issued, it is final and cannot be challenged or withdrawn.';

  @override
  String get juryEscalationSectionTitle => 'Still deadlocked?';

  @override
  String get juryEscalationSectionHint => 'If you cannot resolve the dispute yourselves, you may request a jury decision. The platform will randomly select five jurors to review the case and deliver a verdict, in a fair and impartial process. Your identities are not disclosed to jurors and related information is kept strictly confidential.';

  @override
  String get juryEscalationActionLabel => 'Request jury ruling';

  @override
  String get juryPartyConsentActionTitle => 'Jury involvement confirmation';

  @override
  String get juryPartyConsentBadNotice => 'Cannot load request data. Try again from notifications.';

  @override
  String get juryPartyConsentDecline => 'Abandon dispute';

  @override
  String get juryPartyConsentAccept => 'Accept jury';

  @override
  String get juryPartyConsentRequestedToast => 'The other party will be asked to confirm whether they accept jury involvement. ';

  @override
  String get juryPartyConsentAcceptedNavigateHint => 'The jury process has started. ';

  @override
  String get juryPartyConsentDeclinedDone => 'Confirmed';

  @override
  String get juryPartyConsentOrderTitleLabel => 'Order details';

  @override
  String get juryPartyConsentScreenBody => 'The other party has requested that the platform jury resolve this order dispute. If you accept, the jury process will begin; jurors will vote on the dispute, and once a result is issued it is final and may not be appealed or withdrawn.';

  @override
  String get juryPartyConsentJuryFaqLink => 'Jury FAQ >';

  @override
  String get juryPartyConsentDeclineDialogTitle => 'Confirm abandoning dispute?';

  @override
  String get juryPartyConsentAcceptDialogTitle => 'Accept jury involvement';

  @override
  String get juryPartyConsentAcceptSupplementHint => 'Optional supplementary evidence (final submission if provided)';

  @override
  String get jurySupplementPhotosCaption => 'Supplementary photos (optional, up to 2)';

  @override
  String get jurySupplementSubmitConfirmMsg => 'This is your final submission and cannot be changed afterward. Submit now?';

  @override
  String get juryPartyConsentDeclineMsgDoer => 'By confirming, you abandon this dispute. The order will be treated as not completed and you will not receive payment.';

  @override
  String get juryPartyConsentDeclineMsgBuyer => 'By confirming, you abandon this dispute. The order will be treated as complete with no refund.';

  @override
  String get juryPartyConsentTimeRemaining => 'Time to respond: ';

  @override
  String get juryPartyConsentTimeoutSettled => 'No response before the deadline. The case was closed automatically.';

  @override
  String get juryPartyConsentAlreadyResolved => 'This confirmation was already completed. You do not need to respond again.';

  @override
  String get juryStatusRecruiting => 'Recruiting jurors';

  @override
  String get juryStatusVoting => 'Voting in progress';

  @override
  String get juryStatusClosed => 'Closed';

  @override
  String get juryResultDealerWins => 'Majority: buyer wins';

  @override
  String get juryResultApplicantWins => 'Majority: seller wins';

  @override
  String juryCvRewardCongrats(int points) {
    return 'Congratulations! Your vote matched the ruling. You earned $points contribution points.';
  }

  @override
  String get juryCvRewardVoteMismatch => 'Your vote did not match the winning side. You will not receive contribution points for this case.';

  @override
  String get juryVoteDealer => 'Buyer should win';

  @override
  String get juryVoteApplicant => 'Seller should win';

  @override
  String get juryVoteSubmit => 'Submit vote';

  @override
  String get juryVoteCvHint => 'Please vote carefully. You earn contribution points when your vote matches the winning side.';

  @override
  String get juryVoted => 'You have voted';

  @override
  String get juryWaitingVoteResult => 'Waiting for voting results';

  @override
  String get juryTaskTitleLabel => 'Order title:';

  @override
  String get juryTaskDescLabel => 'Description:';

  @override
  String get jurySectionCompletionHeading => 'Completion proof (provided by seller)';

  @override
  String get juryCompletionPhotosLabel => 'Photos';

  @override
  String get juryCompletionDescLabel => 'Completion notes';

  @override
  String get jurySectionTimelineHeading => 'Dispute timeline';

  @override
  String get juryVoteCountdownIntro => 'Please vote within the time limit. After it expires, this jury duty is treated as forfeited.';

  @override
  String juryVoteCountdownLine(String time) {
    return 'Countdown: $time';
  }

  @override
  String get juryVoteDeadlinePassed => 'The voting deadline has passed. You can no longer submit your vote.';

  @override
  String get juryExpand => 'Show more';

  @override
  String get juryCollapse => 'Show less';

  @override
  String get juryVoteConfirmTitle => 'Confirm vote';

  @override
  String juryVoteConfirmBody(String party) {
    return 'You chose 【$party】 to win. You cannot change this after submitting. Continue?';
  }

  @override
  String get juryVoteConfirmButton => 'Confirm';

  @override
  String get juryVoteReasonLabel => 'Reason for vote';

  @override
  String get juryVoteReasonHint => 'Required: 20–100 characters';

  @override
  String get juryVoteReasonTooShort => 'Reason must be at least 20 characters';

  @override
  String get juryVoteReasonTooLong => 'Reason must be at most 100 characters';

  @override
  String get juryCaseTitle => 'Jury case';

  @override
  String juryJurorCaseIntro(int points) {
    return 'Please review this case fairly and objectively. Vote within the time limit; if your vote matches the winning side, you will earn $points contribution points.';
  }

  @override
  String get juryPartyCaseAppBarTitle => 'Jury progress';

  @override
  String get juryPartyCasePendingCounterpartyTitle => 'Waiting for the other party';

  @override
  String get juryPartyCasePendingCounterpartyBody => 'You have applied for platform jury adjudication. We are now waiting for the other party to confirm acceptance within the time limit. If they do not accept, it will be treated as their withdrawal from the dispute.';

  @override
  String get juryPartyCasePendingYourConsentTitle => 'Your jury confirmation is needed';

  @override
  String get juryPartyCasePendingYourConsentBody => 'The other party has requested jury intervention. Open the system notification or message center to accept or decline within the time limit. Pull down to refresh this page.';

  @override
  String get juryPartyCaseEmptyProgressBody => 'No jury progress to show yet.';

  @override
  String get juryPartyCaseMetricJurorsCaption => 'Juror recruitment';

  @override
  String get juryPartyCaseMetricVotesCaption => 'Voting progress';

  @override
  String juryCaseCompletedAt(String time) {
    return 'Case completed: $time';
  }

  @override
  String get juryInviteActionTitle => 'Juror invitation';

  @override
  String juryInviteCaseNo(String caseNo) {
    return 'Case no.: $caseNo';
  }

  @override
  String juryInviteBodyLine1(int points) {
    return 'You are invited to serve as a juror and review this disputed order. If your vote matches the winning side, you will earn $points contribution points. Please review the case fairly and objectively.';
  }

  @override
  String get juryInviteRewardRulesTitle => 'Contribution point rules:';

  @override
  String get juryInviteRewardRulesBody => 'To discourage random voting, only jurors whose vote matches the final winning side receive contribution points.';

  @override
  String get juryInviteBodyLine2 => 'Please confirm whether you will take part in this jury before the countdown ends.';

  @override
  String get juryInviteExampleCaption => 'Example:';

  @override
  String get juryInviteExampleBody => 'Five jurors vote: 3 for Party A and 2 for Party B; Party A wins. Only the three jurors who voted for Party A receive contribution points.';

  @override
  String juryInviteCountdown(String time) {
    return 'Response deadline: $time';
  }

  @override
  String get juryInviteDecline => 'Give up';

  @override
  String get juryInviteAcceptConfirmTitle => 'Confirm acceptance';

  @override
  String get juryInviteAcceptConfirmMsg => 'Confirm you will take part in this jury? After accepting, please review and vote within the deadline.';

  @override
  String get juryInviteDeclineConfirmTitle => 'Confirm give up';

  @override
  String get juryInviteDeclineConfirmMsg => 'Confirm you are giving up this jury invitation? You cannot accept it again afterwards.';

  @override
  String get juryInviteBadNotice => 'Invalid invitation data';

  @override
  String get juryInviteAlreadyResponded => 'You have already responded to this jury invitation.';

  @override
  String get juryInviteEnteringCase => 'Opening jury case…';

  @override
  String get juryInviteExpired => 'This jury invitation has expired.';

  @override
  String get juryInviteDeclined => 'Given up';

  @override
  String get juryProfileDutyTitle => 'Jury case in progress';

  @override
  String juryProfileDutyVoteCountdown(String time) {
    return 'Vote countdown: $time';
  }

  @override
  String get juryProfileDutyRecruiting => 'Jurors are being recruited; voting will open soon';

  @override
  String get juryProfileDutyNotVoted => 'You have not voted yet. Tap to review the case and vote';

  @override
  String get juryProfileDutyVoteDeadlinePassed => 'The vote deadline has passed and you have not voted';

  @override
  String get juryProfileDutyVoted => 'You have voted; awaiting the verdict';

  @override
  String get juryProfileDutyTapToOpen => 'Tap to review the case and vote';

  @override
  String get juryCaseAlreadyOpenNavigate => 'A jury case is already in progress. Opening it for you.';

  @override
  String get juryPartyCaseIntro => 'Jurors vote fairly and impartially. Both parties\' identities are hidden and all information is kept strictly confidential.';

  @override
  String get juryPartyCaseDisputedItemsCaption => 'Disputed orders';

  @override
  String get juryPartyCaseTaskTitleCaption => 'Order title:';

  @override
  String get juryPartyCaseApplicationContentCaption => 'Application note (filled when accepting)';

  @override
  String get juryPartyCaseApplicationRequireCaption => 'Extra requirements (when accepting)';

  @override
  String juryPartyProgressRecruiting(int accepted, int target, int pending) {
    return 'Jurors on board: $accepted / $target · Pending invitations: $pending';
  }

  @override
  String juryPartyProgressVoting(int votes, int target) {
    return 'Votes received: $votes / $target';
  }

  @override
  String get juryRoleDealerShort => 'Buyer';

  @override
  String get juryRoleApplicantShort => 'Seller';

  @override
  String get juryRolePartyShort => 'Party';

  @override
  String juryEvidenceTimelineLine(String role, String time) {
    return '$role · $time';
  }

  @override
  String get juryEvidenceNoTimeline => 'No negotiation entries on file.';

  @override
  String get juryEvidenceNoCompletionExtras => 'No completion photos or remarks on file.';

  @override
  String get meetingTip => 'If you ask the buyer to set a meeting time for face-to-face delivery. At the agreed meeting time, the system will automatically display the other party\'s recent photos and verification code for both parties to verify their identities. ';

  @override
  String get setMeetingTime => 'Set meeting time';

  @override
  String get waitMeeting => 'wait for the buyer to set the meeting time';

  @override
  String get completeVerify => 'complete verification';

  @override
  String get completedVerify => 'Completed certification';

  @override
  String get cancelMeeting => 'cancel appointment';

  @override
  String get cancelMeetingTip => 'Are you sure you want to cancel this meeting?';

  @override
  String get cancelledMeeting => 'This appointment has been canceled';

  @override
  String leftTime(Object time) {
    return '$time time left';
  }

  @override
  String leftModify(Object time) {
    return '$time modifications left after committing';
  }

  @override
  String get modifyTime => 'Both parties have the right to change/cancel the appointment 2 times each';

  @override
  String get confirmMeeting => 'confirm appointment';

  @override
  String get meetingSuccess => 'appointment successful';

  @override
  String get modifyMeeting => 'Modify the meeting time';

  @override
  String get setMeetingDate => 'Set Meeting Date';

  @override
  String get setMeetingTime2 => 'Set meeting time';

  @override
  String get yourVerifyCode => 'Your verification code (provided to the other party)';

  @override
  String get inputPartnerCode => 'Please enter the 4-digit verification code displayed on the other person\'s phone';

  @override
  String get orderUpdatedTip => 'Order status updated, operation canceled';

  @override
  String get canceledMeetingTip => 'The other party has canceled the previous appointment, please renegotiate the time';

  @override
  String get resetMeeting => 'Reset Meeting Time';

  @override
  String get next => 'Next';

  @override
  String get verifyOther => 'verifyOther';

  @override
  String get verifySuccess => 'identity verification successful';

  @override
  String get cancelTimeExhausted => 'cancellations exhausted';

  @override
  String meetingTimeLock(Object timeStr) {
    return 'Lock $timeStr before the agreement, cannot be modified or canceled.';
  }

  @override
  String get cantCompletedOrder => 'cant Completed Order';

  @override
  String get verifyCodeFailed => 'Verification code does not match, please recheck';

  @override
  String get cantCompletedOrderTip => 'Unable to complete the order, please complete the face-to-face verification first';

  @override
  String get cantCancel => 'Unable to cancel';

  @override
  String get errorRetry => 'Error, please try again';

  @override
  String get modifyCancelMeeting => 'Modify/cancel the appointment';

  @override
  String meetupAutoRestoreTip(Object timeStr) {
    return 'If the agreed time is $timeStr and the other party does not show up, the button will automatically resume.';
  }

  @override
  String durationMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String durationHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String lockTimeWarningTitle(Object timeStr) {
    return 'The appointment in $timeStr is locked and cannot be modified or canceled, and a password confirmation is required.';
  }

  @override
  String get distributing => 'Distributing';

  @override
  String qualifiedMissionPeriodBuySellLine(int buyCompleted, int buyRequired, int sellCompleted, int sellRequired) {
    return 'Within period: Buy time $buyCompleted/$buyRequired | Sell time $sellCompleted/$sellRequired';
  }

  @override
  String get qualifiedMissionActivateGuide => 'Activation guide';

  @override
  String get qualifiedMissionActivateTitle => 'JieB Rewards';

  @override
  String get qualifiedMissionRemainingCountdownEmpty => '0 seconds left';

  @override
  String get qualifiedMissionPostAppJiebPendingLine1 => 'JieB Rewards completed';

  @override
  String get qualifiedMissionPostAppJiebPendingLine2 => 'Pending doubt-life plan qualification';

  @override
  String get qualifiedMissionPreOpenHint => 'JieB activation countdown will start immediately for 7 days once test launch begins.';

  @override
  String get myCV => 'My contribution value';

  @override
  String get paying => 'paying';

  @override
  String get balance2 => 'balance';

  @override
  String get toKnown => 'To Known';

  @override
  String get invalidRefer => 'Invalid Referrer';

  @override
  String get invalidReferTip => 'The referrer is invalid, whether to continue the registration';

  @override
  String get postTip2 => 'The time trading beta version is about to start, familiarize yourself with the gameplay, and rush the excitement to catch B! Watch out for activation at any time! ';

  @override
  String get afterAddTo => 'After Add To';

  @override
  String get gift => 'Gift';

  @override
  String homeAnnouncementCountdownDhms(String days, String hours, String minutes, String seconds) {
    return '${days}d $hours:$minutes:$seconds';
  }

  @override
  String homeAnnouncementCountdownHms(String hours, String minutes, String seconds) {
    return '$hours:$minutes:$seconds';
  }

  @override
  String homeAnnouncementCountdownMs(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String homeAnnouncementCountdownS(String seconds) {
    return '${seconds}s';
  }

  @override
  String get myWalletInfo => 'My Wallet Info';

  @override
  String get transTime => 'transaction time';

  @override
  String get transType => 'transaction type';

  @override
  String get transDetail => 'transaction details';

  @override
  String get taxFee => 'tax';

  @override
  String get finalReceivedAmount => 'Estimated Amount';

  @override
  String get withdrawSummary => 'Withdraw Summary';

  @override
  String get transStatus => 'Transaction Status';

  @override
  String get withdrawNo => 'Withdraw No';

  @override
  String get paid => 'Paid';

  @override
  String get withdrawAmount => 'Withdrawal Amount';

  @override
  String get selfiePrivacyTipPart1 => 'Based on privacy protection, viewing the partner\'s selfie ';

  @override
  String get selfiePrivacyTipHighlight => 'is only allowed once';

  @override
  String get selfiePrivacyTipPart2 => '. It is used to verify the identity of the order holder and ensure transaction security.';

  @override
  String get toViewSelfie => 'To View Selfie';

  @override
  String get orderContent => 'Order content';

  @override
  String get mysterySellerVoluntaryFailConfirm => 'The order will be marked as failed and the buyer will be refunded through the usual process. Continue?';

  @override
  String get acceptFailed => 'This transaction cannot be accepted for any application because it has not been reviewed';

  @override
  String get cannotWechat => 'Cant open Wechat';

  @override
  String get contact2 => 'Contact';

  @override
  String afterCompleted(Object time) {
    return 'Orders will be automatically completed after $time';
  }

  @override
  String get registeredOnWebOnly => 'This account is registered on the web only.';

  @override
  String get maxInputLimit => 'Maximum 1000 characters allowed.';

  @override
  String get accountNo => 'Account No';

  @override
  String get settlement => 'settlement';

  @override
  String get membershipFee => 'membership Fee';

  @override
  String get membershipExpiredMessage => 'Your membership has expired. Please renew to continue using the service.';

  @override
  String get toRenewal => 'Renewal';

  @override
  String get friendlyReminder => 'Friendly Reminder';

  @override
  String get idleMarketTabSearch => 'Search items';

  @override
  String get idleMarketRecentSearch => 'Recent searches';

  @override
  String get idleMarketClearRecent => 'Clear';

  @override
  String get idleMarketDetailComingSoon => 'Item details coming soon';

  @override
  String get idleMarketSearchEmpty => 'No matching idle items found';

  @override
  String get idleMarketSortItemPrice => 'Item price';

  @override
  String get idleMarketSortPublishTime => 'Publish time';

  @override
  String get idleMarketFilterIdentity => 'Identity verified';

  @override
  String get idleMarketFilterVerified => 'Verified';

  @override
  String get idleMarketFilterUnverified => 'Unverified';

  @override
  String get idleMarketFilterNotVerified => 'Not verified';

  @override
  String get idleMarketItemDetail => 'Item details';

  @override
  String get idleMarketDescription => 'Description';

  @override
  String get idleMarketContact => 'Contact';

  @override
  String get idleMarketSellerVerified => 'Verified seller';

  @override
  String get idleMarketSellerUnverified => 'Unverified seller';

  @override
  String get idleMarketNoDescription => 'No description';

  @override
  String get idleMarketNoContact => 'No contact information';

  @override
  String get noRelatedItems => 'No related items';

  @override
  String get noMoreData => 'No more data';

  @override
  String get delist => 'Delist';

  @override
  String get relist => 'Relist';

  @override
  String get postItem => 'Post Item';

  @override
  String get publishing => 'Publishing';

  @override
  String get soldOut => 'Sold Out';

  @override
  String get delisted => 'Delisted';

  @override
  String get idleGoodsHome => 'Goods Home';

  @override
  String get searchItems => 'Search Items';

  @override
  String get timeTrade => 'Time Trade';

  @override
  String get editItem => 'Edit Item';

  @override
  String get postItem2 => 'Post Item';

  @override
  String get contactInfo => 'Contact Info';

  @override
  String get uploadImageRequired => 'Please upload at least one product image';

  @override
  String get idleGoodsNavLine1 => 'Idle';

  @override
  String get idleGoodsNavLine2 => 'items';

  @override
  String get timeTradingNavLine1 => 'Time';

  @override
  String get timeTradingNavLine2 => 'Trade';

  @override
  String get withdrawMessage => 'Withdrawal message';

  @override
  String balanceDeductMessage(String amount) {
    return 'The annual renewal fee of $amount will be automatically deducted from your balance. Please confirm.';
  }

  @override
  String get processing => 'Processing';

  @override
  String get wantToGo => 'Where to go?';

  @override
  String get idleGoods => 'Idle Goods';

  @override
  String get timeTrading => 'Time Trading';

  @override
  String get activateTimeTradingAccount => 'Activate Time Trading';

  @override
  String get myTimeTrading => 'My Time Trading';

  @override
  String get changeBoundPhone => 'Change Bound Phone Number';

  @override
  String get phoneUpdateTip => 'If your phone number has changed, please update it in time';

  @override
  String get timeTradingSubtitle => 'Monetize Time, Create Value Together';

  @override
  String get idleGoodsSubtitle => 'Second-hand Circulation, Make the Best Use of Everything';

  @override
  String get idleGoodsMarketplace => 'Idle Goods Marketplace';

  @override
  String get confirmMarkAsSold => 'Confirm Mark as Sold';

  @override
  String get markAsSoldWarning => 'Once marked as sold, you cannot modify the details. This will be recorded in your profile.';

  @override
  String get forSale => 'For Sale';

  @override
  String get taskCenter => 'Task Center';

  @override
  String get condition => 'Condition';

  @override
  String get selectCondition => 'Select Condition';

  @override
  String get forFree => 'For Free';

  @override
  String get deliveryMethod => 'Delivery Method (Optional)';

  @override
  String get deliveryHint => 'District / MTR Station / Mail';

  @override
  String get forSaleCapsule => 'For Sale';

  @override
  String get forFreeCapsule => 'For Free';

  @override
  String get deliveryMethod2 => 'Delivery Method';

  @override
  String get deleteItemTitle => 'Are you sure you want to delete this item?';

  @override
  String get deleteItemWarning => 'This action cannot be undone once confirmed!';

  @override
  String get orderHasBeenCanceled => 'This order has been canceled';

  @override
  String get loginToView => 'Log in to view';

  @override
  String get listingBlindBoxTitle => 'Listing Blind Box Grand Prize';

  @override
  String get listingBlindBoxWebTitle => 'Draw blind box';

  @override
  String get listingBlindBoxProgressLink => 'Challenge rules / progress';

  @override
  String get listingBlindBoxApprovedCount => 'Approved listings';

  @override
  String listingBlindBoxPassedLevels(int passed, int total) {
    return 'Passed $passed/$total levels';
  }

  @override
  String get listingBlindBoxPassedPrefix => 'Passed';

  @override
  String get listingBlindBoxPassedSuffix => 'levels';

  @override
  String get listingBlindBoxGoDraw => 'Open blind box';

  @override
  String get listingBlindBoxInProgress => 'In progress';

  @override
  String get listingBlindBoxAllCleared => 'All cleared';

  @override
  String get escortReservationFunction => 'Escort Reservation Function';

  @override
  String get refundFailed => 'Refund failed';

  @override
  String get totalEarned => 'Total Earned';

  @override
  String get checkPayment => 'Check Payment';

  @override
  String get dragTip => 'Long-press the image to drag left or right to adjust the order';

  @override
  String get notificationSettings => 'notificationSettings';

  @override
  String get receivePushNotifications => 'receivePushNotifications';

  @override
  String get receivePushDesc => 'receivePushDesc';

  @override
  String get quietMode => 'quietMode';

  @override
  String get enableQuietMode => 'enableQuietMode';

  @override
  String get quietModeActiveDesc => 'quietModeActiveDesc';

  @override
  String get quietModeInactiveDesc => 'quietModeInactiveDesc';

  @override
  String get endTime => 'endTime';

  @override
  String get orderFinished => 'Order continues to be issued';

  @override
  String get orderFinishedTip => 'If you need to continue posting this task, the system will retain existing applicants.';

  @override
  String get notNeed => 'Not Need';

  @override
  String get block => 'Block';

  @override
  String get blockConfirmTitle => 'Confirm block this user';

  @override
  String get blockConfirmMsg => 'Once blocked, the user will not be able to send you any messages. You can unblock them later in Settings → Notification Settings to restore communication.';

  @override
  String get blockedUsersTitle => 'Blocked users';

  @override
  String get unblock => 'Unblock';

  @override
  String get unblockConfirmTitle => 'Unblock user';

  @override
  String unblockConfirmMsg(String username) {
    return 'Are you sure you want to remove \"$username\" from your block list? They will be able to send you messages again.';
  }

  @override
  String get blockedListEmptyTitle => 'Your block list is empty';

  @override
  String get blockedListEmptySubtitle => 'Blocked users will appear here';

  @override
  String get freePlanLimitPostIdleItems => 'Free plan limited to posting idle items only';

  @override
  String itemSelect(Object total) {
    return '$total items selected';
  }

  @override
  String confirmMarkSold(Object count) {
    return 'Are you sure the selected $count items have been sold?';
  }

  @override
  String confirmDelist(Object count) {
    return 'Are you sure you want to delist the selected $count items?';
  }

  @override
  String confirmRelist(Object count) {
    return 'Are you sure you want to relist the selected $count items?';
  }

  @override
  String confirmDeleteItems(Object count) {
    return 'Are you sure you want to permanently delete the selected $count items? This action cannot be undone!';
  }

  @override
  String get cancelSelection => 'Cancel Selection';

  @override
  String get applicantRequirements => 'Applicant requirements';

  @override
  String get applicantRequirementsOptionalHint => 'Optional — helps you find the right applicants';

  @override
  String get applicantRequirementsNote => 'Requirements';

  @override
  String get applicantRequirementsNoteHint => 'Experience/years, skills, tools or materials provided';

  @override
  String get applicantRequirementsAgeMin => 'Min';

  @override
  String get applicantRequirementsAgeMax => 'Max';

  @override
  String applicantRequirementsAgeRange(int min, int max) {
    return '$min–$max years old';
  }

  @override
  String applicantRequirementsAgeMinOnly(int min) {
    return '$min+ years old';
  }

  @override
  String applicantRequirementsAgeMaxOnly(int max) {
    return 'Under $max years old';
  }

  @override
  String get applicantRequirementsAgeRangeInvalid => 'Maximum age must be greater than or equal to minimum age';

  @override
  String get applicantRequirementsApplyMismatch => 'Your age/gender does not fully meet the requirements. Your chance of being selected is lower. Continue applying?';

  @override
  String get applicantRequirementsNotMet => 'Requirements not met';

  @override
  String get applicantRequirementsMet => 'Meets requirements';
}
