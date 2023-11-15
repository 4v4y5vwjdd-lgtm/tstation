import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_en.dart';
import 'l10n_zh.dart';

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

  /// Navagation bar description
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homePage;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @taskFee.
  ///
  /// In en, this message translates to:
  /// **'Task Fee'**
  String get taskFee;

  /// No description provided for @blueCircle.
  ///
  /// In en, this message translates to:
  /// **'You must be within the blue circle on the map to apply for this deal'**
  String get blueCircle;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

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
  /// **'Setting'**
  String get setting;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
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

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @keyword.
  ///
  /// In en, this message translates to:
  /// **'Key word'**
  String get keyword;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @specifyRange.
  ///
  /// In en, this message translates to:
  /// **'Specify range'**
  String get specifyRange;

  /// No description provided for @searchLocation.
  ///
  /// In en, this message translates to:
  /// **'Search location'**
  String get searchLocation;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get latest;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @sorting.
  ///
  /// In en, this message translates to:
  /// **'Sorting'**
  String get sorting;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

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
  /// **'Reply'**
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

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @waitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting Payment'**
  String get waitingPayment;

  /// No description provided for @orderTitleAlert.
  ///
  /// In en, this message translates to:
  /// **'At least 5 characters'**
  String get orderTitleAlert;

  /// No description provided for @createDeal.
  ///
  /// In en, this message translates to:
  /// **'Create Deal'**
  String get createDeal;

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

  /// No description provided for @failObtain.
  ///
  /// In en, this message translates to:
  /// **'Failed to obtain'**
  String get failObtain;

  /// No description provided for @permission.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permission;

  /// No description provided for @username15Char.
  ///
  /// In en, this message translates to:
  /// **'Username cannot exceed 15 characters'**
  String get username15Char;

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

  /// No description provided for @miss.
  ///
  /// In en, this message translates to:
  /// **'Miss'**
  String get miss;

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

  /// No description provided for @des800Char.
  ///
  /// In en, this message translates to:
  /// **'Description should not exceed 800 characters'**
  String get des800Char;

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

  /// No description provided for @enter800Area.
  ///
  /// In en, this message translates to:
  /// **'Enter the area'**
  String get enter800Area;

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

  /// No description provided for @zhCH.
  ///
  /// In en, this message translates to:
  /// **'Simpified chinese'**
  String get zhCH;

  /// No description provided for @zhHk.
  ///
  /// In en, this message translates to:
  /// **'Traditional Chinese'**
  String get zhHk;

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
  /// **'In Progress'**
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

  /// No description provided for @callNow.
  ///
  /// In en, this message translates to:
  /// **'Call Now'**
  String get callNow;

  /// No description provided for @dealDetail.
  ///
  /// In en, this message translates to:
  /// **'DEAL Details'**
  String get dealDetail;

  /// No description provided for @doer.
  ///
  /// In en, this message translates to:
  /// **'DEAL Doer'**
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

  /// No description provided for @transactionNumber.
  ///
  /// In en, this message translates to:
  /// **'Transaction Number'**
  String get transactionNumber;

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

  /// No description provided for @doerFinishTip.
  ///
  /// In en, this message translates to:
  /// **'If DEAL doer finished the DEAL press <Done>'**
  String get doerFinishTip;

  /// No description provided for @proposeCancelDeal.
  ///
  /// In en, this message translates to:
  /// **'Propose Cancel DEAL'**
  String get proposeCancelDeal;

  /// No description provided for @cancelDealConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to cancel the DEAL?'**
  String get cancelDealConfirm;

  /// No description provided for @cancelDealRecordTip.
  ///
  /// In en, this message translates to:
  /// **'*Cancelling a DEAL will be recorded in your rating profile'**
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
  /// **'After cancelling the DEAL, its status will be changed to <To Be Applied>'**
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

  /// No description provided for @times.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {once} two {twice} other {{count} times}}'**
  String times(num count);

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

  /// No description provided for @detailResponse.
  ///
  /// In en, this message translates to:
  /// **'Detail Response'**
  String get detailResponse;

  /// No description provided for @disagree.
  ///
  /// In en, this message translates to:
  /// **'Disagree'**
  String get disagree;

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

  /// No description provided for @complainTwiceTip.
  ///
  /// In en, this message translates to:
  /// **'You have already filed 2 complaints about doer not completing, please contact customer support to handle this time.'**
  String get complainTwiceTip;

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

  /// No description provided for @postDeal.
  ///
  /// In en, this message translates to:
  /// **'Post DEAL'**
  String get postDeal;

  /// No description provided for @doDeal.
  ///
  /// In en, this message translates to:
  /// **'Do DEAL'**
  String get doDeal;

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
