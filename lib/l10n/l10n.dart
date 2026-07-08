import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_en.dart';
import 'l10n_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n? of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n);
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale('zh', 'HK')
  ];

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @rewardAmount.
  ///
  /// In en, this message translates to:
  /// **'Reward amount'**
  String get rewardAmount;

  /// No description provided for @orderAmount.
  ///
  /// In en, this message translates to:
  /// **'Order amount'**
  String get orderAmount;

  /// No description provided for @withinCircle.
  ///
  /// In en, this message translates to:
  /// **'You must be within the circle on the map to apply for this deal'**
  String get withinCircle;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @taskMode.
  ///
  /// In en, this message translates to:
  /// **'Task mode'**
  String get taskMode;

  /// No description provided for @continuousMode.
  ///
  /// In en, this message translates to:
  /// **'Continuous (can be taken repeatedly)'**
  String get continuousMode;

  /// No description provided for @singleMode.
  ///
  /// In en, this message translates to:
  /// **'Single (one time)'**
  String get singleMode;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @around.
  ///
  /// In en, this message translates to:
  /// **'~'**
  String get around;

  /// No description provided for @anyLocation.
  ///
  /// In en, this message translates to:
  /// **'Any Location'**
  String get anyLocation;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not Provided'**
  String get notProvided;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @failDisplay.
  ///
  /// In en, this message translates to:
  /// **'Failed to display'**
  String get failDisplay;

  /// No description provided for @setting.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get setting;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get payment;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @allRecords.
  ///
  /// In en, this message translates to:
  /// **'All records'**
  String get allRecords;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @keyword.
  ///
  /// In en, this message translates to:
  /// **'Keyword'**
  String get keyword;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @searchCategory.
  ///
  /// In en, this message translates to:
  /// **'Search categories'**
  String get searchCategory;

  /// No description provided for @categoryAndTags.
  ///
  /// In en, this message translates to:
  /// **'Category/Tags'**
  String get categoryAndTags;

  /// No description provided for @specifyRange.
  ///
  /// In en, this message translates to:
  /// **'Specify range'**
  String get specifyRange;

  /// No description provided for @filterRange.
  ///
  /// In en, this message translates to:
  /// **'Task range'**
  String get filterRange;

  /// No description provided for @sortNearestToMe.
  ///
  /// In en, this message translates to:
  /// **'Nearest to me'**
  String get sortNearestToMe;

  /// No description provided for @distance500m.
  ///
  /// In en, this message translates to:
  /// **'500 m'**
  String get distance500m;

  /// No description provided for @distance800m.
  ///
  /// In en, this message translates to:
  /// **'800 m'**
  String get distance800m;

  /// No description provided for @distance1km.
  ///
  /// In en, this message translates to:
  /// **'1 km'**
  String get distance1km;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @sorting.
  ///
  /// In en, this message translates to:
  /// **'Sorting'**
  String get sorting;

  /// No description provided for @extra.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get extra;

  /// No description provided for @tenK.
  ///
  /// In en, this message translates to:
  /// **'10 K'**
  String get tenK;

  /// No description provided for @k.
  ///
  /// In en, this message translates to:
  /// **'k'**
  String get k;

  /// No description provided for @locNotYetSelected.
  ///
  /// In en, this message translates to:
  /// **'Location Not Yet Selected'**
  String get locNotYetSelected;

  /// No description provided for @selectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Selected Location'**
  String get selectedLocation;

  /// No description provided for @mapSearch.
  ///
  /// In en, this message translates to:
  /// **'Map Search'**
  String get mapSearch;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapView;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @pReply.
  ///
  /// In en, this message translates to:
  /// **'Reply/Cancel'**
  String get pReply;

  /// No description provided for @pComplete.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get pComplete;

  /// No description provided for @pRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get pRate;

  /// No description provided for @pApply.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get pApply;

  /// No description provided for @pPost.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get pPost;

  /// No description provided for @applying.
  ///
  /// In en, this message translates to:
  /// **'Applying'**
  String get applying;

  /// No description provided for @orderTitleAlert.
  ///
  /// In en, this message translates to:
  /// **'At least 5 characters'**
  String get orderTitleAlert;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @mapRange800.
  ///
  /// In en, this message translates to:
  /// **'Users must be within 800 meters of the location'**
  String get mapRange800;

  /// No description provided for @addressNotFound.
  ///
  /// In en, this message translates to:
  /// **'Address not found'**
  String get addressNotFound;

  /// No description provided for @inputNumber.
  ///
  /// In en, this message translates to:
  /// **'Please input integer'**
  String get inputNumber;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **' years old'**
  String get age;

  /// No description provided for @accSettings.
  ///
  /// In en, this message translates to:
  /// **'Account settings'**
  String get accSettings;

  /// No description provided for @username15Char.
  ///
  /// In en, this message translates to:
  /// **'Username cannot exceed 15 characters'**
  String get username15Char;

  /// No description provided for @username2Char.
  ///
  /// In en, this message translates to:
  /// **'Username must contain at least 2 characters'**
  String get username2Char;

  /// No description provided for @usernameNoSpace.
  ///
  /// In en, this message translates to:
  /// **'Username cannot contain spaces'**
  String get usernameNoSpace;

  /// No description provided for @usernameNoEmoji.
  ///
  /// In en, this message translates to:
  /// **'Username cannot contain emojis'**
  String get usernameNoEmoji;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @birth.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birth;

  /// No description provided for @mr.
  ///
  /// In en, this message translates to:
  /// **'Mr'**
  String get mr;

  /// No description provided for @lastname.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastname;

  /// No description provided for @firstname.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstname;

  /// No description provided for @validEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get validEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @des.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get des;

  /// No description provided for @userProfUpdated.
  ///
  /// In en, this message translates to:
  /// **'User profile has been updated'**
  String get userProfUpdated;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get save;

  /// No description provided for @changePhoneNo.
  ///
  /// In en, this message translates to:
  /// **'Change Phone No.'**
  String get changePhoneNo;

  /// No description provided for @changePw.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePw;

  /// No description provided for @apply800Alert.
  ///
  /// In en, this message translates to:
  /// **'This task must be within the scope before you can apply'**
  String get apply800Alert;

  /// No description provided for @kmToEnterRange.
  ///
  /// In en, this message translates to:
  /// **'You have {km} Km to enter the range'**
  String kmToEnterRange(String km);

  /// No description provided for @kmToEnterRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Distance is updated in real time. When you enter the range, the \'Accept Task\' button will light up automatically.'**
  String get kmToEnterRangeHint;

  /// No description provided for @inRangeClickToApply.
  ///
  /// In en, this message translates to:
  /// **'Already in range, please click the button below to apply'**
  String get inRangeClickToApply;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @platformGuide.
  ///
  /// In en, this message translates to:
  /// **'Platform guide'**
  String get platformGuide;

  /// No description provided for @playHow.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get playHow;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @en.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get en;

  /// No description provided for @applied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get applied;

  /// No description provided for @searchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search Country'**
  String get searchCountry;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get inProgress;

  /// No description provided for @hkd.
  ///
  /// In en, this message translates to:
  /// **'HKD'**
  String get hkd;

  /// No description provided for @editDeal.
  ///
  /// In en, this message translates to:
  /// **'Edit Deal'**
  String get editDeal;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Save Draft'**
  String get draft;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @cancelDeal.
  ///
  /// In en, this message translates to:
  /// **'Cancel Deal'**
  String get cancelDeal;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @dealDetail.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get dealDetail;

  /// No description provided for @doer.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get doer;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @createdAt.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get createdAt;

  /// No description provided for @paymentNumber.
  ///
  /// In en, this message translates to:
  /// **'Payment Number'**
  String get paymentNumber;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @paymentTime.
  ///
  /// In en, this message translates to:
  /// **'Payment Time'**
  String get paymentTime;

  /// No description provided for @finishTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'The <Complete deal> button will only be available after {mins} minutes. If you\'ve completed the deal within {mins} minutes please contact the buyer to confirm.'**
  String finishTimeLimit(Object mins);

  /// No description provided for @proposeCancelDeal.
  ///
  /// In en, this message translates to:
  /// **'Propose Cancel deal'**
  String get proposeCancelDeal;

  /// Blind-box mystery order: applicant (service seller) cancel/terminate action label instead of Propose cancel.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete'**
  String get mysterySellerUnableToComplete;

  /// No description provided for @cancelDealConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to cancel the deal?'**
  String get cancelDealConfirm;

  /// No description provided for @cancelDealRecordTip.
  ///
  /// In en, this message translates to:
  /// **'*Cancelling a deal will be recorded in your rating profile'**
  String get cancelDealRecordTip;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @afterCancelDealTip.
  ///
  /// In en, this message translates to:
  /// **'After cancelling the deal, the full payment amount will be refunded to your account.'**
  String get afterCancelDealTip;

  /// No description provided for @cancelReasons.
  ///
  /// In en, this message translates to:
  /// **'Cancel Reasons'**
  String get cancelReasons;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment...'**
  String get comment;

  /// No description provided for @considerBeforeSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Please consider before submitting'**
  String get considerBeforeSubmitting;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @selectReasonException.
  ///
  /// In en, this message translates to:
  /// **'Please select the reason'**
  String get selectReasonException;

  /// No description provided for @ratingsRecord.
  ///
  /// In en, this message translates to:
  /// **'Ratings Record'**
  String get ratingsRecord;

  /// No description provided for @proposedReasons.
  ///
  /// In en, this message translates to:
  /// **'Proposed Reasons'**
  String get proposedReasons;

  /// No description provided for @detailComment.
  ///
  /// In en, this message translates to:
  /// **'Detail Comment'**
  String get detailComment;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @propose.
  ///
  /// In en, this message translates to:
  /// **'Propose '**
  String get propose;

  /// No description provided for @notComplete.
  ///
  /// In en, this message translates to:
  /// **'Not Complete'**
  String get notComplete;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate '**
  String get rate;

  /// No description provided for @haveNo.
  ///
  /// In en, this message translates to:
  /// **'No '**
  String get haveNo;

  /// No description provided for @finishTime.
  ///
  /// In en, this message translates to:
  /// **'Finish Time'**
  String get finishTime;

  /// No description provided for @confirmTime.
  ///
  /// In en, this message translates to:
  /// **'Confirm Time'**
  String get confirmTime;

  /// No description provided for @writeComment.
  ///
  /// In en, this message translates to:
  /// **'Comment...'**
  String get writeComment;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @mid.
  ///
  /// In en, this message translates to:
  /// **'Mid'**
  String get mid;

  /// No description provided for @bad.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get bad;

  /// No description provided for @cancelApply.
  ///
  /// In en, this message translates to:
  /// **'Cancel Application'**
  String get cancelApply;

  /// No description provided for @currentlyNoRecord.
  ///
  /// In en, this message translates to:
  /// **'Currently No Record'**
  String get currentlyNoRecord;

  /// No description provided for @marketTabAcceptTime.
  ///
  /// In en, this message translates to:
  /// **'Sell your own time'**
  String get marketTabAcceptTime;

  /// No description provided for @marketTabBuyTime.
  ///
  /// In en, this message translates to:
  /// **'Buy others\' time'**
  String get marketTabBuyTime;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @oldPwd.
  ///
  /// In en, this message translates to:
  /// **'Old Password'**
  String get oldPwd;

  /// No description provided for @newPwd.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPwd;

  /// No description provided for @confirmPwd.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPwd;

  /// No description provided for @otp.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get otp;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @finishImage.
  ///
  /// In en, this message translates to:
  /// **'Finish Image'**
  String get finishImage;

  /// No description provided for @notCompleteReason.
  ///
  /// In en, this message translates to:
  /// **'Not Complete Reason'**
  String get notCompleteReason;

  /// No description provided for @notCompleteSubmitTip.
  ///
  /// In en, this message translates to:
  /// **'Please communicate with the seller before submitting'**
  String get notCompleteSubmitTip;

  /// No description provided for @closedDeal.
  ///
  /// In en, this message translates to:
  /// **'Closed deal'**
  String get closedDeal;

  /// No description provided for @closeTime.
  ///
  /// In en, this message translates to:
  /// **'Close Time'**
  String get closeTime;

  /// No description provided for @failedVerification.
  ///
  /// In en, this message translates to:
  /// **'Failed Verification'**
  String get failedVerification;

  /// No description provided for @failedReason.
  ///
  /// In en, this message translates to:
  /// **'Failed Reason'**
  String get failedReason;

  /// No description provided for @completedDeal.
  ///
  /// In en, this message translates to:
  /// **'Order completed'**
  String get completedDeal;

  /// No description provided for @failedDeal.
  ///
  /// In en, this message translates to:
  /// **'Failed deal'**
  String get failedDeal;

  /// No description provided for @refundTime.
  ///
  /// In en, this message translates to:
  /// **'Refund Time'**
  String get refundTime;

  /// No description provided for @sureNotComplete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to propose not complete?'**
  String get sureNotComplete;

  /// No description provided for @sureApply.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to apply?'**
  String get sureApply;

  /// No description provided for @sureCancelApply.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to cancel the application?'**
  String get sureCancelApply;

  /// No description provided for @cancelApplyTip.
  ///
  /// In en, this message translates to:
  /// **'The same deal can only be applied twice'**
  String get cancelApplyTip;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @nearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearby;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid Phone Number'**
  String get invalidPhoneNumber;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @proceed.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get proceed;

  /// No description provided for @agreeTerms1.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get agreeTerms1;

  /// No description provided for @encounteredProblem.
  ///
  /// In en, this message translates to:
  /// **'Encontered Problem?'**
  String get encounteredProblem;

  /// No description provided for @otpLogin.
  ///
  /// In en, this message translates to:
  /// **'OTP Login'**
  String get otpLogin;

  /// No description provided for @pwdLogin.
  ///
  /// In en, this message translates to:
  /// **'Password Login'**
  String get pwdLogin;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @agreeTermsValidate.
  ///
  /// In en, this message translates to:
  /// **'You have to agree to the Terms and Conditions to continue'**
  String get agreeTermsValidate;

  /// No description provided for @langSetting.
  ///
  /// In en, this message translates to:
  /// **'Language Setting'**
  String get langSetting;

  /// No description provided for @newAccReg.
  ///
  /// In en, this message translates to:
  /// **'Register a New Account'**
  String get newAccReg;

  /// No description provided for @pwd.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get pwd;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get sort;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @searchLocation.
  ///
  /// In en, this message translates to:
  /// **'Search Location'**
  String get searchLocation;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @userTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get userTitle;

  /// No description provided for @unpublish.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get unpublish;

  /// No description provided for @extraFee.
  ///
  /// In en, this message translates to:
  /// **'Extra Fee'**
  String get extraFee;

  /// No description provided for @userCloseDeal.
  ///
  /// In en, this message translates to:
  /// **'Close deal'**
  String get userCloseDeal;

  /// No description provided for @ageTitle.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageTitle;

  /// No description provided for @profileMemberBasicUser.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get profileMemberBasicUser;

  /// No description provided for @profileMemberUpgradeChevron.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get profileMemberUpgradeChevron;

  /// No description provided for @memberUpgradePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade membership'**
  String get memberUpgradePageTitle;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @reportReason.
  ///
  /// In en, this message translates to:
  /// **'Report Reason(s)'**
  String get reportReason;

  /// No description provided for @reportEvident.
  ///
  /// In en, this message translates to:
  /// **'Photo Evidents (at most three pictures)'**
  String get reportEvident;

  /// No description provided for @noCommentException.
  ///
  /// In en, this message translates to:
  /// **'Please provide detail comment'**
  String get noCommentException;

  /// No description provided for @userInfo.
  ///
  /// In en, this message translates to:
  /// **'User Information'**
  String get userInfo;

  /// No description provided for @registerDate.
  ///
  /// In en, this message translates to:
  /// **'Register Date'**
  String get registerDate;

  /// No description provided for @searchResult.
  ///
  /// In en, this message translates to:
  /// **'Search Result'**
  String get searchResult;

  /// No description provided for @searchUser.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get searchUser;

  /// No description provided for @searchFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get searchFilterReset;

  /// No description provided for @searchFilterCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get searchFilterCollapse;

  /// No description provided for @searchFilterAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get searchFilterAny;

  /// No description provided for @searchResultEmptyForKeyword.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{keyword}\". Try a different keyword.'**
  String searchResultEmptyForKeyword(String keyword);

  /// No description provided for @searchUserEmptyForKeyword.
  ///
  /// In en, this message translates to:
  /// **'No users found for \"{keyword}\". Try a different keyword.'**
  String searchUserEmptyForKeyword(String keyword);

  /// No description provided for @searchUserComingSoon.
  ///
  /// In en, this message translates to:
  /// **'User search is coming soon'**
  String get searchUserComingSoon;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @application.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 application} other {{count} applications}}'**
  String application(num count);

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View '**
  String get view;

  /// No description provided for @viewCurrentAreaOrders.
  ///
  /// In en, this message translates to:
  /// **'View current area orders'**
  String get viewCurrentAreaOrders;

  /// No description provided for @currentAreaOrders.
  ///
  /// In en, this message translates to:
  /// **'Current area orders'**
  String get currentAreaOrders;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @chosenDoer.
  ///
  /// In en, this message translates to:
  /// **'Chosen seller'**
  String get chosenDoer;

  /// No description provided for @selectPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Select the payment method'**
  String get selectPaymentMethod;

  /// No description provided for @selectPaymentMethodException.
  ///
  /// In en, this message translates to:
  /// **'Please select the payment method'**
  String get selectPaymentMethodException;

  /// No description provided for @ms.
  ///
  /// In en, this message translates to:
  /// **'Ms.'**
  String get ms;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @noConnection.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noConnection;

  /// No description provided for @deleteDeal.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteDeal;

  /// No description provided for @sureDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to delete the deal? This action is irreversible.'**
  String get sureDelete;

  /// No description provided for @notLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'You are not logged in'**
  String get notLoggedIn;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason(s)'**
  String get reason;

  /// No description provided for @respond.
  ///
  /// In en, this message translates to:
  /// **'Respond'**
  String get respond;

  /// No description provided for @pwdSet.
  ///
  /// In en, this message translates to:
  /// **'Password set'**
  String get pwdSet;

  /// No description provided for @generalFieldException.
  ///
  /// In en, this message translates to:
  /// **'Please make sure you have entered the correct information'**
  String get generalFieldException;

  /// No description provided for @confirmPwdException.
  ///
  /// In en, this message translates to:
  /// **'Entered password is not the same as the new password'**
  String get confirmPwdException;

  /// No description provided for @pwdRequirement.
  ///
  /// In en, this message translates to:
  /// **'Password must compose of 6-16 characters'**
  String get pwdRequirement;

  /// No description provided for @pwdSetting.
  ///
  /// In en, this message translates to:
  /// **'Password Setting'**
  String get pwdSetting;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network Error'**
  String get networkError;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a phone number'**
  String get enterPhoneNumber;

  /// No description provided for @cannotApply.
  ///
  /// In en, this message translates to:
  /// **'Cannot Apply'**
  String get cannotApply;

  /// No description provided for @cannotApplyTip.
  ///
  /// In en, this message translates to:
  /// **'You have already applied for this deal twice or cancelled this deal before'**
  String get cannotApplyTip;

  /// No description provided for @priceLimit.
  ///
  /// In en, this message translates to:
  /// **'Price must be at least \${price}'**
  String priceLimit(Object price);

  /// No description provided for @dealPriceTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Amount must not exceed {max}'**
  String dealPriceTooHigh(String max);

  /// No description provided for @timeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout'**
  String get timeout;

  /// No description provided for @failedToSearch.
  ///
  /// In en, this message translates to:
  /// **'Failed To Search'**
  String get failedToSearch;

  /// No description provided for @noResult.
  ///
  /// In en, this message translates to:
  /// **'No Matching Result'**
  String get noResult;

  /// No description provided for @searchResultEmptyTryOtherTypes.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this category. Try another type below.'**
  String get searchResultEmptyTryOtherTypes;

  /// No description provided for @pressAgainToQuit.
  ///
  /// In en, this message translates to:
  /// **'Press again to quit'**
  String get pressAgainToQuit;

  /// No description provided for @googleServiceException.
  ///
  /// In en, this message translates to:
  /// **'Google\'s service is temporarily unavailable.'**
  String get googleServiceException;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown Error'**
  String get unknownError;

  /// No description provided for @dealWarned.
  ///
  /// In en, this message translates to:
  /// **'This deal is warned by the admin as it failed the verification process.'**
  String get dealWarned;

  /// No description provided for @dealWarnedEdit.
  ///
  /// In en, this message translates to:
  /// **'the order violates the rules, check the reasons'**
  String get dealWarnedEdit;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// No description provided for @extraFeeAmount.
  ///
  /// In en, this message translates to:
  /// **'Extra Fee Amount'**
  String get extraFeeAmount;

  /// No description provided for @enterFee.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount of fee...'**
  String get enterFee;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @closeDealTip.
  ///
  /// In en, this message translates to:
  /// **'Once the deal is closed it can no longer be applied. \nThis action cannot be undone.'**
  String get closeDealTip;

  /// No description provided for @pwdEmpty.
  ///
  /// In en, this message translates to:
  /// **'Password cannot be empty.'**
  String get pwdEmpty;

  /// No description provided for @enterPwd.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPwd;

  /// No description provided for @completeDeal.
  ///
  /// In en, this message translates to:
  /// **'Complete order'**
  String get completeDeal;

  /// No description provided for @completionInfo.
  ///
  /// In en, this message translates to:
  /// **'Completion details'**
  String get completionInfo;

  /// No description provided for @canAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'You can add photo'**
  String get canAddPhoto;

  /// No description provided for @contactCs.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactCs;

  /// No description provided for @reminded.
  ///
  /// In en, this message translates to:
  /// **'Reminded'**
  String get reminded;

  /// No description provided for @connectToInternet.
  ///
  /// In en, this message translates to:
  /// **'Connect to the Internet before proceeding...'**
  String get connectToInternet;

  /// No description provided for @failToConnect.
  ///
  /// In en, this message translates to:
  /// **'Failed to connect'**
  String get failToConnect;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @slowNetwork.
  ///
  /// In en, this message translates to:
  /// **'Slow Network'**
  String get slowNetwork;

  /// No description provided for @dealer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get dealer;

  /// No description provided for @noDetailComment.
  ///
  /// In en, this message translates to:
  /// **'No Detail Comment'**
  String get noDetailComment;

  /// No description provided for @response.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get response;

  /// No description provided for @waitFor.
  ///
  /// In en, this message translates to:
  /// **'Wait for '**
  String get waitFor;

  /// No description provided for @orderRatings.
  ///
  /// In en, this message translates to:
  /// **'Order Ratings'**
  String get orderRatings;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTime;

  /// No description provided for @dealerReview.
  ///
  /// In en, this message translates to:
  /// **'Buyer review'**
  String get dealerReview;

  /// No description provided for @doerReview.
  ///
  /// In en, this message translates to:
  /// **'Seller review'**
  String get doerReview;

  /// No description provided for @rComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get rComment;

  /// No description provided for @noRComment.
  ///
  /// In en, this message translates to:
  /// **'No Comment'**
  String get noRComment;

  /// No description provided for @proposeTime.
  ///
  /// In en, this message translates to:
  /// **'Propose Time'**
  String get proposeTime;

  /// No description provided for @dealerNoRespondTip.
  ///
  /// In en, this message translates to:
  /// **'If you failed to respond within the timeframe, the system will automatically confirm that the order has been completed.'**
  String get dealerNoRespondTip;

  /// No description provided for @doerNoRespondTip.
  ///
  /// In en, this message translates to:
  /// **'If you failed to respond within the timeframe, the system will automatically confirm that the order failed.'**
  String get doerNoRespondTip;

  /// No description provided for @dealerWaitingRespondTip.
  ///
  /// In en, this message translates to:
  /// **'Please wait patiently for the seller\'s response. If the seller does not respond, the system will automatically confirm that the order failed.'**
  String get dealerWaitingRespondTip;

  /// No description provided for @doerWaitingRespondTip.
  ///
  /// In en, this message translates to:
  /// **'Please wait patiently for the buyer\'s response. If the buyer does not respond, the system will automatically confirm that the order is completed.'**
  String get doerWaitingRespondTip;

  /// No description provided for @waitingRespond.
  ///
  /// In en, this message translates to:
  /// **'Please wait for {partner}\'s response'**
  String waitingRespond(Object partner);

  /// No description provided for @doerAgreeNotCompleteTip.
  ///
  /// In en, this message translates to:
  /// **'Accepting means that the deal has not been completed and therefore no task fee will be paid.'**
  String get doerAgreeNotCompleteTip;

  /// No description provided for @dealerAgreeNotCompleteTip.
  ///
  /// In en, this message translates to:
  /// **'Accepting means that the order has been completed.'**
  String get dealerAgreeNotCompleteTip;

  /// No description provided for @selectRatingException.
  ///
  /// In en, this message translates to:
  /// **'Please select ratings'**
  String get selectRatingException;

  /// No description provided for @reviewSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Review Submitted'**
  String get reviewSubmitted;

  /// No description provided for @phoneUpdated.
  ///
  /// In en, this message translates to:
  /// **'Phone Number Updated'**
  String get phoneUpdated;

  /// No description provided for @pwdUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password Updated'**
  String get pwdUpdated;

  /// No description provided for @langUpdated.
  ///
  /// In en, this message translates to:
  /// **'Language Updated'**
  String get langUpdated;

  /// No description provided for @doerComplete.
  ///
  /// In en, this message translates to:
  /// **'Seller has completed'**
  String get doerComplete;

  /// No description provided for @toBeAccepted.
  ///
  /// In en, this message translates to:
  /// **'To Be Accepted'**
  String get toBeAccepted;

  /// No description provided for @remindConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remind buyer'**
  String get remindConfirm;

  /// No description provided for @cantComplete.
  ///
  /// In en, this message translates to:
  /// **'To be completed'**
  String get cantComplete;

  /// No description provided for @findSomeGoodStuff.
  ///
  /// In en, this message translates to:
  /// **'What to pick up today...'**
  String get findSomeGoodStuff;

  /// No description provided for @noMore.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the end'**
  String get noMore;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @pullToLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Pull to load more'**
  String get pullToLoadMore;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @favorited.
  ///
  /// In en, this message translates to:
  /// **'Favorited'**
  String get favorited;

  /// No description provided for @favoriteScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'My favorites'**
  String get favoriteScreenTitle;

  /// No description provided for @refreshed.
  ///
  /// In en, this message translates to:
  /// **'Refreshed'**
  String get refreshed;

  /// No description provided for @profile2.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile2;

  /// No description provided for @mapRangeSearch.
  ///
  /// In en, this message translates to:
  /// **'You will have to be within the 800 meters of the location'**
  String get mapRangeSearch;

  /// No description provided for @searchDeal.
  ///
  /// In en, this message translates to:
  /// **'Search deal'**
  String get searchDeal;

  /// No description provided for @locationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled.'**
  String get locationDisabled;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are permanently denied.'**
  String get locationDenied;

  /// No description provided for @enterNewPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a New Phone Number'**
  String get enterNewPhone;

  /// No description provided for @receiveOTP.
  ///
  /// In en, this message translates to:
  /// **'You will receive a 6-digit one-time-passcode'**
  String get receiveOTP;

  /// No description provided for @captchaTip.
  ///
  /// In en, this message translates to:
  /// **'Slide the puzzle to prove you\'re not a robot'**
  String get captchaTip;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter the OTP'**
  String get enterOtp;

  /// No description provided for @didNotReceive.
  ///
  /// In en, this message translates to:
  /// **'Did not receive the OTP?'**
  String get didNotReceive;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed Authentication'**
  String get authFailed;

  /// No description provided for @incorrectOtp.
  ///
  /// In en, this message translates to:
  /// **'Incorrect OTP'**
  String get incorrectOtp;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resend;

  /// No description provided for @noFavorite.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavorite;

  /// No description provided for @inactiveFavorites.
  ///
  /// In en, this message translates to:
  /// **'These deals are no longer active, they\'ll be remove automatically'**
  String get inactiveFavorites;

  /// No description provided for @unfavorite.
  ///
  /// In en, this message translates to:
  /// **'Unfavorite'**
  String get unfavorite;

  /// No description provided for @sureToUnfavorite.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to unfavorite?'**
  String get sureToUnfavorite;

  /// No description provided for @sureUnpublish.
  ///
  /// In en, this message translates to:
  /// **'The deal will be saved in draft, and the status will be updated to To Be Published.'**
  String get sureUnpublish;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// No description provided for @unpublished.
  ///
  /// In en, this message translates to:
  /// **'Unpublished'**
  String get unpublished;

  /// No description provided for @published.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get published;

  /// No description provided for @chooseInterest.
  ///
  /// In en, this message translates to:
  /// **'Choose Interest'**
  String get chooseInterest;

  /// No description provided for @maxInterest.
  ///
  /// In en, this message translates to:
  /// **'You can choose {count} interests at maximum'**
  String maxInterest(Object count);

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @interest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get interest;

  /// No description provided for @keywordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter a keyword'**
  String get keywordEmpty;

  /// No description provided for @post.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get post;

  /// No description provided for @paymentRecord.
  ///
  /// In en, this message translates to:
  /// **'Payment Record'**
  String get paymentRecord;

  /// No description provided for @sellTimeOrder.
  ///
  /// In en, this message translates to:
  /// **'Sell time order'**
  String get sellTimeOrder;

  /// No description provided for @buyTimeOrder.
  ///
  /// In en, this message translates to:
  /// **'Buy time order'**
  String get buyTimeOrder;

  /// No description provided for @jieBAccountPartner.
  ///
  /// In en, this message translates to:
  /// **'Jie-B account: {name}'**
  String jieBAccountPartner(String name);

  /// No description provided for @pay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get pay;

  /// No description provided for @receive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receive;

  /// No description provided for @refund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refund;

  /// No description provided for @deal.
  ///
  /// In en, this message translates to:
  /// **'Deal'**
  String get deal;

  /// No description provided for @reviewPublish.
  ///
  /// In en, this message translates to:
  /// **'The user needs to leave you a review first, or wait 3 to 14 days before publishing it on their personal profile.'**
  String get reviewPublish;

  /// No description provided for @goToReview.
  ///
  /// In en, this message translates to:
  /// **'Review Now'**
  String get goToReview;

  /// No description provided for @reportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Report Submitted'**
  String get reportSubmitted;

  /// No description provided for @reportTip.
  ///
  /// In en, this message translates to:
  /// **'We will follow up on the report as soon as possible. If any more information is needed we will be in touch.'**
  String get reportTip;

  /// No description provided for @cancelTime.
  ///
  /// In en, this message translates to:
  /// **'Cancel Time'**
  String get cancelTime;

  /// No description provided for @failedTime.
  ///
  /// In en, this message translates to:
  /// **'Failed Time'**
  String get failedTime;

  /// No description provided for @dealDeleted.
  ///
  /// In en, this message translates to:
  /// **'This deal is deleted'**
  String get dealDeleted;

  /// No description provided for @publishedDeal.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get publishedDeal;

  /// No description provided for @totalApplication.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {Total: 1 application} other {Total: {count} applications}}'**
  String totalApplication(num count);

  /// No description provided for @buyerInformationShort.
  ///
  /// In en, this message translates to:
  /// **'Buyer info'**
  String get buyerInformationShort;

  /// No description provided for @sellerInformationShort.
  ///
  /// In en, this message translates to:
  /// **'Seller info'**
  String get sellerInformationShort;

  /// No description provided for @paymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment Details'**
  String get paymentDetails;

  /// No description provided for @selectDoer.
  ///
  /// In en, this message translates to:
  /// **'Select seller'**
  String get selectDoer;

  /// No description provided for @createNewTag.
  ///
  /// In en, this message translates to:
  /// **'Create New Tag'**
  String get createNewTag;

  /// No description provided for @maxTags.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {You can select 1 tag at maximum} other {You can select {count} tags at maximum}}'**
  String maxTags(num count);

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @selectedTags.
  ///
  /// In en, this message translates to:
  /// **'Selected Tags'**
  String get selectedTags;

  /// No description provided for @searchTag.
  ///
  /// In en, this message translates to:
  /// **'Search or Create Tag...'**
  String get searchTag;

  /// No description provided for @selectTagOrCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Tags/Categories'**
  String get selectTagOrCategory;

  /// No description provided for @maxTagsException.
  ///
  /// In en, this message translates to:
  /// **'Number of tags selected has reached the maximum.'**
  String get maxTagsException;

  /// No description provided for @tagNoSpecialChar.
  ///
  /// In en, this message translates to:
  /// **'Tag cannot contain any special character or emoji.'**
  String get tagNoSpecialChar;

  /// No description provided for @confirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm Payment'**
  String get confirmPayment;

  /// No description provided for @mysteryBuyerGoToStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get mysteryBuyerGoToStart;

  /// No description provided for @mysteryAwaitPartnerReviewStatus.
  ///
  /// In en, this message translates to:
  /// **'Order completed'**
  String get mysteryAwaitPartnerReviewStatus;

  /// No description provided for @paymentDetails2.
  ///
  /// In en, this message translates to:
  /// **'Payment Details'**
  String get paymentDetails2;

  /// No description provided for @paymentProcess.
  ///
  /// In en, this message translates to:
  /// **'Payment process details'**
  String get paymentProcess;

  /// No description provided for @confirming.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirming;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @dealInactive.
  ///
  /// In en, this message translates to:
  /// **'This deal is inactive or has been deleted.'**
  String get dealInactive;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @newVersionDeal.
  ///
  /// In en, this message translates to:
  /// **'This deal has a newer version'**
  String get newVersionDeal;

  /// No description provided for @dealerEdited.
  ///
  /// In en, this message translates to:
  /// **'The buyer has updated the order details.'**
  String get dealerEdited;

  /// No description provided for @cantEdit.
  ///
  /// In en, this message translates to:
  /// **'Cannot Edit'**
  String get cantEdit;

  /// No description provided for @userApplying.
  ///
  /// In en, this message translates to:
  /// **'There are users applying for this deal.'**
  String get userApplying;

  /// No description provided for @checkNow.
  ///
  /// In en, this message translates to:
  /// **'Check Now'**
  String get checkNow;

  /// No description provided for @turnOnLocation.
  ///
  /// In en, this message translates to:
  /// **'Please enable device\'s location permission'**
  String get turnOnLocation;

  /// No description provided for @loginRegister.
  ///
  /// In en, this message translates to:
  /// **'Login / Register'**
  String get loginRegister;

  /// No description provided for @unregisterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Unregistered phone number will be registered automatically once it is authenticated.'**
  String get unregisterPhoneNumber;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notification;

  /// No description provided for @reviewFirst.
  ///
  /// In en, this message translates to:
  /// **'Please leave the other user a review before viewing'**
  String get reviewFirst;

  /// No description provided for @checkAfterReview.
  ///
  /// In en, this message translates to:
  /// **'After you review the other user, your review of this deal will be published in your personal profile.'**
  String get checkAfterReview;

  /// No description provided for @cannotCancelApply.
  ///
  /// In en, this message translates to:
  /// **'Cannot Cancel Application'**
  String get cannotCancelApply;

  /// No description provided for @selectedAsDoer.
  ///
  /// In en, this message translates to:
  /// **'You have been selected as the seller.'**
  String get selectedAsDoer;

  /// No description provided for @cannotFinishDeal.
  ///
  /// In en, this message translates to:
  /// **'Cannot Finish Deal'**
  String get cannotFinishDeal;

  /// No description provided for @doerCancelled.
  ///
  /// In en, this message translates to:
  /// **'The seller has cancelled the deal.'**
  String get doerCancelled;

  /// No description provided for @entire.
  ///
  /// In en, this message translates to:
  /// **'Entire '**
  String get entire;

  /// No description provided for @overallRating.
  ///
  /// In en, this message translates to:
  /// **'Overall Rating'**
  String get overallRating;

  /// No description provided for @reviewer.
  ///
  /// In en, this message translates to:
  /// **'Reviewer'**
  String get reviewer;

  /// No description provided for @notSelectedTip.
  ///
  /// In en, this message translates to:
  /// **'Deal is in progress. You are currently a pending candidate and you can cancel your application during this period.'**
  String get notSelectedTip;

  /// No description provided for @waitingCandidate.
  ///
  /// In en, this message translates to:
  /// **'Waiting Candidate...'**
  String get waitingCandidate;

  /// No description provided for @dealIsClosed.
  ///
  /// In en, this message translates to:
  /// **'The deal is closed.'**
  String get dealIsClosed;

  /// No description provided for @noPassword.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t set the password.'**
  String get noPassword;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark All As Read'**
  String get markAllAsRead;

  /// No description provided for @passwordRule.
  ///
  /// In en, this message translates to:
  /// **'Password must contains both alphabets and number'**
  String get passwordRule;

  /// No description provided for @pwdTip.
  ///
  /// In en, this message translates to:
  /// **'6-16 charatcers, must contains both alphabets and number'**
  String get pwdTip;

  /// No description provided for @serviceFee.
  ///
  /// In en, this message translates to:
  /// **'Service Fee'**
  String get serviceFee;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @refundTip.
  ///
  /// In en, this message translates to:
  /// **'The refund will be transferred to your payment account within 2 to 5 business days.'**
  String get refundTip;

  /// No description provided for @refundAmount.
  ///
  /// In en, this message translates to:
  /// **'Refund Amount'**
  String get refundAmount;

  /// No description provided for @refundId.
  ///
  /// In en, this message translates to:
  /// **'Refund ID'**
  String get refundId;

  /// No description provided for @cannotCancel.
  ///
  /// In en, this message translates to:
  /// **'Cannot cancel deal'**
  String get cannotCancel;

  /// No description provided for @doerFinished.
  ///
  /// In en, this message translates to:
  /// **'Seller has finished'**
  String get doerFinished;

  /// No description provided for @dealerConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Buyer has confirmed'**
  String get dealerConfirmed;

  /// No description provided for @partnerCancelled.
  ///
  /// In en, this message translates to:
  /// **'Your partner has cancelled the deal'**
  String get partnerCancelled;

  /// No description provided for @cannotRemind.
  ///
  /// In en, this message translates to:
  /// **'Cannot Remind'**
  String get cannotRemind;

  /// No description provided for @dealerNotComplete.
  ///
  /// In en, this message translates to:
  /// **'Buyer has complained not completed'**
  String get dealerNotComplete;

  /// No description provided for @goToReply.
  ///
  /// In en, this message translates to:
  /// **'Reply now'**
  String get goToReply;

  /// No description provided for @phoneAuth.
  ///
  /// In en, this message translates to:
  /// **'Phone Number Authentication'**
  String get phoneAuth;

  /// No description provided for @pwdAuth.
  ///
  /// In en, this message translates to:
  /// **'Password Authentication'**
  String get pwdAuth;

  /// No description provided for @noReview.
  ///
  /// In en, this message translates to:
  /// **'No Review Yet'**
  String get noReview;

  /// No description provided for @orderNotReviewedYet.
  ///
  /// In en, this message translates to:
  /// **'This order has not been reviewed yet'**
  String get orderNotReviewedYet;

  /// No description provided for @cancelSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sucessfully cancelled deal'**
  String get cancelSuccess;

  /// No description provided for @contPublishOrClose.
  ///
  /// In en, this message translates to:
  /// **'Please select to continue publishing or close the deal'**
  String get contPublishOrClose;

  /// No description provided for @contPublish.
  ///
  /// In en, this message translates to:
  /// **'Continue Publishing'**
  String get contPublish;

  /// No description provided for @cannotNotComplete.
  ///
  /// In en, this message translates to:
  /// **'Cannot propose not complete'**
  String get cannotNotComplete;

  /// No description provided for @proposedReasons2.
  ///
  /// In en, this message translates to:
  /// **'Proposed Reasons'**
  String get proposedReasons2;

  /// No description provided for @responseLimit.
  ///
  /// In en, this message translates to:
  /// **'The response cannot be shorter than 10 characters.'**
  String get responseLimit;

  /// No description provided for @disputeReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Please describe in detail (this may be used as jury evidence if enabled)'**
  String get disputeReplyHint;

  /// No description provided for @rejectNotCompleteConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Confirm that you reject and the submitted information is correct.'**
  String get rejectNotCompleteConfirmMsg;

  /// No description provided for @commentLimit.
  ///
  /// In en, this message translates to:
  /// **'The comment cannot be shorter than 10 characters.'**
  String get commentLimit;

  /// No description provided for @respondNow.
  ///
  /// In en, this message translates to:
  /// **'Please respond now'**
  String get respondNow;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String timeLeft(Object time);

  /// No description provided for @proposer.
  ///
  /// In en, this message translates to:
  /// **'Proposer'**
  String get proposer;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @partner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get partner;

  /// No description provided for @goToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go To Settings'**
  String get goToSettings;

  /// No description provided for @cancelledPartner.
  ///
  /// In en, this message translates to:
  /// **'Cancelled Partner'**
  String get cancelledPartner;

  /// No description provided for @gotCancelled.
  ///
  /// In en, this message translates to:
  /// **'Got Cancelled'**
  String get gotCancelled;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order Cancelled'**
  String get orderCancelled;

  /// No description provided for @proposeCancellation.
  ///
  /// In en, this message translates to:
  /// **'Proposed Cancellation'**
  String get proposeCancellation;

  /// No description provided for @completedDeal2.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedDeal2;

  /// No description provided for @cancelDeal2.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelDeal2;

  /// No description provided for @failedDeal2.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failedDeal2;

  /// No description provided for @confirmSubmit.
  ///
  /// In en, this message translates to:
  /// **'Confirm submission'**
  String get confirmSubmit;

  /// No description provided for @requestCsTip.
  ///
  /// In en, this message translates to:
  /// **'Request customer service to review the dispute on this deal. Please note that customer service will contact you during the process.'**
  String get requestCsTip;

  /// No description provided for @customerService.
  ///
  /// In en, this message translates to:
  /// **'Customer Service'**
  String get customerService;

  /// No description provided for @csProcessing.
  ///
  /// In en, this message translates to:
  /// **'Customer service is reviewing the dispute for this deal.'**
  String get csProcessing;

  /// No description provided for @csProcessingTip.
  ///
  /// In en, this message translates to:
  /// **'During this period, it is recommended that both parties negotiate and reach an agreement to reduce costs and time for both parties.'**
  String get csProcessingTip;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @noDetail.
  ///
  /// In en, this message translates to:
  /// **'No Detail'**
  String get noDetail;

  /// No description provided for @acceptResponse.
  ///
  /// In en, this message translates to:
  /// **'Accept Response'**
  String get acceptResponse;

  /// No description provided for @searchArea.
  ///
  /// In en, this message translates to:
  /// **'Search Location...'**
  String get searchArea;

  /// No description provided for @popularArea.
  ///
  /// In en, this message translates to:
  /// **'Popular Locations'**
  String get popularArea;

  /// No description provided for @currentSelection.
  ///
  /// In en, this message translates to:
  /// **'Current Selection'**
  String get currentSelection;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get useCurrentLocation;

  /// No description provided for @outOfCountry.
  ///
  /// In en, this message translates to:
  /// **'You are currently not in {country}.'**
  String outOfCountry(Object country);

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get balance;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @topUp.
  ///
  /// In en, this message translates to:
  /// **'Top Up'**
  String get topUp;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @contactCs2.
  ///
  /// In en, this message translates to:
  /// **'Customer Support'**
  String get contactCs2;

  /// No description provided for @underReview.
  ///
  /// In en, this message translates to:
  /// **'This deal is currently under review.'**
  String get underReview;

  /// No description provided for @inactiveUser.
  ///
  /// In en, this message translates to:
  /// **'Your account is inactive as it is not verified.'**
  String get inactiveUser;

  /// No description provided for @cannotApply2.
  ///
  /// In en, this message translates to:
  /// **'Cannot Apply'**
  String get cannotApply2;

  /// No description provided for @cannotCreate.
  ///
  /// In en, this message translates to:
  /// **'Cannot create order'**
  String get cannotCreate;

  /// No description provided for @cannotPublish.
  ///
  /// In en, this message translates to:
  /// **'Cannot Publish'**
  String get cannotPublish;

  /// No description provided for @all2.
  ///
  /// In en, this message translates to:
  /// **'All of '**
  String get all2;

  /// No description provided for @popularTags.
  ///
  /// In en, this message translates to:
  /// **'Popular Tags'**
  String get popularTags;

  /// No description provided for @searchTabSpeed.
  ///
  /// In en, this message translates to:
  /// **'Ace zone'**
  String get searchTabSpeed;

  /// No description provided for @instantCash.
  ///
  /// In en, this message translates to:
  /// **'Instant cash-out'**
  String get instantCash;

  /// No description provided for @homeFeatureInstantCashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quick tasks, fast response'**
  String get homeFeatureInstantCashSubtitle;

  /// No description provided for @homeFeatureAceZoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Ace zone'**
  String get homeFeatureAceZoneTitle;

  /// No description provided for @homeFeatureAceZoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Premium service, priority exposure'**
  String get homeFeatureAceZoneSubtitle;

  /// No description provided for @instantCashDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Instant cash-out orders'**
  String get instantCashDialogTitle;

  /// No description provided for @instantCashDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'No meetups or bookings required—work anytime, anywhere, get paid right away, and cash out with ease.'**
  String get instantCashDialogDescription;

  /// No description provided for @instantCashDialogInstruction.
  ///
  /// In en, this message translates to:
  /// **'If you are posting this type of order, please turn on Instant cash-out.'**
  String get instantCashDialogInstruction;

  /// No description provided for @instantCashDialogExamplesLabel.
  ///
  /// In en, this message translates to:
  /// **'Order examples'**
  String get instantCashDialogExamplesLabel;

  /// No description provided for @instantCashDialogExamples.
  ///
  /// In en, this message translates to:
  /// **'Casual phone chats\nUmbrella pickup in the rain\nNearby urgent small deliveries\nShort-term nearby item watch\nStreet-side quick helping hand\nNearby queue holding\nOn-the-way snack or drink runs\nOn-site quick errands help\nShort nearby rides\nRemote info lookup\nListening and emotional support\nOnline encouragement and company'**
  String get instantCashDialogExamples;

  /// No description provided for @buyTime.
  ///
  /// In en, this message translates to:
  /// **'I want to buy others\' time'**
  String get buyTime;

  /// No description provided for @sellMystery.
  ///
  /// In en, this message translates to:
  /// **'I want to sell my own time'**
  String get sellMystery;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @person.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get person;

  /// No description provided for @enterPrise.
  ///
  /// In en, this message translates to:
  /// **'EnterPrise'**
  String get enterPrise;

  /// No description provided for @welfare.
  ///
  /// In en, this message translates to:
  /// **'Public Welfare'**
  String get welfare;

  /// No description provided for @profileMineTabTimeSeller.
  ///
  /// In en, this message translates to:
  /// **'Time Seller'**
  String get profileMineTabTimeSeller;

  /// No description provided for @profileMineTabTimeBuyer.
  ///
  /// In en, this message translates to:
  /// **'Time Buyer'**
  String get profileMineTabTimeBuyer;

  /// No description provided for @profileMineCardActiveOrders.
  ///
  /// In en, this message translates to:
  /// **'My active orders'**
  String get profileMineCardActiveOrders;

  /// No description provided for @profileMineCardPassiveOrders.
  ///
  /// In en, this message translates to:
  /// **'My Passive Orders'**
  String get profileMineCardPassiveOrders;

  /// No description provided for @profileMineCardPostedTasks.
  ///
  /// In en, this message translates to:
  /// **'My Posted Tasks'**
  String get profileMineCardPostedTasks;

  /// No description provided for @profileMineCardInvitedExperts.
  ///
  /// In en, this message translates to:
  /// **'My Invited Experts'**
  String get profileMineCardInvitedExperts;

  /// No description provided for @partnerTaPassiveOrders.
  ///
  /// In en, this message translates to:
  /// **'TA\'s passive orders'**
  String get partnerTaPassiveOrders;

  /// No description provided for @partnerTaPostedTasks.
  ///
  /// In en, this message translates to:
  /// **'TA\'s active orders'**
  String get partnerTaPostedTasks;

  /// No description provided for @hourlyWage.
  ///
  /// In en, this message translates to:
  /// **'Hourly Wage'**
  String get hourlyWage;

  /// No description provided for @miniDuration.
  ///
  /// In en, this message translates to:
  /// **'Minimum Duration'**
  String get miniDuration;

  /// No description provided for @maxPeople.
  ///
  /// In en, this message translates to:
  /// **'Number of participants'**
  String get maxPeople;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit2.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit2;

  /// No description provided for @buyMystery.
  ///
  /// In en, this message translates to:
  /// **'Buy Mystery'**
  String get buyMystery;

  /// No description provided for @mysteryArchived.
  ///
  /// In en, this message translates to:
  /// **'Mystery Archived'**
  String get mysteryArchived;

  /// No description provided for @noLimit.
  ///
  /// In en, this message translates to:
  /// **'No Limit'**
  String get noLimit;

  /// No description provided for @terminationAccount.
  ///
  /// In en, this message translates to:
  /// **'Permanently cancel your account'**
  String get terminationAccount;

  /// No description provided for @terminationCurrent.
  ///
  /// In en, this message translates to:
  /// **'Cancel your current account'**
  String get terminationCurrent;

  /// No description provided for @readAndAgree.
  ///
  /// In en, this message translates to:
  /// **'Read And Agree'**
  String get readAndAgree;

  /// No description provided for @terminationNotice.
  ///
  /// In en, this message translates to:
  /// **'Instructions for canceling or not JBJ accounts'**
  String get terminationNotice;

  /// No description provided for @terminationNotice2.
  ///
  /// In en, this message translates to:
  /// **'If you cancel your account, please read and agree to the following cancellation instructions'**
  String get terminationNotice2;

  /// No description provided for @terminationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel the account linked to the mobile phone number {phone} that you can\'t connect to the number.。'**
  String terminationConfirm(String phone);

  /// No description provided for @terminationTip.
  ///
  /// In en, this message translates to:
  /// **'Logging out of your account will clear all information and data\nPlease enter your password to confirm the logout'**
  String get terminationTip;

  /// No description provided for @terminationTip2.
  ///
  /// In en, this message translates to:
  /// **'Please enter your login password to confirm'**
  String get terminationTip2;

  /// No description provided for @termination.
  ///
  /// In en, this message translates to:
  /// **'termination'**
  String get termination;

  /// No description provided for @accountInfo.
  ///
  /// In en, this message translates to:
  /// **'Account information and management'**
  String get accountInfo;

  /// No description provided for @terminationTip3.
  ///
  /// In en, this message translates to:
  /// **'After the operation, the account information cannot be recovered, so please proceed with caution'**
  String get terminationTip3;

  /// No description provided for @registerUser.
  ///
  /// In en, this message translates to:
  /// **'Register User'**
  String get registerUser;

  /// No description provided for @viewUserPlanDetails.
  ///
  /// In en, this message translates to:
  /// **'>>> View plan comparison • Pick wrong, regret for life! <<<'**
  String get viewUserPlanDetails;

  /// No description provided for @planPricePerYearSuffix.
  ///
  /// In en, this message translates to:
  /// **' /yr'**
  String get planPricePerYearSuffix;

  /// No description provided for @normalPlan.
  ///
  /// In en, this message translates to:
  /// **'Normal Plan'**
  String get normalPlan;

  /// No description provided for @vipPlan.
  ///
  /// In en, this message translates to:
  /// **'Vip Plan'**
  String get vipPlan;

  /// No description provided for @introducerPhone.
  ///
  /// In en, this message translates to:
  /// **'Introducer Phone(Optional)'**
  String get introducerPhone;

  /// No description provided for @selectPayment.
  ///
  /// In en, this message translates to:
  /// **'Select Payment'**
  String get selectPayment;

  /// No description provided for @goToPay.
  ///
  /// In en, this message translates to:
  /// **'Go To Pay'**
  String get goToPay;

  /// No description provided for @tabled.
  ///
  /// In en, this message translates to:
  /// **'Tabled'**
  String get tabled;

  /// No description provided for @limitTime.
  ///
  /// In en, this message translates to:
  /// **'Available for a limited time'**
  String get limitTime;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get paymentFailed;

  /// No description provided for @paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment Success'**
  String get paymentSuccess;

  /// No description provided for @paymentSuccessTip.
  ///
  /// In en, this message translates to:
  /// **'Payment successful! You are automatically logged in'**
  String get paymentSuccessTip;

  /// No description provided for @loadPaymentError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load payment method'**
  String get loadPaymentError;

  /// No description provided for @jumpPaymentPage.
  ///
  /// In en, this message translates to:
  /// **'Jumping to the payment page...'**
  String get jumpPaymentPage;

  /// No description provided for @paymentCancel.
  ///
  /// In en, this message translates to:
  /// **'The payment has been canceled'**
  String get paymentCancel;

  /// No description provided for @createOrderError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create a payment order, please try again later'**
  String get createOrderError;

  /// No description provided for @syncingPayment.
  ///
  /// In en, this message translates to:
  /// **'Syncing payment results...'**
  String get syncingPayment;

  /// No description provided for @paymentProcessed.
  ///
  /// In en, this message translates to:
  /// **'While the payment is being processed, please check the account status later'**
  String get paymentProcessed;

  /// No description provided for @cantPostTip.
  ///
  /// In en, this message translates to:
  /// **'Star exclusive release is now open! Go and pick up star orders now, and the platform will be open to all users after it is officially launched.'**
  String get cantPostTip;

  /// No description provided for @cantApplyTip.
  ///
  /// In en, this message translates to:
  /// **'Your account application is restricted, please contact the platform\'s customer service for information.'**
  String get cantApplyTip;

  /// No description provided for @cantPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Publishing is not supported at this time'**
  String get cantPostTitle;

  /// No description provided for @cantApplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Applying is not supported at this time'**
  String get cantApplyTitle;

  /// No description provided for @postTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Post compliance tips'**
  String get postTipTitle;

  /// No description provided for @postTip.
  ///
  /// In en, this message translates to:
  /// **'According to the provisions of the National E-Commerce Law, this platform only supports individual users to carry out the following activities:\n\n· Selling self-produced agricultural and sideline products or cottage industry products\n· Provide unlicensed personal convenient services (such as repairs, housekeeping, etc.)\n· Make sporadic small transactions.\n\nPlease confirm that the content you are about to publish is strictly within the above personal behavior. '**
  String get postTip;

  /// No description provided for @postTipConfirm.
  ///
  /// In en, this message translates to:
  /// **'I confirm and promise that I am a service provider, and the content of this release meets the personal exemption conditions stipulated by the above laws, the information is true, and I am willing to bear all legal responsibilities arising therefrom.'**
  String get postTipConfirm;

  /// No description provided for @goToPost.
  ///
  /// In en, this message translates to:
  /// **'Go to post'**
  String get goToPost;

  /// No description provided for @completeOrder.
  ///
  /// In en, this message translates to:
  /// **'Complete Order'**
  String get completeOrder;

  /// No description provided for @confirmFailedOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order Failure'**
  String get confirmFailedOrder;

  /// No description provided for @minimumTotal.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get minimumTotal;

  /// No description provided for @mysteryHourlyWage.
  ///
  /// In en, this message translates to:
  /// **'service hourly wage'**
  String get mysteryHourlyWage;

  /// No description provided for @hourUnit.
  ///
  /// In en, this message translates to:
  /// **'{hour}hours'**
  String hourUnit(int hour);

  /// No description provided for @personUnit.
  ///
  /// In en, this message translates to:
  /// **'{person}Persons'**
  String personUnit(int person);

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit an application'**
  String get submitApplication;

  /// No description provided for @cantLess.
  ///
  /// In en, this message translates to:
  /// **'Minimum {amount}'**
  String cantLess(String amount);

  /// No description provided for @participants.
  ///
  /// In en, this message translates to:
  /// **'participants'**
  String get participants;

  /// No description provided for @pendingPayment.
  ///
  /// In en, this message translates to:
  /// **'Pending Payment'**
  String get pendingPayment;

  /// No description provided for @cvCenter.
  ///
  /// In en, this message translates to:
  /// **'Invite Center'**
  String get cvCenter;

  /// No description provided for @inviteReward.
  ///
  /// In en, this message translates to:
  /// **'Invite Rewards'**
  String get inviteReward;

  /// No description provided for @buyTime2.
  ///
  /// In en, this message translates to:
  /// **'Buy Time'**
  String get buyTime2;

  /// No description provided for @takeTime.
  ///
  /// In en, this message translates to:
  /// **'Sell Time'**
  String get takeTime;

  /// No description provided for @buyService.
  ///
  /// In en, this message translates to:
  /// **'Buy service'**
  String get buyService;

  /// No description provided for @giveMystery.
  ///
  /// In en, this message translates to:
  /// **'Sell-time mystery box (limit: one)'**
  String get giveMystery;

  /// No description provided for @establishMystery.
  ///
  /// In en, this message translates to:
  /// **'Sell time blind box'**
  String get establishMystery;

  /// No description provided for @mystery.
  ///
  /// In en, this message translates to:
  /// **'Mystery'**
  String get mystery;

  /// No description provided for @findNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Find New Version'**
  String get findNewVersion;

  /// No description provided for @newVersionTip.
  ///
  /// In en, this message translates to:
  /// **'The latest version {version} is available，please update to get the latest features and fixes.'**
  String newVersionTip(String version);

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'later'**
  String get later;

  /// No description provided for @updating.
  ///
  /// In en, this message translates to:
  /// **'updating'**
  String get updating;

  /// No description provided for @mysteryTitleTip.
  ///
  /// In en, this message translates to:
  /// **'Self-introduction (10-100)'**
  String get mysteryTitleTip;

  /// No description provided for @serviceTitleTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title (5-30)'**
  String get serviceTitleTip;

  /// No description provided for @minPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get minPrice;

  /// No description provided for @minPriceTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter the price'**
  String get minPriceTip;

  /// No description provided for @titleEmptyTip.
  ///
  /// In en, this message translates to:
  /// **'The title cannot be empty'**
  String get titleEmptyTip;

  /// No description provided for @defaultUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited by default'**
  String get defaultUnlimited;

  /// No description provided for @hour.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get hour;

  /// No description provided for @editService.
  ///
  /// In en, this message translates to:
  /// **'Edit Service'**
  String get editService;

  /// No description provided for @titleMaxTip.
  ///
  /// In en, this message translates to:
  /// **'The title cannot exceed {count} characters'**
  String titleMaxTip(Object count);

  /// No description provided for @titleMinTip.
  ///
  /// In en, this message translates to:
  /// **'The title cannot be less than {count} characters'**
  String titleMinTip(Object count);

  /// No description provided for @photoWithNumber.
  ///
  /// In en, this message translates to:
  /// **'Photos (up to {count})'**
  String photoWithNumber(Object count);

  /// No description provided for @editMystery.
  ///
  /// In en, this message translates to:
  /// **'Edit Mystery'**
  String get editMystery;

  /// No description provided for @reward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get reward;

  /// No description provided for @quote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get quote;

  /// No description provided for @purchaseItems.
  ///
  /// In en, this message translates to:
  /// **'Purchase orders'**
  String get purchaseItems;

  /// No description provided for @purchaseAmount.
  ///
  /// In en, this message translates to:
  /// **'Purchase Amount'**
  String get purchaseAmount;

  /// No description provided for @purchaseDuration.
  ///
  /// In en, this message translates to:
  /// **'Purchase duration'**
  String get purchaseDuration;

  /// No description provided for @executionForm.
  ///
  /// In en, this message translates to:
  /// **'Execution form'**
  String get executionForm;

  /// No description provided for @executionContent.
  ///
  /// In en, this message translates to:
  /// **'Execution Content'**
  String get executionContent;

  /// No description provided for @executionContentTip.
  ///
  /// In en, this message translates to:
  /// **'Please briefly describe your needs'**
  String get executionContentTip;

  /// No description provided for @chosePartner.
  ///
  /// In en, this message translates to:
  /// **'Chose Partner'**
  String get chosePartner;

  /// No description provided for @acceptCooperation.
  ///
  /// In en, this message translates to:
  /// **'Accept cooperation'**
  String get acceptCooperation;

  /// No description provided for @confirmCooperation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Cooperation'**
  String get confirmCooperation;

  /// No description provided for @toBePaidPrepay.
  ///
  /// In en, this message translates to:
  /// **'Awaiting buyer prepayment'**
  String get toBePaidPrepay;

  /// No description provided for @waitBuyerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Awaiting buyer confirmation'**
  String get waitBuyerConfirm;

  /// No description provided for @form.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get form;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get orderNumber;

  /// No description provided for @serviceDuration.
  ///
  /// In en, this message translates to:
  /// **'Service Duration'**
  String get serviceDuration;

  /// No description provided for @serviceForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get serviceForm;

  /// No description provided for @requireTip.
  ///
  /// In en, this message translates to:
  /// **'Special Requirements (Optional)'**
  String get requireTip;

  /// No description provided for @servicePeoples.
  ///
  /// In en, this message translates to:
  /// **'Number of people served'**
  String get servicePeoples;

  /// No description provided for @noLimit2.
  ///
  /// In en, this message translates to:
  /// **'No Limited'**
  String get noLimit2;

  /// No description provided for @require.
  ///
  /// In en, this message translates to:
  /// **'Requirement'**
  String get require;

  /// No description provided for @noLimit1.
  ///
  /// In en, this message translates to:
  /// **'No limit on the number of people'**
  String get noLimit1;

  /// No description provided for @peopleCap.
  ///
  /// In en, this message translates to:
  /// **'{count} people cap'**
  String peopleCap(Object count);

  /// No description provided for @itemHourlyWage.
  ///
  /// In en, this message translates to:
  /// **'Order hourly rate'**
  String get itemHourlyWage;

  /// No description provided for @baseInfo.
  ///
  /// In en, this message translates to:
  /// **'Base Info'**
  String get baseInfo;

  /// No description provided for @peopleTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter the number of people'**
  String get peopleTip;

  /// No description provided for @durationTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter the duration'**
  String get durationTip;

  /// No description provided for @applyContentTip.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the application content'**
  String get applyContentTip;

  /// No description provided for @amountTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter the amount'**
  String get amountTip;

  /// No description provided for @minDurationTip.
  ///
  /// In en, this message translates to:
  /// **'At least {duration} hours'**
  String minDurationTip(Object duration);

  /// No description provided for @requireHint.
  ///
  /// In en, this message translates to:
  /// **'Please note if there are special times or conditions...'**
  String get requireHint;

  /// No description provided for @amountCantLess.
  ///
  /// In en, this message translates to:
  /// **'The amount cannot be less than {amountStr}'**
  String amountCantLess(Object amountStr);

  /// No description provided for @formatError.
  ///
  /// In en, this message translates to:
  /// **'Format Error'**
  String get formatError;

  /// No description provided for @maxRequireTip.
  ///
  /// In en, this message translates to:
  /// **'Special requirements should not exceed {count} words'**
  String maxRequireTip(Object count);

  /// No description provided for @minApplyTip.
  ///
  /// In en, this message translates to:
  /// **'Too little, please enter at least {count} words'**
  String minApplyTip(Object count);

  /// No description provided for @maxApplyTip.
  ///
  /// In en, this message translates to:
  /// **'Too much content, enter {count} words at most'**
  String maxApplyTip(Object count);

  /// No description provided for @minParticipantsTip.
  ///
  /// In en, this message translates to:
  /// **'At least {count} people participated'**
  String minParticipantsTip(Object count);

  /// No description provided for @maxParticipantsTip.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} people participated'**
  String maxParticipantsTip(Object count);

  /// No description provided for @limitParticipantsHelper.
  ///
  /// In en, this message translates to:
  /// **'Limit: 1-{count} people'**
  String limitParticipantsHelper(Object count);

  /// No description provided for @limitDurationHelper.
  ///
  /// In en, this message translates to:
  /// **'minimum {count} hours'**
  String limitDurationHelper(Object count);

  /// No description provided for @priceDesc.
  ///
  /// In en, this message translates to:
  /// **'Price (high to low)'**
  String get priceDesc;

  /// No description provided for @priceAsc.
  ///
  /// In en, this message translates to:
  /// **'Price (low to high)'**
  String get priceAsc;

  /// No description provided for @durationDesc.
  ///
  /// In en, this message translates to:
  /// **'Duration (high to low)'**
  String get durationDesc;

  /// No description provided for @durationAsc.
  ///
  /// In en, this message translates to:
  /// **'Duration (low to high)'**
  String get durationAsc;

  /// No description provided for @noApplicants.
  ///
  /// In en, this message translates to:
  /// **'No Applicants'**
  String get noApplicants;

  /// No description provided for @confirmAccept.
  ///
  /// In en, this message translates to:
  /// **'Confirm Accept'**
  String get confirmAccept;

  /// No description provided for @playExplain.
  ///
  /// In en, this message translates to:
  /// **'Play Explain'**
  String get playExplain;

  /// No description provided for @mysteryTran.
  ///
  /// In en, this message translates to:
  /// **'Passive order'**
  String get mysteryTran;

  /// No description provided for @dealTran.
  ///
  /// In en, this message translates to:
  /// **'Task order'**
  String get dealTran;

  /// No description provided for @membershipReg.
  ///
  /// In en, this message translates to:
  /// **'Membership registration'**
  String get membershipReg;

  /// No description provided for @cvBizJuryReward.
  ///
  /// In en, this message translates to:
  /// **'Jury reward'**
  String get cvBizJuryReward;

  /// No description provided for @postSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post Success'**
  String get postSuccess;

  /// No description provided for @postFailed.
  ///
  /// In en, this message translates to:
  /// **'Post Failed'**
  String get postFailed;

  /// No description provided for @saveSuccess.
  ///
  /// In en, this message translates to:
  /// **'save Success'**
  String get saveSuccess;

  /// No description provided for @canceledApply.
  ///
  /// In en, this message translates to:
  /// **'You have canceled your application'**
  String get canceledApply;

  /// No description provided for @payFailedTip.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmation failed, please contact customer service'**
  String get payFailedTip;

  /// No description provided for @acceptCompleteTip.
  ///
  /// In en, this message translates to:
  /// **'The other party has accepted order completion.'**
  String get acceptCompleteTip;

  /// No description provided for @changeToPending.
  ///
  /// In en, this message translates to:
  /// **'The task status has changed to Pending Evaluation'**
  String get changeToPending;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @applySuccessTip.
  ///
  /// In en, this message translates to:
  /// **'Application submitted successfully! Waiting for review'**
  String get applySuccessTip;

  /// No description provided for @applyFailedTip.
  ///
  /// In en, this message translates to:
  /// **'Application failed! Unknown error'**
  String get applyFailedTip;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Load Failed'**
  String get loadFailed;

  /// No description provided for @withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get withdrawal;

  /// No description provided for @completedOrder.
  ///
  /// In en, this message translates to:
  /// **'Order Finished'**
  String get completedOrder;

  /// No description provided for @reviewAccount.
  ///
  /// In en, this message translates to:
  /// **'Review Account'**
  String get reviewAccount;

  /// No description provided for @accountBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account blocked'**
  String get accountBlockedTitle;

  /// No description provided for @accountBlockedMainLine.
  ///
  /// In en, this message translates to:
  /// **'Your account has been blocked.'**
  String get accountBlockedMainLine;

  /// No description provided for @accountBlockedDetailPrefix.
  ///
  /// In en, this message translates to:
  /// **'Details: '**
  String get accountBlockedDetailPrefix;

  /// No description provided for @accountBannedTip.
  ///
  /// In en, this message translates to:
  /// **'Your account has been blocked, details below. If you have any questions, please contact customer service. '**
  String get accountBannedTip;

  /// No description provided for @accountBannedTip2.
  ///
  /// In en, this message translates to:
  /// **'Your account has been disabled, details are as follows:'**
  String get accountBannedTip2;

  /// No description provided for @known.
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get known;

  /// No description provided for @cancellationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successful cancellation'**
  String get cancellationSuccess;

  /// No description provided for @deleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete order'**
  String get deleteItem;

  /// No description provided for @sureDeleteItem.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this order? This action cannot be reversed.'**
  String get sureDeleteItem;

  /// No description provided for @dealerNoRespondTip2.
  ///
  /// In en, this message translates to:
  /// **'If you do not respond after the timeout, the system will automatically confirm the completion of the order.'**
  String get dealerNoRespondTip2;

  /// No description provided for @doerNoRespondTip2.
  ///
  /// In en, this message translates to:
  /// **'If you do not respond after the timeout, the system will automatically confirm that the order failed.'**
  String get doerNoRespondTip2;

  /// No description provided for @dealerWaitingRespondTip2.
  ///
  /// In en, this message translates to:
  /// **'Please wait patiently for the seller to respond; if the seller does not respond after the timeout, the system will automatically confirm the order failure.'**
  String get dealerWaitingRespondTip2;

  /// No description provided for @doerWaitingRespondTip2.
  ///
  /// In en, this message translates to:
  /// **'Please wait patiently for the buyer to respond, if the buyer does not respond after the timeout, the system will automatically confirm the order completion.'**
  String get doerWaitingRespondTip2;

  /// No description provided for @doerAgreeNotCompleteTip2.
  ///
  /// In en, this message translates to:
  /// **'Acceptance means the order is not completed and therefore no order fee will be charged'**
  String get doerAgreeNotCompleteTip2;

  /// No description provided for @dealerAgreeNotCompleteTip2.
  ///
  /// In en, this message translates to:
  /// **'Accept confirms the order completion on your behalf'**
  String get dealerAgreeNotCompleteTip2;

  /// No description provided for @emptyChatTip.
  ///
  /// In en, this message translates to:
  /// **'No chat history yet, go say hello'**
  String get emptyChatTip;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @timeTran.
  ///
  /// In en, this message translates to:
  /// **'Time Transaction'**
  String get timeTran;

  /// No description provided for @returnIdleGoods.
  ///
  /// In en, this message translates to:
  /// **'Back to Idle Goods'**
  String get returnIdleGoods;

  /// No description provided for @playMystery.
  ///
  /// In en, this message translates to:
  /// **'Play Mystery'**
  String get playMystery;

  /// No description provided for @publishDealZoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get publishDealZoneLabel;

  /// No description provided for @searchDealCategoryFilter.
  ///
  /// In en, this message translates to:
  /// **'Zone filter'**
  String get searchDealCategoryFilter;

  /// No description provided for @searchType.
  ///
  /// In en, this message translates to:
  /// **'Search Type'**
  String get searchType;

  /// No description provided for @searchTypeAcceptTime.
  ///
  /// In en, this message translates to:
  /// **'Accept tasks'**
  String get searchTypeAcceptTime;

  /// No description provided for @searchTypeBuyTime.
  ///
  /// In en, this message translates to:
  /// **'Buy time'**
  String get searchTypeBuyTime;

  /// No description provided for @failedOrder.
  ///
  /// In en, this message translates to:
  /// **'Failed Order'**
  String get failedOrder;

  /// No description provided for @acceptNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'The other party has accepted but not completed'**
  String get acceptNotCompleted;

  /// No description provided for @changedToFailed.
  ///
  /// In en, this message translates to:
  /// **'The task status has changed to Task Failed'**
  String get changedToFailed;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Select from Album'**
  String get gallery;

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The size of the image cannot exceed {size}MB'**
  String fileTooLarge(Object size);

  /// No description provided for @searchDealTip.
  ///
  /// In en, this message translates to:
  /// **'Search for deal sheets'**
  String get searchDealTip;

  /// No description provided for @sureUnpublish2.
  ///
  /// In en, this message translates to:
  /// **'If there is an applicant, all will be invalid'**
  String get sureUnpublish2;

  /// No description provided for @fromHour.
  ///
  /// In en, this message translates to:
  /// **'From {count} Hour'**
  String fromHour(Object count);

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'send Message'**
  String get sendMessage;

  /// No description provided for @orderNotification.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get orderNotification;

  /// No description provided for @chatMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chatMessage;

  /// No description provided for @systemNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get systemNotification;

  /// No description provided for @mysteryPostTip.
  ///
  /// In en, this message translates to:
  /// **'Each user may publish only one blind box—write a clear self-introduction. For multiple orders or selling your time, go to [I want to sell my time] to create a passive order.'**
  String get mysteryPostTip;

  /// No description provided for @mysteryApplyPrivacyBanner.
  ///
  /// In en, this message translates to:
  /// **'After you submit, your details stay private until the seller accepts the order and you confirm the start—only then can the seller see the blind box task.'**
  String get mysteryApplyPrivacyBanner;

  /// No description provided for @submitMysteryTask.
  ///
  /// In en, this message translates to:
  /// **'Submit blind box task'**
  String get submitMysteryTask;

  /// No description provided for @mysteryDetailPrivacyBanner.
  ///
  /// In en, this message translates to:
  /// **'Mystery task details stay private until the seller accepts the order and you confirm the start—only then can the seller view the content.'**
  String get mysteryDetailPrivacyBanner;

  /// No description provided for @mysterySelectPartnerPrivacyBanner.
  ///
  /// In en, this message translates to:
  /// **'Blind box task details stay private until you accept the order and the buyer confirms the start—only then can you view the content.'**
  String get mysterySelectPartnerPrivacyBanner;

  /// No description provided for @mysteryPublisherPassiveCardPrivacyBanner.
  ///
  /// In en, this message translates to:
  /// **'Blind box task details stay confidential until the buyer confirms the start—then you can view them.'**
  String get mysteryPublisherPassiveCardPrivacyBanner;

  /// No description provided for @favoriteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Favorite Success'**
  String get favoriteSuccess;

  /// No description provided for @favoriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Favorite Failed'**
  String get favoriteFailed;

  /// No description provided for @unFavoriteSuccess.
  ///
  /// In en, this message translates to:
  /// **'unFavorite Success'**
  String get unFavoriteSuccess;

  /// No description provided for @unFavoriteFailed.
  ///
  /// In en, this message translates to:
  /// **'unFavorite Failed'**
  String get unFavoriteFailed;

  /// No description provided for @hadAccept.
  ///
  /// In en, this message translates to:
  /// **'You had accept'**
  String get hadAccept;

  /// No description provided for @sureCancelApply2.
  ///
  /// In en, this message translates to:
  /// **'Sure Cancel Apply?'**
  String get sureCancelApply2;

  /// No description provided for @myWallet.
  ///
  /// In en, this message translates to:
  /// **'My Balance'**
  String get myWallet;

  /// No description provided for @withdrawAmountTip.
  ///
  /// In en, this message translates to:
  /// **'Enter the withdrawal amount'**
  String get withdrawAmountTip;

  /// No description provided for @withdrawAmountTip2.
  ///
  /// In en, this message translates to:
  /// **'Please enter the withdrawal amount'**
  String get withdrawAmountTip2;

  /// No description provided for @validAmountTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get validAmountTip;

  /// No description provided for @minAmountTip.
  ///
  /// In en, this message translates to:
  /// **'The withdrawal amount must be greater than 0'**
  String get minAmountTip;

  /// No description provided for @minBalanceTip.
  ///
  /// In en, this message translates to:
  /// **'Minimum successful withdrawal of {amount} yuan'**
  String minBalanceTip(Object amount);

  /// No description provided for @noBalanceTip.
  ///
  /// In en, this message translates to:
  /// **'Insufficient balance'**
  String get noBalanceTip;

  /// No description provided for @withdrawFee.
  ///
  /// In en, this message translates to:
  /// **'withdrawal fee'**
  String get withdrawFee;

  /// No description provided for @finalAmount.
  ///
  /// In en, this message translates to:
  /// **'final payment amount'**
  String get finalAmount;

  /// No description provided for @bankAndAccount.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary Bank: {bankName} (account suffix {account_num})'**
  String bankAndAccount(Object account_num, Object bankName);

  /// No description provided for @withdrawSuccess.
  ///
  /// In en, this message translates to:
  /// **'withdraw successful'**
  String get withdrawSuccess;

  /// No description provided for @confirmWithdraw.
  ///
  /// In en, this message translates to:
  /// **'confirm withdrawal'**
  String get confirmWithdraw;

  /// No description provided for @idVerify.
  ///
  /// In en, this message translates to:
  /// **'authentication'**
  String get idVerify;

  /// No description provided for @identityVerifyIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get identityVerifyIncomplete;

  /// No description provided for @idFullNameTip.
  ///
  /// In en, this message translates to:
  /// **'ID card full name in English'**
  String get idFullNameTip;

  /// No description provided for @idFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name in English, e.g., CHAN Siu Ming'**
  String get idFullNameHint;

  /// No description provided for @minCharacters.
  ///
  /// In en, this message translates to:
  /// **'at least {count} characters'**
  String minCharacters(Object count);

  /// No description provided for @idNumberTip.
  ///
  /// In en, this message translates to:
  /// **'ID number'**
  String get idNumberTip;

  /// No description provided for @idNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., A1234567'**
  String get idNumberHint;

  /// No description provided for @idNumberValid.
  ///
  /// In en, this message translates to:
  /// **'Please enter the correct Hong Kong Identity Card format (e.g. A1234567)'**
  String get idNumberValid;

  /// No description provided for @idFrontImage.
  ///
  /// In en, this message translates to:
  /// **'ID card front'**
  String get idFrontImage;

  /// No description provided for @idFrontImageValid.
  ///
  /// In en, this message translates to:
  /// **'Please add an image of the front of the ID card'**
  String get idFrontImageValid;

  /// No description provided for @idFrontImageTip.
  ///
  /// In en, this message translates to:
  /// **'Please upload a photo of the front of your ID card (supported formats: JPG, PNG, max: 5MB)'**
  String get idFrontImageTip;

  /// No description provided for @emailTip.
  ///
  /// In en, this message translates to:
  /// **'email address'**
  String get emailTip;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address'**
  String get emailHint;

  /// No description provided for @emailValid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get emailValid;

  /// No description provided for @bankName.
  ///
  /// In en, this message translates to:
  /// **'bank name'**
  String get bankName;

  /// No description provided for @bankName2.
  ///
  /// In en, this message translates to:
  /// **'bank name'**
  String get bankName2;

  /// No description provided for @otherBankNameTip.
  ///
  /// In en, this message translates to:
  /// **'Custom Bank Name'**
  String get otherBankNameTip;

  /// No description provided for @otherBankNameHint.
  ///
  /// In en, this message translates to:
  /// **'Please enter the name of the bank'**
  String get otherBankNameHint;

  /// No description provided for @bankCode.
  ///
  /// In en, this message translates to:
  /// **'bank code'**
  String get bankCode;

  /// No description provided for @bankCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 3-digit bank code'**
  String get bankCodeHint;

  /// No description provided for @bankCodeValid.
  ///
  /// In en, this message translates to:
  /// **'must be 3 digits'**
  String get bankCodeValid;

  /// No description provided for @branchCode.
  ///
  /// In en, this message translates to:
  /// **'branch code'**
  String get branchCode;

  /// No description provided for @branchCodeTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 3-digit branch code'**
  String get branchCodeTip;

  /// No description provided for @bankAccount.
  ///
  /// In en, this message translates to:
  /// **'bank account number'**
  String get bankAccount;

  /// No description provided for @bankAccountTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter your bank account number'**
  String get bankAccountTip;

  /// No description provided for @bankAccountValid.
  ///
  /// In en, this message translates to:
  /// **'must be 7-12 digits'**
  String get bankAccountValid;

  /// No description provided for @fpsAccount.
  ///
  /// In en, this message translates to:
  /// **'FPS Number (Phone Number)'**
  String get fpsAccount;

  /// No description provided for @fpsAccountTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter FPS Identifier or Mobile Number'**
  String get fpsAccountTip;

  /// No description provided for @submitData.
  ///
  /// In en, this message translates to:
  /// **'submitData'**
  String get submitData;

  /// No description provided for @bankSelectTip.
  ///
  /// In en, this message translates to:
  /// **'Please select a bank'**
  String get bankSelectTip;

  /// No description provided for @buildWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Build Withdraw'**
  String get buildWithdraw;

  /// No description provided for @reviewYourData.
  ///
  /// In en, this message translates to:
  /// **'Please review your information before submission.'**
  String get reviewYourData;

  /// No description provided for @bankInfo.
  ///
  /// In en, this message translates to:
  /// **'Bank Information'**
  String get bankInfo;

  /// No description provided for @settingReceive.
  ///
  /// In en, this message translates to:
  /// **'setting receive'**
  String get settingReceive;

  /// No description provided for @closeItem.
  ///
  /// In en, this message translates to:
  /// **'Close order'**
  String get closeItem;

  /// No description provided for @closeItemTip.
  ///
  /// In en, this message translates to:
  /// **'Once the order is closed it can no longer be applied. \nThis action cannot be undone.'**
  String get closeItemTip;

  /// No description provided for @itemInactive.
  ///
  /// In en, this message translates to:
  /// **'This order is inactive or has been removed.'**
  String get itemInactive;

  /// No description provided for @auditingTip.
  ///
  /// In en, this message translates to:
  /// **'During the data review, please wait patiently...'**
  String get auditingTip;

  /// No description provided for @returnEdit.
  ///
  /// In en, this message translates to:
  /// **'return Edit'**
  String get returnEdit;

  /// No description provided for @asked.
  ///
  /// In en, this message translates to:
  /// **'Asked'**
  String get asked;

  /// No description provided for @chatHistory.
  ///
  /// In en, this message translates to:
  /// **'Chat history'**
  String get chatHistory;

  /// No description provided for @itemFinishedChatTip.
  ///
  /// In en, this message translates to:
  /// **'The order is completed and messages cannot be sent'**
  String get itemFinishedChatTip;

  /// No description provided for @csProcessing2.
  ///
  /// In en, this message translates to:
  /// **'Customer service is reviewing the dispute for this order'**
  String get csProcessing2;

  /// No description provided for @contactCs2Tip.
  ///
  /// In en, this message translates to:
  /// **'Apply to customer service to re-review this account. Please note that customer service will contact you during the process. '**
  String get contactCs2Tip;

  /// No description provided for @receivingAccount.
  ///
  /// In en, this message translates to:
  /// **'Receiving Account'**
  String get receivingAccount;

  /// No description provided for @reportResult.
  ///
  /// In en, this message translates to:
  /// **'Report Result'**
  String get reportResult;

  /// No description provided for @reportInfo.
  ///
  /// In en, this message translates to:
  /// **'Reporting Information'**
  String get reportInfo;

  /// No description provided for @verificationResult.
  ///
  /// In en, this message translates to:
  /// **'audit result'**
  String get verificationResult;

  /// No description provided for @pendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Pending Audit'**
  String get pendingVerification;

  /// No description provided for @showActualAge.
  ///
  /// In en, this message translates to:
  /// **'show actual age'**
  String get showActualAge;

  /// No description provided for @showRangeAge.
  ///
  /// In en, this message translates to:
  /// **'Show age range'**
  String get showRangeAge;

  /// No description provided for @cannotModifyTip.
  ///
  /// In en, this message translates to:
  /// **'You have passed real-name authentication and cannot modify this information.'**
  String get cannotModifyTip;

  /// No description provided for @settingBank.
  ///
  /// In en, this message translates to:
  /// **'Receiving account'**
  String get settingBank;

  /// No description provided for @cannotVerifyBank.
  ///
  /// In en, this message translates to:
  /// **'Unable to verify bank information'**
  String get cannotVerifyBank;

  /// No description provided for @cannotVerifyBankTip.
  ///
  /// In en, this message translates to:
  /// **'Banking information cannot be done without authentication'**
  String get cannotVerifyBankTip;

  /// No description provided for @gotoVerify.
  ///
  /// In en, this message translates to:
  /// **'go to verify'**
  String get gotoVerify;

  /// No description provided for @ageShowModel.
  ///
  /// In en, this message translates to:
  /// **'Age display method'**
  String get ageShowModel;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'under review'**
  String get verify;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'certified'**
  String get confirmed;

  /// No description provided for @jiebActivatedBadgeTip.
  ///
  /// In en, this message translates to:
  /// **'JieB activated'**
  String get jiebActivatedBadgeTip;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'rejected'**
  String get rejected;

  /// No description provided for @selfie.
  ///
  /// In en, this message translates to:
  /// **'personal recent photo'**
  String get selfie;

  /// No description provided for @rejectedTip.
  ///
  /// In en, this message translates to:
  /// **'The review failed, please fill it in'**
  String get rejectedTip;

  /// No description provided for @rejectedTip2.
  ///
  /// In en, this message translates to:
  /// **'Failed: {rejectReason}'**
  String rejectedTip2(Object rejectReason);

  /// No description provided for @selfieTip.
  ///
  /// In en, this message translates to:
  /// **'Personal Recent Photos Usage Description'**
  String get selfieTip;

  /// No description provided for @selfieTip2.
  ///
  /// In en, this message translates to:
  /// **'The photo is only used for transactions that require offline meetings, and will not be made public for both parties to verify their identities when meeting.'**
  String get selfieTip2;

  /// No description provided for @selfieTip3.
  ///
  /// In en, this message translates to:
  /// **'Ensure the safety of both parties: such as face-to-face transactions, door-to-door service, etc., if the appearance does not match, please be vigilant or terminate the transaction.'**
  String get selfieTip3;

  /// No description provided for @selectDob.
  ///
  /// In en, this message translates to:
  /// **'select date of birth'**
  String get selectDob;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'date of birth'**
  String get dateOfBirth;

  /// No description provided for @selectDobTip.
  ///
  /// In en, this message translates to:
  /// **'Please select date of birth'**
  String get selectDobTip;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'female'**
  String get female;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'gender'**
  String get gender;

  /// No description provided for @selfiePostTip.
  ///
  /// In en, this message translates to:
  /// **'Please upload a recent personal photo'**
  String get selfiePostTip;

  /// No description provided for @confirmedSubmit.
  ///
  /// In en, this message translates to:
  /// **'confirm submission'**
  String get confirmedSubmit;

  /// No description provided for @returnSubmit.
  ///
  /// In en, this message translates to:
  /// **'Resubmit'**
  String get returnSubmit;

  /// No description provided for @bankVerifyConfirmedTip.
  ///
  /// In en, this message translates to:
  /// **'You have been verified, please resubmit if you need to make changes'**
  String get bankVerifyConfirmedTip;

  /// No description provided for @bankVerifyConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Bank account verified'**
  String get bankVerifyConfirmed;

  /// No description provided for @verifyNCollection.
  ///
  /// In en, this message translates to:
  /// **'Authentication & Collection'**
  String get verifyNCollection;

  /// No description provided for @cvCenter2.
  ///
  /// In en, this message translates to:
  /// **'contribution value center'**
  String get cvCenter2;

  /// No description provided for @cv.
  ///
  /// In en, this message translates to:
  /// **'contribution value'**
  String get cv;

  /// No description provided for @totalCv.
  ///
  /// In en, this message translates to:
  /// **'Look at total contributions'**
  String get totalCv;

  /// No description provided for @reviewBound.
  ///
  /// In en, this message translates to:
  /// **'evaluation reward'**
  String get reviewBound;

  /// No description provided for @cvHistoryTabTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get cvHistoryTabTrade;

  /// No description provided for @cvHistoryTabReview.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get cvHistoryTabReview;

  /// No description provided for @cvHistoryTabReward.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get cvHistoryTabReward;

  /// No description provided for @goodReviewBound.
  ///
  /// In en, this message translates to:
  /// **'Praise Reward'**
  String get goodReviewBound;

  /// No description provided for @verifyTip.
  ///
  /// In en, this message translates to:
  /// **'To ensure the security of the transaction, please complete identity verification first.'**
  String get verifyTip;

  /// No description provided for @juryDisputeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Start jury ruling'**
  String get juryDisputeConfirmTitle;

  /// No description provided for @juryDisputeConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'You are about to enter the jury ruling process. This dispute will be decided by juror vote. Once a result is issued, it is final and cannot be challenged or withdrawn.'**
  String get juryDisputeConfirmMsg;

  /// No description provided for @juryEscalationSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Still deadlocked?'**
  String get juryEscalationSectionTitle;

  /// No description provided for @juryEscalationSectionHint.
  ///
  /// In en, this message translates to:
  /// **'If you cannot resolve the dispute yourselves, you may request a jury decision. The platform will randomly select five jurors to review the case and deliver a verdict, in a fair and impartial process. Your identities are not disclosed to jurors and related information is kept strictly confidential.'**
  String get juryEscalationSectionHint;

  /// No description provided for @juryEscalationActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Request jury ruling'**
  String get juryEscalationActionLabel;

  /// No description provided for @juryPartyConsentActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Jury involvement confirmation'**
  String get juryPartyConsentActionTitle;

  /// No description provided for @juryPartyConsentBadNotice.
  ///
  /// In en, this message translates to:
  /// **'Cannot load request data. Try again from notifications.'**
  String get juryPartyConsentBadNotice;

  /// No description provided for @juryPartyConsentDecline.
  ///
  /// In en, this message translates to:
  /// **'Abandon dispute'**
  String get juryPartyConsentDecline;

  /// No description provided for @juryPartyConsentAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept jury'**
  String get juryPartyConsentAccept;

  /// No description provided for @juryPartyConsentRequestedToast.
  ///
  /// In en, this message translates to:
  /// **'The other party will be asked to confirm whether they accept jury involvement. '**
  String get juryPartyConsentRequestedToast;

  /// No description provided for @juryPartyConsentAcceptedNavigateHint.
  ///
  /// In en, this message translates to:
  /// **'The jury process has started. '**
  String get juryPartyConsentAcceptedNavigateHint;

  /// No description provided for @juryPartyConsentDeclinedDone.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get juryPartyConsentDeclinedDone;

  /// No description provided for @juryPartyConsentOrderTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get juryPartyConsentOrderTitleLabel;

  /// Jury party consent screen body (long);
  ///
  /// In en, this message translates to:
  /// **'The other party has requested that the platform jury resolve this order dispute. If you accept, the jury process will begin; jurors will vote on the dispute, and once a result is issued it is final and may not be appealed or withdrawn.'**
  String get juryPartyConsentScreenBody;

  /// Tappable suffix on jury party consent notice; opens app intro Q&A jury section
  ///
  /// In en, this message translates to:
  /// **'Jury FAQ >'**
  String get juryPartyConsentJuryFaqLink;

  /// No description provided for @juryPartyConsentDeclineDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm abandoning dispute?'**
  String get juryPartyConsentDeclineDialogTitle;

  /// No description provided for @juryPartyConsentAcceptDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept jury involvement'**
  String get juryPartyConsentAcceptDialogTitle;

  /// No description provided for @juryPartyConsentAcceptSupplementHint.
  ///
  /// In en, this message translates to:
  /// **'Optional supplementary evidence (final submission if provided)'**
  String get juryPartyConsentAcceptSupplementHint;

  /// No description provided for @jurySupplementPhotosCaption.
  ///
  /// In en, this message translates to:
  /// **'Supplementary photos (optional, up to 2)'**
  String get jurySupplementPhotosCaption;

  /// No description provided for @jurySupplementSubmitConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'This is your final submission and cannot be changed afterward. Submit now?'**
  String get jurySupplementSubmitConfirmMsg;

  /// No description provided for @juryPartyConsentDeclineMsgDoer.
  ///
  /// In en, this message translates to:
  /// **'By confirming, you abandon this dispute. The order will be treated as not completed and you will not receive payment.'**
  String get juryPartyConsentDeclineMsgDoer;

  /// No description provided for @juryPartyConsentDeclineMsgBuyer.
  ///
  /// In en, this message translates to:
  /// **'By confirming, you abandon this dispute. The order will be treated as complete with no refund.'**
  String get juryPartyConsentDeclineMsgBuyer;

  /// Prefix before the countdown on the jury party consent (confirm) screen; same deadline as the dispute reply screen
  ///
  /// In en, this message translates to:
  /// **'Time to respond: '**
  String get juryPartyConsentTimeRemaining;

  /// Shown on jury party consent screen when the response window has passed; accept/decline are hidden
  ///
  /// In en, this message translates to:
  /// **'No response before the deadline. The case was closed automatically.'**
  String get juryPartyConsentTimeoutSettled;

  /// No description provided for @juryPartyConsentAlreadyResolved.
  ///
  /// In en, this message translates to:
  /// **'This confirmation was already completed. You do not need to respond again.'**
  String get juryPartyConsentAlreadyResolved;

  /// No description provided for @juryStatusRecruiting.
  ///
  /// In en, this message translates to:
  /// **'Recruiting jurors'**
  String get juryStatusRecruiting;

  /// No description provided for @juryStatusVoting.
  ///
  /// In en, this message translates to:
  /// **'Voting in progress'**
  String get juryStatusVoting;

  /// No description provided for @juryStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get juryStatusClosed;

  /// No description provided for @juryResultDealerWins.
  ///
  /// In en, this message translates to:
  /// **'Majority: buyer wins'**
  String get juryResultDealerWins;

  /// No description provided for @juryResultApplicantWins.
  ///
  /// In en, this message translates to:
  /// **'Majority: seller wins'**
  String get juryResultApplicantWins;

  /// No description provided for @juryCvRewardCongrats.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! Your vote matched the ruling. You earned {points} contribution points.'**
  String juryCvRewardCongrats(int points);

  /// No description provided for @juryCvRewardVoteMismatch.
  ///
  /// In en, this message translates to:
  /// **'Your vote did not match the winning side. You will not receive contribution points for this case.'**
  String get juryCvRewardVoteMismatch;

  /// No description provided for @juryVoteDealer.
  ///
  /// In en, this message translates to:
  /// **'Buyer should win'**
  String get juryVoteDealer;

  /// No description provided for @juryVoteApplicant.
  ///
  /// In en, this message translates to:
  /// **'Seller should win'**
  String get juryVoteApplicant;

  /// No description provided for @juryVoteSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit vote'**
  String get juryVoteSubmit;

  /// No description provided for @juryVoteCvHint.
  ///
  /// In en, this message translates to:
  /// **'Please vote carefully. You earn contribution points when your vote matches the winning side.'**
  String get juryVoteCvHint;

  /// No description provided for @juryVoted.
  ///
  /// In en, this message translates to:
  /// **'You have voted'**
  String get juryVoted;

  /// No description provided for @juryWaitingVoteResult.
  ///
  /// In en, this message translates to:
  /// **'Waiting for voting results'**
  String get juryWaitingVoteResult;

  /// No description provided for @juryTaskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Order title:'**
  String get juryTaskTitleLabel;

  /// No description provided for @juryTaskDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description:'**
  String get juryTaskDescLabel;

  /// No description provided for @jurySectionCompletionHeading.
  ///
  /// In en, this message translates to:
  /// **'Completion proof (provided by seller)'**
  String get jurySectionCompletionHeading;

  /// No description provided for @juryCompletionPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get juryCompletionPhotosLabel;

  /// No description provided for @juryCompletionDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Completion notes'**
  String get juryCompletionDescLabel;

  /// No description provided for @jurySectionTimelineHeading.
  ///
  /// In en, this message translates to:
  /// **'Dispute timeline'**
  String get jurySectionTimelineHeading;

  /// No description provided for @juryVoteCountdownIntro.
  ///
  /// In en, this message translates to:
  /// **'Please vote within the time limit. After it expires, this jury duty is treated as forfeited.'**
  String get juryVoteCountdownIntro;

  /// No description provided for @juryVoteCountdownLine.
  ///
  /// In en, this message translates to:
  /// **'Countdown: {time}'**
  String juryVoteCountdownLine(String time);

  /// No description provided for @juryVoteDeadlinePassed.
  ///
  /// In en, this message translates to:
  /// **'The voting deadline has passed. You can no longer submit your vote.'**
  String get juryVoteDeadlinePassed;

  /// No description provided for @juryExpand.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get juryExpand;

  /// No description provided for @juryCollapse.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get juryCollapse;

  /// No description provided for @juryVoteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm vote'**
  String get juryVoteConfirmTitle;

  /// No description provided for @juryVoteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You chose 【{party}】 to win. You cannot change this after submitting. Continue?'**
  String juryVoteConfirmBody(String party);

  /// No description provided for @juryVoteConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get juryVoteConfirmButton;

  /// No description provided for @juryVoteReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for vote'**
  String get juryVoteReasonLabel;

  /// No description provided for @juryVoteReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Required: 20–100 characters'**
  String get juryVoteReasonHint;

  /// No description provided for @juryVoteReasonTooShort.
  ///
  /// In en, this message translates to:
  /// **'Reason must be at least 20 characters'**
  String get juryVoteReasonTooShort;

  /// No description provided for @juryVoteReasonTooLong.
  ///
  /// In en, this message translates to:
  /// **'Reason must be at most 100 characters'**
  String get juryVoteReasonTooLong;

  /// No description provided for @juryCaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Jury case'**
  String get juryCaseTitle;

  /// No description provided for @juryJurorCaseIntro.
  ///
  /// In en, this message translates to:
  /// **'Please review this case fairly and objectively. Vote within the time limit; if your vote matches the winning side, you will earn {points} contribution points.'**
  String juryJurorCaseIntro(int points);

  /// No description provided for @juryPartyCaseAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Jury progress'**
  String get juryPartyCaseAppBarTitle;

  /// No description provided for @juryPartyCasePendingCounterpartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the other party'**
  String get juryPartyCasePendingCounterpartyTitle;

  /// No description provided for @juryPartyCasePendingCounterpartyBody.
  ///
  /// In en, this message translates to:
  /// **'You have applied for platform jury adjudication. We are now waiting for the other party to confirm acceptance within the time limit. If they do not accept, it will be treated as their withdrawal from the dispute.'**
  String get juryPartyCasePendingCounterpartyBody;

  /// No description provided for @juryPartyCasePendingYourConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Your jury confirmation is needed'**
  String get juryPartyCasePendingYourConsentTitle;

  /// No description provided for @juryPartyCasePendingYourConsentBody.
  ///
  /// In en, this message translates to:
  /// **'The other party has requested jury intervention. Open the system notification or message center to accept or decline within the time limit. Pull down to refresh this page.'**
  String get juryPartyCasePendingYourConsentBody;

  /// No description provided for @juryPartyCaseEmptyProgressBody.
  ///
  /// In en, this message translates to:
  /// **'No jury progress to show yet.'**
  String get juryPartyCaseEmptyProgressBody;

  /// No description provided for @juryPartyCaseMetricJurorsCaption.
  ///
  /// In en, this message translates to:
  /// **'Juror recruitment'**
  String get juryPartyCaseMetricJurorsCaption;

  /// No description provided for @juryPartyCaseMetricVotesCaption.
  ///
  /// In en, this message translates to:
  /// **'Voting progress'**
  String get juryPartyCaseMetricVotesCaption;

  /// No description provided for @juryCaseCompletedAt.
  ///
  /// In en, this message translates to:
  /// **'Case completed: {time}'**
  String juryCaseCompletedAt(String time);

  /// No description provided for @juryInviteActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Juror invitation'**
  String get juryInviteActionTitle;

  /// No description provided for @juryInviteCaseNo.
  ///
  /// In en, this message translates to:
  /// **'Case no.: {caseNo}'**
  String juryInviteCaseNo(String caseNo);

  /// No description provided for @juryInviteBodyLine1.
  ///
  /// In en, this message translates to:
  /// **'You are invited to serve as a juror and review this disputed order. If your vote matches the winning side, you will earn {points} contribution points. Please review the case fairly and objectively.'**
  String juryInviteBodyLine1(int points);

  /// No description provided for @juryInviteRewardRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Contribution point rules:'**
  String get juryInviteRewardRulesTitle;

  /// No description provided for @juryInviteRewardRulesBody.
  ///
  /// In en, this message translates to:
  /// **'To discourage random voting, only jurors whose vote matches the final winning side receive contribution points.'**
  String get juryInviteRewardRulesBody;

  /// No description provided for @juryInviteBodyLine2.
  ///
  /// In en, this message translates to:
  /// **'Please confirm whether you will take part in this jury before the countdown ends.'**
  String get juryInviteBodyLine2;

  /// No description provided for @juryInviteExampleCaption.
  ///
  /// In en, this message translates to:
  /// **'Example:'**
  String get juryInviteExampleCaption;

  /// No description provided for @juryInviteExampleBody.
  ///
  /// In en, this message translates to:
  /// **'Five jurors vote: 3 for Party A and 2 for Party B; Party A wins. Only the three jurors who voted for Party A receive contribution points.'**
  String get juryInviteExampleBody;

  /// No description provided for @juryInviteCountdown.
  ///
  /// In en, this message translates to:
  /// **'Response deadline: {time}'**
  String juryInviteCountdown(String time);

  /// No description provided for @juryInviteDecline.
  ///
  /// In en, this message translates to:
  /// **'Give up'**
  String get juryInviteDecline;

  /// No description provided for @juryInviteAcceptConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm acceptance'**
  String get juryInviteAcceptConfirmTitle;

  /// No description provided for @juryInviteAcceptConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Confirm you will take part in this jury? After accepting, please review and vote within the deadline.'**
  String get juryInviteAcceptConfirmMsg;

  /// No description provided for @juryInviteDeclineConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm give up'**
  String get juryInviteDeclineConfirmTitle;

  /// No description provided for @juryInviteDeclineConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Confirm you are giving up this jury invitation? You cannot accept it again afterwards.'**
  String get juryInviteDeclineConfirmMsg;

  /// No description provided for @juryInviteBadNotice.
  ///
  /// In en, this message translates to:
  /// **'Invalid invitation data'**
  String get juryInviteBadNotice;

  /// No description provided for @juryInviteAlreadyResponded.
  ///
  /// In en, this message translates to:
  /// **'You have already responded to this jury invitation.'**
  String get juryInviteAlreadyResponded;

  /// No description provided for @juryInviteEnteringCase.
  ///
  /// In en, this message translates to:
  /// **'Opening jury case…'**
  String get juryInviteEnteringCase;

  /// No description provided for @juryInviteExpired.
  ///
  /// In en, this message translates to:
  /// **'This jury invitation has expired.'**
  String get juryInviteExpired;

  /// No description provided for @juryInviteDeclined.
  ///
  /// In en, this message translates to:
  /// **'Given up'**
  String get juryInviteDeclined;

  /// No description provided for @juryProfileDutyTitle.
  ///
  /// In en, this message translates to:
  /// **'Jury case in progress'**
  String get juryProfileDutyTitle;

  /// No description provided for @juryProfileDutyVoteCountdown.
  ///
  /// In en, this message translates to:
  /// **'Vote countdown: {time}'**
  String juryProfileDutyVoteCountdown(String time);

  /// No description provided for @juryProfileDutyRecruiting.
  ///
  /// In en, this message translates to:
  /// **'Jurors are being recruited; voting will open soon'**
  String get juryProfileDutyRecruiting;

  /// No description provided for @juryProfileDutyNotVoted.
  ///
  /// In en, this message translates to:
  /// **'You have not voted yet. Tap to review the case and vote'**
  String get juryProfileDutyNotVoted;

  /// No description provided for @juryProfileDutyVoteDeadlinePassed.
  ///
  /// In en, this message translates to:
  /// **'The vote deadline has passed and you have not voted'**
  String get juryProfileDutyVoteDeadlinePassed;

  /// No description provided for @juryProfileDutyVoted.
  ///
  /// In en, this message translates to:
  /// **'You have voted; awaiting the verdict'**
  String get juryProfileDutyVoted;

  /// No description provided for @juryProfileDutyTapToOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap to review the case and vote'**
  String get juryProfileDutyTapToOpen;

  /// No description provided for @juryCaseAlreadyOpenNavigate.
  ///
  /// In en, this message translates to:
  /// **'A jury case is already in progress. Opening it for you.'**
  String get juryCaseAlreadyOpenNavigate;

  /// No description provided for @juryPartyCaseIntro.
  ///
  /// In en, this message translates to:
  /// **'Jurors vote fairly and impartially. Both parties\' identities are hidden and all information is kept strictly confidential.'**
  String get juryPartyCaseIntro;

  /// No description provided for @juryPartyCaseDisputedItemsCaption.
  ///
  /// In en, this message translates to:
  /// **'Disputed orders'**
  String get juryPartyCaseDisputedItemsCaption;

  /// No description provided for @juryPartyCaseTaskTitleCaption.
  ///
  /// In en, this message translates to:
  /// **'Order title:'**
  String get juryPartyCaseTaskTitleCaption;

  /// No description provided for @juryPartyCaseApplicationContentCaption.
  ///
  /// In en, this message translates to:
  /// **'Application note (filled when accepting)'**
  String get juryPartyCaseApplicationContentCaption;

  /// No description provided for @juryPartyCaseApplicationRequireCaption.
  ///
  /// In en, this message translates to:
  /// **'Extra requirements (when accepting)'**
  String get juryPartyCaseApplicationRequireCaption;

  /// No description provided for @juryPartyProgressRecruiting.
  ///
  /// In en, this message translates to:
  /// **'Jurors on board: {accepted} / {target} · Pending invitations: {pending}'**
  String juryPartyProgressRecruiting(int accepted, int target, int pending);

  /// No description provided for @juryPartyProgressVoting.
  ///
  /// In en, this message translates to:
  /// **'Votes received: {votes} / {target}'**
  String juryPartyProgressVoting(int votes, int target);

  /// No description provided for @juryRoleDealerShort.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get juryRoleDealerShort;

  /// No description provided for @juryRoleApplicantShort.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get juryRoleApplicantShort;

  /// No description provided for @juryRolePartyShort.
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get juryRolePartyShort;

  /// No description provided for @juryEvidenceTimelineLine.
  ///
  /// In en, this message translates to:
  /// **'{role} · {time}'**
  String juryEvidenceTimelineLine(String role, String time);

  /// No description provided for @juryEvidenceNoTimeline.
  ///
  /// In en, this message translates to:
  /// **'No negotiation entries on file.'**
  String get juryEvidenceNoTimeline;

  /// No description provided for @juryEvidenceNoCompletionExtras.
  ///
  /// In en, this message translates to:
  /// **'No completion photos or remarks on file.'**
  String get juryEvidenceNoCompletionExtras;

  /// No description provided for @meetingTip.
  ///
  /// In en, this message translates to:
  /// **'If you ask the buyer to set a meeting time for face-to-face delivery. At the agreed meeting time, the system will automatically display the other party\'s recent photos and verification code for both parties to verify their identities. '**
  String get meetingTip;

  /// No description provided for @setMeetingTime.
  ///
  /// In en, this message translates to:
  /// **'Set meeting time'**
  String get setMeetingTime;

  /// No description provided for @waitMeeting.
  ///
  /// In en, this message translates to:
  /// **'wait for the buyer to set the meeting time'**
  String get waitMeeting;

  /// No description provided for @completeVerify.
  ///
  /// In en, this message translates to:
  /// **'complete verification'**
  String get completeVerify;

  /// No description provided for @completedVerify.
  ///
  /// In en, this message translates to:
  /// **'Completed certification'**
  String get completedVerify;

  /// No description provided for @cancelMeeting.
  ///
  /// In en, this message translates to:
  /// **'cancel appointment'**
  String get cancelMeeting;

  /// No description provided for @cancelMeetingTip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this meeting?'**
  String get cancelMeetingTip;

  /// No description provided for @cancelledMeeting.
  ///
  /// In en, this message translates to:
  /// **'This appointment has been canceled'**
  String get cancelledMeeting;

  /// No description provided for @leftTime.
  ///
  /// In en, this message translates to:
  /// **'{time} time left'**
  String leftTime(Object time);

  /// No description provided for @leftModify.
  ///
  /// In en, this message translates to:
  /// **'{time} modifications left after committing'**
  String leftModify(Object time);

  /// No description provided for @modifyTime.
  ///
  /// In en, this message translates to:
  /// **'Both parties have the right to change/cancel the appointment 2 times each'**
  String get modifyTime;

  /// No description provided for @confirmMeeting.
  ///
  /// In en, this message translates to:
  /// **'confirm appointment'**
  String get confirmMeeting;

  /// No description provided for @meetingSuccess.
  ///
  /// In en, this message translates to:
  /// **'appointment successful'**
  String get meetingSuccess;

  /// No description provided for @modifyMeeting.
  ///
  /// In en, this message translates to:
  /// **'Modify the meeting time'**
  String get modifyMeeting;

  /// No description provided for @setMeetingDate.
  ///
  /// In en, this message translates to:
  /// **'Set Meeting Date'**
  String get setMeetingDate;

  /// No description provided for @setMeetingTime2.
  ///
  /// In en, this message translates to:
  /// **'Set meeting time'**
  String get setMeetingTime2;

  /// No description provided for @yourVerifyCode.
  ///
  /// In en, this message translates to:
  /// **'Your verification code (provided to the other party)'**
  String get yourVerifyCode;

  /// No description provided for @inputPartnerCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 4-digit verification code displayed on the other person\'s phone'**
  String get inputPartnerCode;

  /// No description provided for @orderUpdatedTip.
  ///
  /// In en, this message translates to:
  /// **'Order status updated, operation canceled'**
  String get orderUpdatedTip;

  /// No description provided for @canceledMeetingTip.
  ///
  /// In en, this message translates to:
  /// **'The other party has canceled the previous appointment, please renegotiate the time'**
  String get canceledMeetingTip;

  /// No description provided for @resetMeeting.
  ///
  /// In en, this message translates to:
  /// **'Reset Meeting Time'**
  String get resetMeeting;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @verifyOther.
  ///
  /// In en, this message translates to:
  /// **'verifyOther'**
  String get verifyOther;

  /// No description provided for @verifySuccess.
  ///
  /// In en, this message translates to:
  /// **'identity verification successful'**
  String get verifySuccess;

  /// No description provided for @cancelTimeExhausted.
  ///
  /// In en, this message translates to:
  /// **'cancellations exhausted'**
  String get cancelTimeExhausted;

  /// No description provided for @meetingTimeLock.
  ///
  /// In en, this message translates to:
  /// **'Lock {timeStr} before the agreement, cannot be modified or canceled.'**
  String meetingTimeLock(Object timeStr);

  /// No description provided for @cantCompletedOrder.
  ///
  /// In en, this message translates to:
  /// **'cant Completed Order'**
  String get cantCompletedOrder;

  /// No description provided for @verifyCodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Verification code does not match, please recheck'**
  String get verifyCodeFailed;

  /// No description provided for @cantCompletedOrderTip.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete the order, please complete the face-to-face verification first'**
  String get cantCompletedOrderTip;

  /// No description provided for @cantCancel.
  ///
  /// In en, this message translates to:
  /// **'Unable to cancel'**
  String get cantCancel;

  /// No description provided for @errorRetry.
  ///
  /// In en, this message translates to:
  /// **'Error, please try again'**
  String get errorRetry;

  /// No description provided for @modifyCancelMeeting.
  ///
  /// In en, this message translates to:
  /// **'Modify/cancel the appointment'**
  String get modifyCancelMeeting;

  /// No description provided for @meetupAutoRestoreTip.
  ///
  /// In en, this message translates to:
  /// **'If the agreed time is {timeStr} and the other party does not show up, the button will automatically resume.'**
  String meetupAutoRestoreTip(Object timeStr);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String durationMinutes(num count);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String durationHours(num count);

  /// No description provided for @lockTimeWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'The appointment in {timeStr} is locked and cannot be modified or canceled, and a password confirmation is required.'**
  String lockTimeWarningTitle(Object timeStr);

  /// No description provided for @distributing.
  ///
  /// In en, this message translates to:
  /// **'Distributing'**
  String get distributing;

  /// No description provided for @qualifiedMissionPeriodBuySellLine.
  ///
  /// In en, this message translates to:
  /// **'Within period: Buy time {buyCompleted}/{buyRequired} | Sell time {sellCompleted}/{sellRequired}'**
  String qualifiedMissionPeriodBuySellLine(int buyCompleted, int buyRequired, int sellCompleted, int sellRequired);

  /// No description provided for @qualifiedMissionActivateGuide.
  ///
  /// In en, this message translates to:
  /// **'Activation guide'**
  String get qualifiedMissionActivateGuide;

  /// No description provided for @qualifiedMissionActivateTitle.
  ///
  /// In en, this message translates to:
  /// **'JieB Rewards'**
  String get qualifiedMissionActivateTitle;

  /// No description provided for @qualifiedMissionRemainingCountdownEmpty.
  ///
  /// In en, this message translates to:
  /// **'0 seconds left'**
  String get qualifiedMissionRemainingCountdownEmpty;

  /// No description provided for @qualifiedMissionPostAppJiebPendingLine1.
  ///
  /// In en, this message translates to:
  /// **'JieB Rewards completed'**
  String get qualifiedMissionPostAppJiebPendingLine1;

  /// No description provided for @qualifiedMissionPostAppJiebPendingLine2.
  ///
  /// In en, this message translates to:
  /// **'Pending doubt-life plan qualification'**
  String get qualifiedMissionPostAppJiebPendingLine2;

  /// No description provided for @qualifiedMissionPreOpenHint.
  ///
  /// In en, this message translates to:
  /// **'JieB activation countdown will start immediately for 7 days once test launch begins.'**
  String get qualifiedMissionPreOpenHint;

  /// No description provided for @myCV.
  ///
  /// In en, this message translates to:
  /// **'My contribution value'**
  String get myCV;

  /// No description provided for @paying.
  ///
  /// In en, this message translates to:
  /// **'paying'**
  String get paying;

  /// No description provided for @balance2.
  ///
  /// In en, this message translates to:
  /// **'balance'**
  String get balance2;

  /// No description provided for @toKnown.
  ///
  /// In en, this message translates to:
  /// **'To Known'**
  String get toKnown;

  /// No description provided for @invalidRefer.
  ///
  /// In en, this message translates to:
  /// **'Invalid Referrer'**
  String get invalidRefer;

  /// No description provided for @invalidReferTip.
  ///
  /// In en, this message translates to:
  /// **'The referrer is invalid, whether to continue the registration'**
  String get invalidReferTip;

  /// No description provided for @postTip2.
  ///
  /// In en, this message translates to:
  /// **'The time trading beta version is about to start, familiarize yourself with the gameplay, and rush the excitement to catch B! Watch out for activation at any time! '**
  String get postTip2;

  /// No description provided for @afterAddTo.
  ///
  /// In en, this message translates to:
  /// **'After Add To'**
  String get afterAddTo;

  /// No description provided for @gift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get gift;

  /// Home announcement bar countdown when days > 0; hours/minutes/seconds are zero-padded.
  ///
  /// In en, this message translates to:
  /// **'{days}d {hours}:{minutes}:{seconds}'**
  String homeAnnouncementCountdownDhms(String days, String hours, String minutes, String seconds);

  /// Countdown same calendar day, hours > 0.
  ///
  /// In en, this message translates to:
  /// **'{hours}:{minutes}:{seconds}'**
  String homeAnnouncementCountdownHms(String hours, String minutes, String seconds);

  /// Countdown under one hour.
  ///
  /// In en, this message translates to:
  /// **'{minutes}:{seconds}'**
  String homeAnnouncementCountdownMs(String minutes, String seconds);

  /// Countdown under one minute.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String homeAnnouncementCountdownS(String seconds);

  /// No description provided for @myWalletInfo.
  ///
  /// In en, this message translates to:
  /// **'My Wallet Info'**
  String get myWalletInfo;

  /// No description provided for @transTime.
  ///
  /// In en, this message translates to:
  /// **'transaction time'**
  String get transTime;

  /// No description provided for @transType.
  ///
  /// In en, this message translates to:
  /// **'transaction type'**
  String get transType;

  /// No description provided for @transDetail.
  ///
  /// In en, this message translates to:
  /// **'transaction details'**
  String get transDetail;

  /// No description provided for @taxFee.
  ///
  /// In en, this message translates to:
  /// **'tax'**
  String get taxFee;

  /// No description provided for @finalReceivedAmount.
  ///
  /// In en, this message translates to:
  /// **'Estimated Amount'**
  String get finalReceivedAmount;

  /// No description provided for @withdrawSummary.
  ///
  /// In en, this message translates to:
  /// **'Withdraw Summary'**
  String get withdrawSummary;

  /// No description provided for @transStatus.
  ///
  /// In en, this message translates to:
  /// **'Transaction Status'**
  String get transStatus;

  /// No description provided for @withdrawNo.
  ///
  /// In en, this message translates to:
  /// **'Withdraw No'**
  String get withdrawNo;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @withdrawAmount.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal Amount'**
  String get withdrawAmount;

  /// No description provided for @selfiePrivacyTipPart1.
  ///
  /// In en, this message translates to:
  /// **'Based on privacy protection, viewing the partner\'s selfie '**
  String get selfiePrivacyTipPart1;

  /// No description provided for @selfiePrivacyTipHighlight.
  ///
  /// In en, this message translates to:
  /// **'is only allowed once'**
  String get selfiePrivacyTipHighlight;

  /// No description provided for @selfiePrivacyTipPart2.
  ///
  /// In en, this message translates to:
  /// **'. It is used to verify the identity of the order holder and ensure transaction security.'**
  String get selfiePrivacyTipPart2;

  /// No description provided for @toViewSelfie.
  ///
  /// In en, this message translates to:
  /// **'To View Selfie'**
  String get toViewSelfie;

  /// No description provided for @orderContent.
  ///
  /// In en, this message translates to:
  /// **'Order content'**
  String get orderContent;

  /// No description provided for @mysterySellerVoluntaryFailConfirm.
  ///
  /// In en, this message translates to:
  /// **'The order will be marked as failed and the buyer will be refunded through the usual process. Continue?'**
  String get mysterySellerVoluntaryFailConfirm;

  /// No description provided for @acceptFailed.
  ///
  /// In en, this message translates to:
  /// **'This transaction cannot be accepted for any application because it has not been reviewed'**
  String get acceptFailed;

  /// No description provided for @cannotWechat.
  ///
  /// In en, this message translates to:
  /// **'Cant open Wechat'**
  String get cannotWechat;

  /// No description provided for @contact2.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact2;

  /// No description provided for @afterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Orders will be automatically completed after {time}'**
  String afterCompleted(Object time);

  /// No description provided for @registeredOnWebOnly.
  ///
  /// In en, this message translates to:
  /// **'This account is registered on the web only.'**
  String get registeredOnWebOnly;

  /// No description provided for @maxInputLimit.
  ///
  /// In en, this message translates to:
  /// **'Maximum 1000 characters allowed.'**
  String get maxInputLimit;

  /// No description provided for @accountNo.
  ///
  /// In en, this message translates to:
  /// **'Account No'**
  String get accountNo;

  /// No description provided for @settlement.
  ///
  /// In en, this message translates to:
  /// **'settlement'**
  String get settlement;

  /// No description provided for @membershipFee.
  ///
  /// In en, this message translates to:
  /// **'membership Fee'**
  String get membershipFee;

  /// No description provided for @membershipExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Your membership has expired. Please renew to continue using the service.'**
  String get membershipExpiredMessage;

  /// No description provided for @toRenewal.
  ///
  /// In en, this message translates to:
  /// **'Renewal'**
  String get toRenewal;

  /// No description provided for @friendlyReminder.
  ///
  /// In en, this message translates to:
  /// **'Friendly Reminder'**
  String get friendlyReminder;

  /// No description provided for @idleMarketTabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search items'**
  String get idleMarketTabSearch;

  /// No description provided for @idleMarketRecentSearch.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get idleMarketRecentSearch;

  /// No description provided for @idleMarketClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get idleMarketClearRecent;

  /// No description provided for @idleMarketDetailComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Item details coming soon'**
  String get idleMarketDetailComingSoon;

  /// No description provided for @idleMarketSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching idle items found'**
  String get idleMarketSearchEmpty;

  /// No description provided for @idleMarketSortItemPrice.
  ///
  /// In en, this message translates to:
  /// **'Item price'**
  String get idleMarketSortItemPrice;

  /// No description provided for @idleMarketSortPublishTime.
  ///
  /// In en, this message translates to:
  /// **'Publish time'**
  String get idleMarketSortPublishTime;

  /// No description provided for @idleMarketFilterIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity verified'**
  String get idleMarketFilterIdentity;

  /// No description provided for @idleMarketFilterVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get idleMarketFilterVerified;

  /// No description provided for @idleMarketFilterUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get idleMarketFilterUnverified;

  /// No description provided for @idleMarketFilterNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get idleMarketFilterNotVerified;

  /// No description provided for @idleMarketItemDetail.
  ///
  /// In en, this message translates to:
  /// **'Item details'**
  String get idleMarketItemDetail;

  /// No description provided for @idleMarketDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get idleMarketDescription;

  /// No description provided for @idleMarketContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get idleMarketContact;

  /// No description provided for @idleMarketSellerVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified seller'**
  String get idleMarketSellerVerified;

  /// No description provided for @idleMarketSellerUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified seller'**
  String get idleMarketSellerUnverified;

  /// No description provided for @idleMarketNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get idleMarketNoDescription;

  /// No description provided for @idleMarketNoContact.
  ///
  /// In en, this message translates to:
  /// **'No contact information'**
  String get idleMarketNoContact;

  /// No description provided for @noRelatedItems.
  ///
  /// In en, this message translates to:
  /// **'No related items'**
  String get noRelatedItems;

  /// No description provided for @noMoreData.
  ///
  /// In en, this message translates to:
  /// **'No more data'**
  String get noMoreData;

  /// No description provided for @delist.
  ///
  /// In en, this message translates to:
  /// **'Delist'**
  String get delist;

  /// No description provided for @relist.
  ///
  /// In en, this message translates to:
  /// **'Relist'**
  String get relist;

  /// No description provided for @postItem.
  ///
  /// In en, this message translates to:
  /// **'Post Item'**
  String get postItem;

  /// No description provided for @publishing.
  ///
  /// In en, this message translates to:
  /// **'Publishing'**
  String get publishing;

  /// No description provided for @soldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold Out'**
  String get soldOut;

  /// No description provided for @delisted.
  ///
  /// In en, this message translates to:
  /// **'Delisted'**
  String get delisted;

  /// No description provided for @idleGoodsHome.
  ///
  /// In en, this message translates to:
  /// **'Goods Home'**
  String get idleGoodsHome;

  /// No description provided for @searchItems.
  ///
  /// In en, this message translates to:
  /// **'Search Items'**
  String get searchItems;

  /// No description provided for @timeTrade.
  ///
  /// In en, this message translates to:
  /// **'Time Trade'**
  String get timeTrade;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get editItem;

  /// No description provided for @postItem2.
  ///
  /// In en, this message translates to:
  /// **'Post Item'**
  String get postItem2;

  /// No description provided for @contactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact Info'**
  String get contactInfo;

  /// No description provided for @uploadImageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please upload at least one product image'**
  String get uploadImageRequired;

  /// No description provided for @idleGoodsNavLine1.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get idleGoodsNavLine1;

  /// No description provided for @idleGoodsNavLine2.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get idleGoodsNavLine2;

  /// No description provided for @timeTradingNavLine1.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeTradingNavLine1;

  /// No description provided for @timeTradingNavLine2.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get timeTradingNavLine2;

  /// No description provided for @withdrawMessage.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal message'**
  String get withdrawMessage;

  /// No description provided for @balanceDeductMessage.
  ///
  /// In en, this message translates to:
  /// **'The annual renewal fee of {amount} will be automatically deducted from your balance. Please confirm.'**
  String balanceDeductMessage(String amount);

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @wantToGo.
  ///
  /// In en, this message translates to:
  /// **'Where to go?'**
  String get wantToGo;

  /// No description provided for @idleGoods.
  ///
  /// In en, this message translates to:
  /// **'Idle Goods'**
  String get idleGoods;

  /// No description provided for @timeTrading.
  ///
  /// In en, this message translates to:
  /// **'Time Trading'**
  String get timeTrading;

  /// No description provided for @activateTimeTradingAccount.
  ///
  /// In en, this message translates to:
  /// **'Activate Time Trading'**
  String get activateTimeTradingAccount;

  /// No description provided for @myTimeTrading.
  ///
  /// In en, this message translates to:
  /// **'My Time Trading'**
  String get myTimeTrading;

  /// No description provided for @changeBoundPhone.
  ///
  /// In en, this message translates to:
  /// **'Change Bound Phone Number'**
  String get changeBoundPhone;

  /// No description provided for @phoneUpdateTip.
  ///
  /// In en, this message translates to:
  /// **'If your phone number has changed, please update it in time'**
  String get phoneUpdateTip;

  /// No description provided for @timeTradingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Monetize Time, Create Value Together'**
  String get timeTradingSubtitle;

  /// No description provided for @idleGoodsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Second-hand Circulation, Make the Best Use of Everything'**
  String get idleGoodsSubtitle;

  /// No description provided for @idleGoodsMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Idle Goods Marketplace'**
  String get idleGoodsMarketplace;

  /// No description provided for @confirmMarkAsSold.
  ///
  /// In en, this message translates to:
  /// **'Confirm Mark as Sold'**
  String get confirmMarkAsSold;

  /// No description provided for @markAsSoldWarning.
  ///
  /// In en, this message translates to:
  /// **'Once marked as sold, you cannot modify the details. This will be recorded in your profile.'**
  String get markAsSoldWarning;

  /// No description provided for @forSale.
  ///
  /// In en, this message translates to:
  /// **'For Sale'**
  String get forSale;

  /// No description provided for @taskCenter.
  ///
  /// In en, this message translates to:
  /// **'Task Center'**
  String get taskCenter;

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @selectCondition.
  ///
  /// In en, this message translates to:
  /// **'Select Condition'**
  String get selectCondition;

  /// No description provided for @forFree.
  ///
  /// In en, this message translates to:
  /// **'For Free'**
  String get forFree;

  /// No description provided for @deliveryMethod.
  ///
  /// In en, this message translates to:
  /// **'Delivery Method (Optional)'**
  String get deliveryMethod;

  /// No description provided for @deliveryHint.
  ///
  /// In en, this message translates to:
  /// **'District / MTR Station / Mail'**
  String get deliveryHint;

  /// No description provided for @forSaleCapsule.
  ///
  /// In en, this message translates to:
  /// **'For Sale'**
  String get forSaleCapsule;

  /// No description provided for @forFreeCapsule.
  ///
  /// In en, this message translates to:
  /// **'For Free'**
  String get forFreeCapsule;

  /// No description provided for @deliveryMethod2.
  ///
  /// In en, this message translates to:
  /// **'Delivery Method'**
  String get deliveryMethod2;

  /// No description provided for @deleteItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this item?'**
  String get deleteItemTitle;

  /// No description provided for @deleteItemWarning.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone once confirmed!'**
  String get deleteItemWarning;

  /// No description provided for @orderHasBeenCanceled.
  ///
  /// In en, this message translates to:
  /// **'This order has been canceled'**
  String get orderHasBeenCanceled;

  /// No description provided for @loginToView.
  ///
  /// In en, this message translates to:
  /// **'Log in to view'**
  String get loginToView;

  /// No description provided for @listingBlindBoxTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing Blind Box Grand Prize'**
  String get listingBlindBoxTitle;

  /// No description provided for @listingBlindBoxWebTitle.
  ///
  /// In en, this message translates to:
  /// **'Draw blind box'**
  String get listingBlindBoxWebTitle;

  /// No description provided for @listingBlindBoxProgressLink.
  ///
  /// In en, this message translates to:
  /// **'Challenge rules / progress'**
  String get listingBlindBoxProgressLink;

  /// No description provided for @listingBlindBoxApprovedCount.
  ///
  /// In en, this message translates to:
  /// **'Approved listings'**
  String get listingBlindBoxApprovedCount;

  /// No description provided for @listingBlindBoxPassedLevels.
  ///
  /// In en, this message translates to:
  /// **'Passed {passed}/{total} levels'**
  String listingBlindBoxPassedLevels(int passed, int total);

  /// No description provided for @listingBlindBoxPassedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get listingBlindBoxPassedPrefix;

  /// No description provided for @listingBlindBoxPassedSuffix.
  ///
  /// In en, this message translates to:
  /// **'levels'**
  String get listingBlindBoxPassedSuffix;

  /// No description provided for @listingBlindBoxGoDraw.
  ///
  /// In en, this message translates to:
  /// **'Open blind box'**
  String get listingBlindBoxGoDraw;

  /// No description provided for @listingBlindBoxInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get listingBlindBoxInProgress;

  /// No description provided for @listingBlindBoxAllCleared.
  ///
  /// In en, this message translates to:
  /// **'All cleared'**
  String get listingBlindBoxAllCleared;

  /// No description provided for @escortReservationFunction.
  ///
  /// In en, this message translates to:
  /// **'Escort Reservation Function'**
  String get escortReservationFunction;

  /// No description provided for @refundFailed.
  ///
  /// In en, this message translates to:
  /// **'Refund failed'**
  String get refundFailed;

  /// No description provided for @totalEarned.
  ///
  /// In en, this message translates to:
  /// **'Total Earned'**
  String get totalEarned;

  /// No description provided for @checkPayment.
  ///
  /// In en, this message translates to:
  /// **'Check Payment'**
  String get checkPayment;

  /// No description provided for @dragTip.
  ///
  /// In en, this message translates to:
  /// **'Long-press the image to drag left or right to adjust the order'**
  String get dragTip;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'notificationSettings'**
  String get notificationSettings;

  /// No description provided for @receivePushNotifications.
  ///
  /// In en, this message translates to:
  /// **'receivePushNotifications'**
  String get receivePushNotifications;

  /// No description provided for @receivePushDesc.
  ///
  /// In en, this message translates to:
  /// **'receivePushDesc'**
  String get receivePushDesc;

  /// No description provided for @quietMode.
  ///
  /// In en, this message translates to:
  /// **'quietMode'**
  String get quietMode;

  /// No description provided for @enableQuietMode.
  ///
  /// In en, this message translates to:
  /// **'enableQuietMode'**
  String get enableQuietMode;

  /// No description provided for @quietModeActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'quietModeActiveDesc'**
  String get quietModeActiveDesc;

  /// No description provided for @quietModeInactiveDesc.
  ///
  /// In en, this message translates to:
  /// **'quietModeInactiveDesc'**
  String get quietModeInactiveDesc;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'endTime'**
  String get endTime;

  /// No description provided for @orderFinished.
  ///
  /// In en, this message translates to:
  /// **'Order continues to be issued'**
  String get orderFinished;

  /// No description provided for @orderFinishedTip.
  ///
  /// In en, this message translates to:
  /// **'If you need to continue posting this task, the system will retain existing applicants.'**
  String get orderFinishedTip;

  /// No description provided for @notNeed.
  ///
  /// In en, this message translates to:
  /// **'Not Need'**
  String get notNeed;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @blockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm block this user'**
  String get blockConfirmTitle;

  /// No description provided for @blockConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Once blocked, the user will not be able to send you any messages. You can unblock them later in Settings → Notification Settings to restore communication.'**
  String get blockConfirmMsg;

  /// No description provided for @blockedUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blockedUsersTitle;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @unblockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock user'**
  String get unblockConfirmTitle;

  /// No description provided for @unblockConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove \"{username}\" from your block list? They will be able to send you messages again.'**
  String unblockConfirmMsg(String username);

  /// No description provided for @blockedListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your block list is empty'**
  String get blockedListEmptyTitle;

  /// No description provided for @blockedListEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked users will appear here'**
  String get blockedListEmptySubtitle;

  /// No description provided for @freePlanLimitPostIdleItems.
  ///
  /// In en, this message translates to:
  /// **'Free plan limited to posting idle items only'**
  String get freePlanLimitPostIdleItems;

  /// No description provided for @itemSelect.
  ///
  /// In en, this message translates to:
  /// **'{total} items selected'**
  String itemSelect(Object total);

  /// No description provided for @confirmMarkSold.
  ///
  /// In en, this message translates to:
  /// **'Are you sure the selected {count} items have been sold?'**
  String confirmMarkSold(Object count);

  /// No description provided for @confirmDelist.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delist the selected {count} items?'**
  String confirmDelist(Object count);

  /// No description provided for @confirmRelist.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to relist the selected {count} items?'**
  String confirmRelist(Object count);

  /// No description provided for @confirmDeleteItems.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to permanently delete the selected {count} items? This action cannot be undone!'**
  String confirmDeleteItems(Object count);

  /// No description provided for @cancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel Selection'**
  String get cancelSelection;

  /// No description provided for @applicantRequirements.
  ///
  /// In en, this message translates to:
  /// **'Applicant requirements'**
  String get applicantRequirements;

  /// No description provided for @applicantRequirementsOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional — helps you find the right applicants'**
  String get applicantRequirementsOptionalHint;

  /// No description provided for @applicantRequirementsNote.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get applicantRequirementsNote;

  /// No description provided for @applicantRequirementsNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Experience/years, skills, tools or materials provided'**
  String get applicantRequirementsNoteHint;

  /// No description provided for @applicantRequirementsAgeMin.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get applicantRequirementsAgeMin;

  /// No description provided for @applicantRequirementsAgeMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get applicantRequirementsAgeMax;

  /// No description provided for @applicantRequirementsAgeRange.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} years old'**
  String applicantRequirementsAgeRange(int min, int max);

  /// No description provided for @applicantRequirementsAgeMinOnly.
  ///
  /// In en, this message translates to:
  /// **'{min}+ years old'**
  String applicantRequirementsAgeMinOnly(int min);

  /// No description provided for @applicantRequirementsAgeMaxOnly.
  ///
  /// In en, this message translates to:
  /// **'Under {max} years old'**
  String applicantRequirementsAgeMaxOnly(int max);

  /// No description provided for @applicantRequirementsAgeRangeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Maximum age must be greater than or equal to minimum age'**
  String get applicantRequirementsAgeRangeInvalid;

  /// No description provided for @applicantRequirementsApplyMismatch.
  ///
  /// In en, this message translates to:
  /// **'Your age/gender does not fully meet the requirements. Your chance of being selected is lower. Continue applying?'**
  String get applicantRequirementsApplyMismatch;

  /// No description provided for @applicantRequirementsNotMet.
  ///
  /// In en, this message translates to:
  /// **'Requirements not met'**
  String get applicantRequirementsNotMet;

  /// No description provided for @applicantRequirementsMet.
  ///
  /// In en, this message translates to:
  /// **'Meets requirements'**
  String get applicantRequirementsMet;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh': {
  switch (locale.countryCode) {
    case 'HK': return L10nZhHk();
   }
  break;
   }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return L10nEn();
    case 'zh': return L10nZh();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
