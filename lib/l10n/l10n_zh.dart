// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class L10nZh extends L10n {
  L10nZh([String locale = 'zh']) : super(locale);

  @override
  String get price => '价格';

  @override
  String get rewardAmount => '报酬金额';

  @override
  String get orderAmount => '订单金额';

  @override
  String get withinCircle => '此任务必须在地图圈内才可申请';

  @override
  String get location => '任务起点';

  @override
  String get taskMode => '任务模式';

  @override
  String get continuousMode => '持续（可重复接）';

  @override
  String get singleMode => '单次（一次就完）';

  @override
  String get content => '内容';

  @override
  String get around => '约';

  @override
  String get anyLocation => '任何位置';

  @override
  String get notProvided => '没有提供';

  @override
  String get apply => '接任务';

  @override
  String get failDisplay => '未能显示';

  @override
  String get setting => '设定';

  @override
  String get payment => '账目';

  @override
  String get create => '创建';

  @override
  String get allRecords => '全部记录';

  @override
  String get accept => '接受';

  @override
  String get keyword => '关键字';

  @override
  String get category => '类别';

  @override
  String get searchCategory => '搜索分类';

  @override
  String get categoryAndTags => '类别/标签';

  @override
  String get specifyRange => '指定范围';

  @override
  String get filterRange => '任务范围';

  @override
  String get sortNearestToMe => '离我最近';

  @override
  String get distance500m => '500米';

  @override
  String get distance800m => '800米';

  @override
  String get distance1km => '1公里';

  @override
  String get region => '区域';

  @override
  String get sorting => '排序';

  @override
  String get extra => '加码';

  @override
  String get tenK => '万';

  @override
  String get k => '千';

  @override
  String get locNotYetSelected => '尚未选择地点';

  @override
  String get selectedLocation => '已选地点';

  @override
  String get mapSearch => '地图搜寻';

  @override
  String get mapView => '地图';

  @override
  String get photo => '照片';

  @override
  String get title => '标题';

  @override
  String get publish => '确定发布';

  @override
  String get pReply => '回应/协商';

  @override
  String get pComplete => '待完成';

  @override
  String get pRate => '待评价';

  @override
  String get pApply => '待接单';

  @override
  String get pPost => '待发布';

  @override
  String get applying => '申请中';

  @override
  String get orderTitleAlert => '最少5个字';

  @override
  String get required => '必填';

  @override
  String get mapRange800 => '用户要在您选的地点800米范围内才可申请';

  @override
  String get addressNotFound => '找不到地址';

  @override
  String get inputNumber => '请输入数字';

  @override
  String get age => '岁';

  @override
  String get accSettings => '帐号设定';

  @override
  String get username15Char => '用户名称不可多于15个字元';

  @override
  String get username2Char => '用户名称不可少于2个字元';

  @override
  String get usernameNoSpace => '用户名称不得包含空格';

  @override
  String get usernameNoEmoji => '用户名称不得包含表情符号';

  @override
  String get username => '用户名称';

  @override
  String get birth => '生日';

  @override
  String get mr => '先生';

  @override
  String get lastname => '姓氏';

  @override
  String get firstname => '名字';

  @override
  String get validEmail => '请输入有效的电邮地址';

  @override
  String get email => '电邮地址';

  @override
  String get des => '自我介绍';

  @override
  String get userProfUpdated => '个人资料已更新';

  @override
  String get save => '保存';

  @override
  String get changePhoneNo => '更改电话号码';

  @override
  String get changePw => '更改密码';

  @override
  String get apply800Alert => '此任务要在范围内才可申请';

  @override
  String kmToEnterRange(String km) {
    return '您还有 $km Km进入范围';
  }

  @override
  String get kmToEnterRangeHint => '距离正实时更新，当进入范围内「接任务」按钮会自动亮起。';

  @override
  String get inRangeClickToApply => '已进入范围，请点击下方按钮申请';

  @override
  String get close => '关闭';

  @override
  String get language => '语言';

  @override
  String get platformGuide => '平台说明';

  @override
  String get playHow => '玩法';

  @override
  String get logout => '登出';

  @override
  String get en => '英文';

  @override
  String get applied => '已申请';

  @override
  String get searchCountry => '搜寻国家';

  @override
  String get inProgress => '进行中';

  @override
  String get hkd => '港币 HKD';

  @override
  String get editDeal => '编辑任务';

  @override
  String get draft => '储存草稿';

  @override
  String get edit => '更改资料';

  @override
  String get cancelDeal => '任务取消';

  @override
  String get done => '确定完成';

  @override
  String get dealDetail => '订单内容';

  @override
  String get doer => '卖家';

  @override
  String get name => '姓氏称谓';

  @override
  String get phoneNumber => '电话号码';

  @override
  String get createdAt => '创建时间';

  @override
  String get paymentNumber => '付款编号';

  @override
  String get paymentMethod => '付款方式';

  @override
  String get paymentTime => '付款时间';

  @override
  String finishTimeLimit(Object mins) {
    return '$mins分钟后<完成任务>按钮才显示，如$mins分钟内已完成任务可联络买家确认。';
  }

  @override
  String get proposeCancelDeal => '取消订单';

  @override
  String get mysterySellerUnableToComplete => '未能完成';

  @override
  String get cancelDealConfirm => '确定要提出取消合作?';

  @override
  String get cancelDealRecordTip => '*提出取消将会记录在您的个人评级档案';

  @override
  String get no => '否';

  @override
  String get yes => '是';

  @override
  String get afterCancelDealTip => '成功取消合作后，款项将全额退还至您的支付帐户。';

  @override
  String get cancelReasons => '取消原因';

  @override
  String get comment => '详细说明...';

  @override
  String get considerBeforeSubmitting => '请考虑才递交';

  @override
  String get submit => '提交';

  @override
  String get selectReasonException => '请选择原因';

  @override
  String get ratingsRecord => '评级记录';

  @override
  String get proposedReasons => '提出理由';

  @override
  String get detailComment => '详细说明';

  @override
  String get reject => '不接受';

  @override
  String get propose => '提出';

  @override
  String get notComplete => '没有完成';

  @override
  String get rate => '评价';

  @override
  String get haveNo => '没有';

  @override
  String get finishTime => '完成时间';

  @override
  String get confirmTime => '确认时间';

  @override
  String get writeComment => '写下评语...';

  @override
  String get good => '好评';

  @override
  String get mid => '中评';

  @override
  String get bad => '差评';

  @override
  String get cancelApply => '取消申请';

  @override
  String get currentlyNoRecord => '暂时没有任何记录';

  @override
  String get marketTabAcceptTime => '接别人任务';

  @override
  String get marketTabBuyTime => '买别人时间';

  @override
  String get personalInformation => '个人资料';

  @override
  String get privacy => '账号与安全';

  @override
  String get oldPwd => '现有密码';

  @override
  String get newPwd => '新密码';

  @override
  String get confirmPwd => '确认密码';

  @override
  String get otp => '验证码';

  @override
  String get sendOtp => '发送验证码';

  @override
  String get finishImage => '完成相片';

  @override
  String get notCompleteReason => '没有完成理由';

  @override
  String get notCompleteSubmitTip => '请与卖家协商解决才提出没有完成';

  @override
  String get closedDeal => '任务关闭';

  @override
  String get closeTime => '关闭时间';

  @override
  String get failedVerification => '审核失败';

  @override
  String get failedReason => '失败原因';

  @override
  String get completedDeal => '订单完成';

  @override
  String get failedDeal => '订单失败';

  @override
  String get refundTime => '退款时间';

  @override
  String get sureNotComplete => '确定提出没有完成?';

  @override
  String get sureApply => '确定提出申请?';

  @override
  String get sureCancelApply => '确定取消申请任务?';

  @override
  String get cancelApplyTip => '同一任务最多只能申请两次';

  @override
  String get home => '首页';

  @override
  String get search => '搜寻';

  @override
  String get latest => '最新';

  @override
  String get nearby => '附近';

  @override
  String get profile => '户口';

  @override
  String get register => '注册';

  @override
  String get invalidPhoneNumber => '电话号码错误';

  @override
  String get welcome => '欢迎回来';

  @override
  String get help => '帮助';

  @override
  String get proceed => '继续';

  @override
  String get agreeTerms1 => '我已阅读并同意';

  @override
  String get encounteredProblem => '遇到问题?';

  @override
  String get otpLogin => '验证码登入';

  @override
  String get pwdLogin => '密码登入';

  @override
  String get login => '登入';

  @override
  String get agreeTermsValidate => '需阅读并同意协议和政策';

  @override
  String get langSetting => '设置语言';

  @override
  String get newAccReg => '新用户注册';

  @override
  String get pwd => '密码';

  @override
  String get sort => '排序';

  @override
  String get distance => '距离';

  @override
  String get time => '时间';

  @override
  String get area => '区域';

  @override
  String get searchLocation => '搜寻地点';

  @override
  String get confirm => '确定';

  @override
  String get userTitle => '称谓';

  @override
  String get unpublish => '取消发布';

  @override
  String get extraFee => '报酬加码';

  @override
  String get userCloseDeal => '关闭任务';

  @override
  String get ageTitle => '年龄';

  @override
  String get profileMemberBasicUser => '基本用户';

  @override
  String get profileMemberUpgradeChevron => '去升级';

  @override
  String get memberUpgradePageTitle => '用户升级';

  @override
  String get report => '举报';

  @override
  String get share => '分享';

  @override
  String get reportReason => '举报原因';

  @override
  String get reportEvident => '图片证据 (最多三张)';

  @override
  String get noCommentException => '请提供详细说明';

  @override
  String get userInfo => '用户资料';

  @override
  String get registerDate => '注册日期';

  @override
  String get searchResult => '搜寻结果';

  @override
  String get searchUser => '用户';

  @override
  String get searchFilterReset => '重设';

  @override
  String get searchFilterCollapse => '收起';

  @override
  String get searchFilterAny => '不限';

  @override
  String searchResultEmptyForKeyword(String keyword) {
    return '未找到与「$keyword」相关的内容，请换个关键词试试';
  }

  @override
  String searchUserEmptyForKeyword(String keyword) {
    return '未找到与「$keyword」相关的用户，请换个关键词试试';
  }

  @override
  String get searchUserComingSoon => '用户搜索功能即将上线';

  @override
  String get filter => '筛选';

  @override
  String application(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个申请',
      one: '1 个申请',
    );
    return '$_temp0';
  }

  @override
  String get view => '查看';

  @override
  String get viewCurrentAreaOrders => '查看当前区域订单';

  @override
  String get currentAreaOrders => '当前区域订单';

  @override
  String get total => '总共';

  @override
  String get chosenDoer => '您选的卖家';

  @override
  String get selectPaymentMethod => '付款方式';

  @override
  String get selectPaymentMethodException => '请选择付款方式';

  @override
  String get ms => '女士';

  @override
  String get cancel => '取消';

  @override
  String get noConnection => '未连接网络';

  @override
  String get deleteDeal => '删除任务';

  @override
  String get sureDelete => '确定删除任务? 此操作不可被撤销。';

  @override
  String get notLoggedIn => '您尚未登入';

  @override
  String get reason => '原因';

  @override
  String get respond => '作出回应';

  @override
  String get pwdSet => '已设置密码';

  @override
  String get generalFieldException => '请确保资料正确';

  @override
  String get confirmPwdException => '密码不一致';

  @override
  String get pwdRequirement => '密码长度需为6-16个字符';

  @override
  String get pwdSetting => '设置密码';

  @override
  String get networkError => '网络错误';

  @override
  String get enterPhoneNumber => '请先输入电话号码';

  @override
  String get cannotApply => '无法申请';

  @override
  String get cannotApplyTip => '您已两次取消申请或取消合作此任务';

  @override
  String priceLimit(Object price) {
    return '任务金额不得少于$price元';
  }

  @override
  String dealPriceTooHigh(String max) {
    return '任务金额不得超过 $max 元';
  }

  @override
  String get timeout => '操作逾时';

  @override
  String get failedToSearch => '无法搜寻';

  @override
  String get noResult => '没有结果';

  @override
  String get searchResultEmptyTryOtherTypes => '当前筛选条件暂无结果,可尝试切换其他类别';

  @override
  String get pressAgainToQuit => '再按一次退出';

  @override
  String get googleServiceException => 'Google 暂时未能提供服务';

  @override
  String get unknownError => '未知的错误';

  @override
  String get dealWarned => '此任务因未经审核已被管理员警告';

  @override
  String get dealWarnedEdit => '订单违规了去看原因';

  @override
  String get selectLocation => '选择地区';

  @override
  String get extraFeeAmount => '加码金额';

  @override
  String get enterFee => '输入金额...';

  @override
  String get cancelled => '已取消';

  @override
  String get closeDealTip => '关闭后该任务将不能再被申请，此操作不能被撤销。';

  @override
  String get pwdEmpty => '密码不得为空';

  @override
  String get enterPwd => '输入密码';

  @override
  String get completeDeal => '订单完成';

  @override
  String get completionInfo => '完成资料';

  @override
  String get canAddPhoto => '可添加相片';

  @override
  String get contactCs => '联络客服';

  @override
  String get reminded => '已提醒';

  @override
  String get connectToInternet => '请连接网络后继续...';

  @override
  String get failToConnect => '连接失败';

  @override
  String get retry => '重试';

  @override
  String get slowNetwork => '网路缓慢';

  @override
  String get dealer => '买家';

  @override
  String get noDetailComment => '没有详细说明';

  @override
  String get response => '回应';

  @override
  String get waitFor => '等待';

  @override
  String get orderRatings => '订单评级';

  @override
  String get startTime => '开始时间';

  @override
  String get dealerReview => '买家评价';

  @override
  String get doerReview => '卖家评价';

  @override
  String get rComment => '评语';

  @override
  String get noRComment => '没有评语';

  @override
  String get proposeTime => '提出时间';

  @override
  String get dealerNoRespondTip => '若您超时未回应，系统将自动确认订单完成。';

  @override
  String get doerNoRespondTip => '若您超时未回应，系统将自动确认订单失败。';

  @override
  String get dealerWaitingRespondTip => '请耐心等待卖家回应，若卖家超时未回应，系统将自动确认订单失败。';

  @override
  String get doerWaitingRespondTip => '请耐心等待买家回应，若买家超时未回应，系统将自动确认订单完成。';

  @override
  String waitingRespond(Object partner) {
    return '请等待$partner回应';
  }

  @override
  String get doerAgreeNotCompleteTip => '接受代表订单没有完成，因此不会获得订单费';

  @override
  String get dealerAgreeNotCompleteTip => '接受代表您确定订单完成';

  @override
  String get selectRatingException => '请选择评分';

  @override
  String get reviewSubmitted => '已记录评价';

  @override
  String get phoneUpdated => '已更改电话号码';

  @override
  String get pwdUpdated => '已更改密码';

  @override
  String get langUpdated => '已更改语言';

  @override
  String get doerComplete => '接者已完成';

  @override
  String get toBeAccepted => '待接受';

  @override
  String get remindConfirm => '提醒确认';

  @override
  String get cantComplete => '待完成';

  @override
  String get findSomeGoodStuff => '今天想接什么...';

  @override
  String get noMore => '已到底';

  @override
  String get loading => '加载中...';

  @override
  String get pullToLoadMore => '上拉以加载更多';

  @override
  String get favorite => '收藏';

  @override
  String get favorited => '已收藏';

  @override
  String get favoriteScreenTitle => '我的收藏';

  @override
  String get refreshed => '已重新整理';

  @override
  String get profile2 => '我的';

  @override
  String get mapRangeSearch => '任务起点800米范围内才能申请的任务';

  @override
  String get searchDeal => '搜寻任务';

  @override
  String get locationDisabled => '位置权限未开启';

  @override
  String get locationDenied => '位置权限被拒绝';

  @override
  String get enterNewPhone => '输入新电话号码';

  @override
  String get receiveOTP => '您将会收到6位数字的验证码';

  @override
  String get captchaTip => '滑动拼图到对应位置以验证您不是机器人';

  @override
  String get enterOtp => '输入验证码';

  @override
  String get didNotReceive => '没有收到验证码?';

  @override
  String get authFailed => '验证失败';

  @override
  String get incorrectOtp => '验证码错误';

  @override
  String get resend => '重新发送';

  @override
  String get noFavorite => '尚未有收藏';

  @override
  String get inactiveFavorites => '以下任务已失效，将会自动移岀收藏';

  @override
  String get unfavorite => '取消收藏';

  @override
  String get sureToUnfavorite => '确定取消收藏?';

  @override
  String get sureUnpublish => '订单将转为草稿，状态为待发布。';

  @override
  String get selectAll => '全选';

  @override
  String get unpublished => '已取消发布';

  @override
  String get published => '已刊登';

  @override
  String get chooseInterest => '选择兴趣';

  @override
  String maxInterest(Object count) {
    return '最多可选$count项兴趣';
  }

  @override
  String get skip => '略过';

  @override
  String get interest => '兴趣类别';

  @override
  String get keywordEmpty => '请输入关键字';

  @override
  String get post => '发布';

  @override
  String get paymentRecord => '交易记录';

  @override
  String get sellTimeOrder => '卖时间单';

  @override
  String get buyTimeOrder => '买时间单';

  @override
  String jieBAccountPartner(String name) {
    return '接B户: $name';
  }

  @override
  String get pay => '付款';

  @override
  String get receive => '收款';

  @override
  String get refund => '退款';

  @override
  String get deal => '任务';

  @override
  String get reviewPublish => '对方查看先要给您评价，或等3至14天后发布在他的个人档案。';

  @override
  String get goToReview => '立即评价';

  @override
  String get reportSubmitted => '举报已提交';

  @override
  String get reportTip => '我们会尽快跟进，如日需要更多资料会联络阁下';

  @override
  String get cancelTime => '取消时间';

  @override
  String get failedTime => '失败时间';

  @override
  String get dealDeleted => '此任务已被删除';

  @override
  String get publishedDeal => '发布中';

  @override
  String totalApplication(num count) {
    return '申请者共有: $count';
  }

  @override
  String get buyerInformationShort => '买家信息';

  @override
  String get sellerInformationShort => '卖家信息';

  @override
  String get paymentDetails => '款项资料';

  @override
  String get selectDoer => '选择卖家';

  @override
  String get createNewTag => '建立新标签';

  @override
  String maxTags(num count) {
    return '最多可选$count个标签';
  }

  @override
  String get tags => '标签';

  @override
  String get selectedTags => '已选标签';

  @override
  String get searchTag => '搜寻标签...';

  @override
  String get selectTagOrCategory => '选择类别或标签';

  @override
  String get maxTagsException => '标签数量已达上限';

  @override
  String get tagNoSpecialChar => '标签不得包含特殊或表情符号';

  @override
  String get confirmPayment => '确认付款';

  @override
  String get mysteryBuyerGoToStart => '确认开始';

  @override
  String get mysteryAwaitPartnerReviewStatus => '订单完成';

  @override
  String get paymentDetails2 => '预付款资料';

  @override
  String get paymentProcess => '收费细明';

  @override
  String get confirming => '待确认';

  @override
  String get back => '返回';

  @override
  String get dealInactive => '任务已关闭或下架';

  @override
  String get refresh => '立即刷新';

  @override
  String get newVersionDeal => '任务有更新的版本';

  @override
  String get dealerEdited => '买家更改了订单资料';

  @override
  String get cantEdit => '未能编辑';

  @override
  String get userApplying => '任务有用户申请中';

  @override
  String get checkNow => '立即查看';

  @override
  String get turnOnLocation => '请开启定位';

  @override
  String get loginRegister => '登入/注册';

  @override
  String get unregisterPhoneNumber => '未注册的手机号验证通过后将自动注册';

  @override
  String get notification => '消息';

  @override
  String get reviewFirst => '查看前请给对方评价';

  @override
  String get checkAfterReview => '评价对方后您得到此任务的评价会发布在您的个人档案。';

  @override
  String get cannotCancelApply => '无法取消申请';

  @override
  String get selectedAsDoer => '您已经被选中为卖家';

  @override
  String get cannotFinishDeal => '无法完成';

  @override
  String get doerCancelled => '卖家已提出取消合作';

  @override
  String get entire => '全';

  @override
  String get overallRating => '综合评价';

  @override
  String get reviewer => '评价者';

  @override
  String get notSelectedTip => '任务进行中。您目前为待候选人，您可以在此期间取消申请。';

  @override
  String get waitingCandidate => '待候选...';

  @override
  String get dealIsClosed => '任务已关闭';

  @override
  String get noPassword => '尚未设置密码';

  @override
  String get markAllAsRead => '全部已读';

  @override
  String get passwordRule => '密码必须同时包含字母及数字';

  @override
  String get pwdTip => '6-16位密码，同时包含字母和数字';

  @override
  String get serviceFee => '平台费';

  @override
  String get totalAmount => '总共金额';

  @override
  String get refundTip => '款项将于2至5个工作天退回至您的支付帐户。';

  @override
  String get refundAmount => '退款金额';

  @override
  String get refundId => '退款编号';

  @override
  String get cannotCancel => '无法取消合作';

  @override
  String get doerFinished => '卖家已完成任务';

  @override
  String get dealerConfirmed => '买家已确认完成';

  @override
  String get partnerCancelled => '对方已提出取消合作';

  @override
  String get cannotRemind => '无法提醒';

  @override
  String get dealerNotComplete => '买家已提出没有完成';

  @override
  String get goToReply => '前往回应';

  @override
  String get phoneAuth => '手机号码验证';

  @override
  String get pwdAuth => '原密码验证';

  @override
  String get noReview => '尚未有评价';

  @override
  String get orderNotReviewedYet => '该订单未评价';

  @override
  String get cancelSuccess => '成功取消合作';

  @override
  String get contPublishOrClose => '请选择继续发布任务或关闭任务';

  @override
  String get contPublish => '继续发布';

  @override
  String get cannotNotComplete => '无法提出没有完成';

  @override
  String get proposedReasons2 => '提出与协商';

  @override
  String get responseLimit => '回应长度不得少于10个字符';

  @override
  String get disputeReplyHint => '请详述说明内容 (若启用此为陪审团裁决依据)';

  @override
  String get rejectNotCompleteConfirmMsg => '确认不接受和提交的资料无误。';

  @override
  String get commentLimit => '说明长度不得少于10个字符';

  @override
  String get respondNow => '请立即回应';

  @override
  String timeLeft(Object time) {
    return '还剩$time';
  }

  @override
  String get proposer => '提出者';

  @override
  String get you => '您';

  @override
  String get partner => '对方';

  @override
  String get goToSettings => '前往设置';

  @override
  String get cancelledPartner => '被取消者';

  @override
  String get gotCancelled => '被取消';

  @override
  String get orderCancelled => '订单取消';

  @override
  String get proposeCancellation => '提出取消';

  @override
  String get completedDeal2 => '完成';

  @override
  String get cancelDeal2 => '取消';

  @override
  String get failedDeal2 => '失败';

  @override
  String get confirmSubmit => '确认提交';

  @override
  String get requestCsTip => '申请客服审核和调解此任务的争议。 请注意，在过程中客服会与您联系。';

  @override
  String get customerService => '客服调解';

  @override
  String get csProcessing => '客服正在进行审核此任务的争议。';

  @override
  String get csProcessingTip => '在此期间，建议双方协商达成一致，以减少双方的成本和时间。';

  @override
  String get details => '详情';

  @override
  String get noDetail => '没有详细';

  @override
  String get acceptResponse => '接受回应';

  @override
  String get searchArea => '搜寻地区...';

  @override
  String get popularArea => '热门地区';

  @override
  String get currentSelection => '当前选择';

  @override
  String get useCurrentLocation => '使用当前定位';

  @override
  String outOfCountry(Object country) {
    return '您目前不在$country境内';
  }

  @override
  String get balance => '可用余额';

  @override
  String get withdraw => '提现';

  @override
  String get topUp => '增值';

  @override
  String get all => '全部';

  @override
  String get thisMonth => '本月';

  @override
  String get contactCs2 => '联络客服';

  @override
  String get underReview => '审核中';

  @override
  String get inactiveUser => '尚未完成个人资料和认证帐户';

  @override
  String get cannotApply2 => '无法提出申请';

  @override
  String get cannotCreate => '无法创建订单';

  @override
  String get cannotPublish => '无法发布任务';

  @override
  String get all2 => '全';

  @override
  String get popularTags => '热门标签';

  @override
  String get searchTabSpeed => '王牌区';

  @override
  String get instantCash => '极速变现';

  @override
  String get homeFeatureInstantCashSubtitle => '随时随地紧急变现单';

  @override
  String get homeFeatureAceZoneTitle => '王牌专区';

  @override
  String get homeFeatureAceZoneSubtitle => '优质服务 · 信心保证';

  @override
  String get instantCashDialogTitle => '极速变现订单';

  @override
  String get instantCashDialogDescription => '不用见面，不用预约，不受时间地点束缚，随时随地做到该订单，轻松变现。';

  @override
  String get instantCashDialogInstruction => '如您是发布这种类型的订单，请勾选为极速变现订单。';

  @override
  String get instantCashDialogExamplesLabel => '订单例子';

  @override
  String get instantCashDialogExamples => '闲时陪通电话聊天\n雨天即时撑伞接送\n就近紧急小件速送\n临时就近看管物件\n街头临时帮手搭把手\n就近临时占位排队\n即时顺路代买饮品零食\n现场临时协助打理琐事\n短途即时顺路接送\n远程协助资讯查询\n倾听心事舒缓压力\n线上陪伴打气鼓励';

  @override
  String get buyTime => '发布我的需求';

  @override
  String get sellMystery => '发布我可提供的服务';

  @override
  String get online => '线上';

  @override
  String get offline => '线下';

  @override
  String get person => '人';

  @override
  String get enterPrise => '企业';

  @override
  String get welfare => '公益';

  @override
  String get profileMineTabTimeSeller => '收入单';

  @override
  String get profileMineTabTimeBuyer => '付款单';

  @override
  String get profileMineCardActiveOrders => '我接别人的任务';

  @override
  String get profileMineCardPassiveOrders => '我愿意提供的服务';

  @override
  String get profileMineCardPostedTasks => '我发布的需求';

  @override
  String get profileMineCardInvitedExperts => '我买别人服务';

  @override
  String get partnerTaPassiveOrders => 'Ta提供的服务';

  @override
  String get partnerTaPostedTasks => 'Ta发布的需求';

  @override
  String get hourlyWage => '时薪';

  @override
  String get miniDuration => '最低时长';

  @override
  String get maxPeople => '最多人数';

  @override
  String get delete => '删除';

  @override
  String get edit2 => '编辑';

  @override
  String get buyMystery => '发出盲盒任务';

  @override
  String get mysteryArchived => '已关闭';

  @override
  String get noLimit => '无限';

  @override
  String get terminationAccount => '永久注销账号';

  @override
  String get terminationCurrent => '注销当前账号';

  @override
  String get readAndAgree => '已阅读并同意';

  @override
  String get terminationNotice => '注销接不接账号须知';

  @override
  String get terminationNotice2 => '如果您注销账号，请仔细阅读并同意以下注销须知。';

  @override
  String terminationConfirm(String phone) {
    return '將您接不接号的手机号码 $phone 所绑定的账号注销。';
  }

  @override
  String get terminationTip => '注销账号会清空所有信息和数据\n请输入密码确认注销';

  @override
  String get terminationTip2 => '请输入登录密码以确认';

  @override
  String get termination => '注销';

  @override
  String get accountInfo => '账号信息与管理';

  @override
  String get terminationTip3 => '操作后账号信息无法恢复,请谨慎操作';

  @override
  String get registerUser => '注册用户';

  @override
  String get viewUserPlanDetails => '去看计划对比 • 拣错憾一生！';

  @override
  String get planPricePerYearSuffix => ' /年';

  @override
  String get normalPlan => '普通计划';

  @override
  String get vipPlan => '尊享计划';

  @override
  String get introducerPhone => '邀请人手机号码(选填)';

  @override
  String get selectPayment => '选择付款方式';

  @override
  String get goToPay => '去付款';

  @override
  String get tabled => '提交';

  @override
  String get limitTime => '限时选购';

  @override
  String get paymentFailed => '支付失败';

  @override
  String get paymentSuccess => '支付成功';

  @override
  String get paymentSuccessTip => '支付成功！已为您自动登录';

  @override
  String get loadPaymentError => '无法加载支付方式';

  @override
  String get jumpPaymentPage => '正在跳转到支付页面...';

  @override
  String get paymentCancel => '支付已取消';

  @override
  String get createOrderError => '创建支付订单失败，请稍后再试';

  @override
  String get syncingPayment => '正在同步支付结果...';

  @override
  String get paymentProcessed => '支付处理中，请稍后检查账户状态';

  @override
  String get cantPostTip => '现已开启明星专属发布！立即去接明星订单，平台正式上线后将面向所有用户开放。';

  @override
  String get cantApplyTip => '您账户申请已受限制，请联系平台客服了解。';

  @override
  String get cantPostTitle => '暂不支持发布';

  @override
  String get cantApplyTitle => '暂不支持申请';

  @override
  String get postTipTitle => '发布合规提示';

  @override
  String get postTip => '根据国家《电子商务法》规定，本平台仅支持个人用户开展以下活动：\n\n· 销售自产农副产品或家庭手工业产品\n· 提供无需许可的个人便民劳务（如修理、家政等）\n· 进行零星小额交易\n\n请您确认您即将发布的内容是严格属于以上个人行为范畴。';

  @override
  String get postTipConfirm => '我确认并承诺本人为服务提供者，本次发布内容符合上述法律规定的个人豁免情形，信息真实，并愿承担由此产生的一切法律责任。';

  @override
  String get goToPost => '去发布';

  @override
  String get completeOrder => '确认订单完成';

  @override
  String get confirmFailedOrder => '确认订单失败';

  @override
  String get minimumTotal => '最低';

  @override
  String get mysteryHourlyWage => '服务时薪';

  @override
  String hourUnit(int hour) {
    return '$hour小时';
  }

  @override
  String personUnit(int person) {
    return '$person人';
  }

  @override
  String get submitApplication => '提交申请';

  @override
  String cantLess(String amount) {
    return '最低 $amount';
  }

  @override
  String get participants => '参与人数';

  @override
  String get pendingPayment => '待支付';

  @override
  String get cvCenter => '邀请中心';

  @override
  String get inviteReward => '邀请奖赏';

  @override
  String get buyTime2 => '买时间';

  @override
  String get takeTime => '卖时间';

  @override
  String get buyService => '买服务';

  @override
  String get giveMystery => '出售时间盲盒(限发一个)';

  @override
  String get establishMystery => '出售时间盲盒';

  @override
  String get mystery => '盲盒';

  @override
  String get findNewVersion => '发现新版本';

  @override
  String newVersionTip(String version) {
    return '最新版本 $version 可用，请更新以获得最新功能与修复。';
  }

  @override
  String get later => '稍后';

  @override
  String get updating => '立即更新';

  @override
  String get mysteryTitleTip => '自我介绍(10-100)';

  @override
  String get serviceTitleTip => '请输入标题(5-30)';

  @override
  String get minPrice => '最低价格';

  @override
  String get minPriceTip => '请输入价格';

  @override
  String get titleEmptyTip => '标题不能为空';

  @override
  String get defaultUnlimited => '默认无限制';

  @override
  String get hour => '小时';

  @override
  String get editService => '编辑服务';

  @override
  String titleMaxTip(Object count) {
    return '标题不能超过$count个字符';
  }

  @override
  String titleMinTip(Object count) {
    return '标题不能少于$count个字符';
  }

  @override
  String photoWithNumber(Object count) {
    return '照片 (最多$count张)';
  }

  @override
  String get editMystery => '编辑盲盒';

  @override
  String get reward => '报酬';

  @override
  String get quote => '开价';

  @override
  String get purchaseItems => '购买订单';

  @override
  String get purchaseAmount => '购买金额';

  @override
  String get purchaseDuration => '购买时长';

  @override
  String get executionForm => '执行形式';

  @override
  String get executionContent => '执行内容';

  @override
  String get executionContentTip => '请简述您的需求';

  @override
  String get chosePartner => '选择合作者';

  @override
  String get acceptCooperation => '接收合作';

  @override
  String get confirmCooperation => '确认合作开始';

  @override
  String get toBePaidPrepay => '待买家预付';

  @override
  String get waitBuyerConfirm => '待买家确认';

  @override
  String get form => '形式';

  @override
  String get orderNumber => '订单编号';

  @override
  String get serviceDuration => '时长';

  @override
  String get serviceForm => '形式';

  @override
  String get requireTip => '特殊要求 (选填)';

  @override
  String get servicePeoples => '人限';

  @override
  String get noLimit2 => '无限制';

  @override
  String get require => '特殊要求';

  @override
  String get noLimit1 => '无限人数';

  @override
  String peopleCap(Object count) {
    return '$count人上限';
  }

  @override
  String get itemHourlyWage => '订单时薪';

  @override
  String get baseInfo => '基本信息';

  @override
  String get peopleTip => '请输入人数';

  @override
  String get durationTip => '请输入时长';

  @override
  String get applyContentTip => '请填写申请内容';

  @override
  String get amountTip => '请输入金额';

  @override
  String minDurationTip(Object duration) {
    return '至少$duration小时';
  }

  @override
  String get requireHint => '如有特殊时间或条件要求请备注...';

  @override
  String amountCantLess(Object amountStr) {
    return '金额不能低于$amountStr';
  }

  @override
  String get formatError => '格式错误';

  @override
  String maxRequireTip(Object count) {
    return '特殊要求不得多于$count字';
  }

  @override
  String minApplyTip(Object count) {
    return '内容太少，请至少输入$count个字';
  }

  @override
  String maxApplyTip(Object count) {
    return '内容太多，至多输入$count个字';
  }

  @override
  String minParticipantsTip(Object count) {
    return '至少$count人参与';
  }

  @override
  String maxParticipantsTip(Object count) {
    return '最多$count人参与';
  }

  @override
  String limitParticipantsHelper(Object count) {
    return '限制: 1-$count人';
  }

  @override
  String limitDurationHelper(Object count) {
    return '最低$count小时';
  }

  @override
  String get priceDesc => '价格 (高至低)';

  @override
  String get priceAsc => '价格 (低至高)';

  @override
  String get durationDesc => '时长 (高至低)';

  @override
  String get durationAsc => '时长 (低至高)';

  @override
  String get noApplicants => '未有申请者';

  @override
  String get confirmAccept => '确认接受';

  @override
  String get playExplain => '玩法说明';

  @override
  String get mysteryTran => '被动订单';

  @override
  String get dealTran => '任务订单';

  @override
  String get membershipReg => '会员注册';

  @override
  String get cvBizJuryReward => '陪审奖励';

  @override
  String get postSuccess => '发布成功';

  @override
  String get postFailed => '发布失败';

  @override
  String get saveSuccess => '保存成功';

  @override
  String get canceledApply => '您已经取消申请';

  @override
  String get payFailedTip => '支付确认失败，请联系客服';

  @override
  String get acceptCompleteTip => '对方已接受订单完成';

  @override
  String get changeToPending => '任务状态已转为待评价';

  @override
  String get rating => '评级';

  @override
  String get applySuccessTip => '申请提交成功！等待审核';

  @override
  String get applyFailedTip => '申请失败! 未知错误';

  @override
  String get loadFailed => '加载失败';

  @override
  String get withdrawal => '提现';

  @override
  String get completedOrder => '订单完成';

  @override
  String get reviewAccount => '审核账户';

  @override
  String get accountBlockedTitle => '账户被封';

  @override
  String get accountBlockedMainLine => '你的账户已被封锁。';

  @override
  String get accountBlockedDetailPrefix => '详细：';

  @override
  String get accountBannedTip => '您的帐户已被封锁，详细内容如下。如有任何问题，请联络客服。';

  @override
  String get accountBannedTip2 => '您的帐户已被禁用，详细内容如下：';

  @override
  String get known => '知道了';

  @override
  String get cancellationSuccess => '注销成功';

  @override
  String get deleteItem => '删除订单';

  @override
  String get sureDeleteItem => '确定删除订单? 此操作不可被撤销。';

  @override
  String get dealerNoRespondTip2 => '若您超时未回应，系统将自动确认订单完成。';

  @override
  String get doerNoRespondTip2 => '若您超时未回应，系统将自动确认订单失败。';

  @override
  String get dealerWaitingRespondTip2 => '请耐心等待卖家回应，若卖家超时未回应，系统将自动确认订单失败。';

  @override
  String get doerWaitingRespondTip2 => '请耐心等待买家回应，若买家超时未回应，系统将自动确认订单完成。';

  @override
  String get doerAgreeNotCompleteTip2 => '接受代表订单没有完成，因此不会获得订单费';

  @override
  String get dealerAgreeNotCompleteTip2 => '接受代表您确定订单完成';

  @override
  String get emptyChatTip => '暂无聊天记录, 快去打个招呼吧';

  @override
  String get contact => '联络对方';

  @override
  String get timeTran => '返回时间交易';

  @override
  String get returnIdleGoods => '返回闲置物品';

  @override
  String get playMystery => '玩盲盒';

  @override
  String get publishDealZoneLabel => '选择专区';

  @override
  String get searchDealCategoryFilter => '专区';

  @override
  String get searchType => '搜寻类型';

  @override
  String get searchTypeAcceptTime => '接任务';

  @override
  String get searchTypeBuyTime => '买时间';

  @override
  String get failedOrder => '订单失败';

  @override
  String get acceptNotCompleted => '对方已接受没有完成';

  @override
  String get changedToFailed => '订单状态已转为订单失败';

  @override
  String get camera => '拍照';

  @override
  String get gallery => '从相册选择';

  @override
  String fileTooLarge(Object size) {
    return '图片大小不能超过${size}MB';
  }

  @override
  String get searchDealTip => '搜寻任务单适用';

  @override
  String get sureUnpublish2 => '如有申请者所有将失效';

  @override
  String fromHour(Object count) {
    return '$count小时起';
  }

  @override
  String get sendMessage => '发信息';

  @override
  String get orderNotification => '订单';

  @override
  String get chatMessage => '聊天';

  @override
  String get systemNotification => '通知';

  @override
  String get mysteryPostTip => '每位用户仅可发布一个盲盒，请认真填写自我介绍。如需多笔订单或卖时间，请至【我想卖自己时间】创建专属被动订单。';

  @override
  String get mysteryApplyPrivacyBanner => '提交后内容将保密，待卖家确认接单，和您确认开始后，卖家方可查看盲盒任务内容。';

  @override
  String get submitMysteryTask => '提交盲盒任务';

  @override
  String get mysteryDetailPrivacyBanner => '盲盒任务内容保密，待卖家确认接单，和您确认开始后，卖家方可查看内容。';

  @override
  String get mysterySelectPartnerPrivacyBanner => '盲盒任务内容保密，待您确认接单，和买家确认开始后，方可查看内容。';

  @override
  String get mysteryPublisherPassiveCardPrivacyBanner => '盲盒任务内容保密，待买家确认开始后即可查看。';

  @override
  String get favoriteSuccess => '收藏成功';

  @override
  String get favoriteFailed => '收藏失败';

  @override
  String get unFavoriteSuccess => '取消收藏成功';

  @override
  String get unFavoriteFailed => '取消收藏失败';

  @override
  String get hadAccept => '您已接受';

  @override
  String get sureCancelApply2 => '确定取消申请?';

  @override
  String get myWallet => '我的余额';

  @override
  String get withdrawAmountTip => '输入提现金额';

  @override
  String get withdrawAmountTip2 => '请输入提现金额';

  @override
  String get validAmountTip => '请输入有效金额';

  @override
  String get minAmountTip => '提现金额必须大于0';

  @override
  String minBalanceTip(Object amount) {
    return '最少成功提现$amount元';
  }

  @override
  String get noBalanceTip => '余额不足';

  @override
  String get withdrawFee => '提现费';

  @override
  String get finalAmount => '最终收款金额';

  @override
  String bankAndAccount(Object account_num, Object bankName) {
    return '收款银行: $bankName (户口尾号 $account_num)';
  }

  @override
  String get withdrawSuccess => '提现成功';

  @override
  String get confirmWithdraw => '确认提现';

  @override
  String get idVerify => '身份验证';

  @override
  String get identityVerifyIncomplete => '未認證';

  @override
  String get idFullNameTip => '身份证英文全名';

  @override
  String get idFullNameHint => '英文全名例: CHAN Siu Ming';

  @override
  String minCharacters(Object count) {
    return '至少$count个字符';
  }

  @override
  String get idNumberTip => '身份证号码';

  @override
  String get idNumberHint => '例如: A1234567';

  @override
  String get idNumberValid => '请输入正确的香港身份证格式（如：A1234567）';

  @override
  String get idFrontImage => '身份证正面';

  @override
  String get idFrontImageValid => '请添加身份证正面图片';

  @override
  String get idFrontImageTip => '请上传身份证正面照片(支持格式: JPG， PNG， 最大: 5MB)';

  @override
  String get emailTip => '电邮地址';

  @override
  String get emailHint => '请输入电子邮件地址';

  @override
  String get emailValid => '请输入有效电邮';

  @override
  String get bankName => '银行户口名称: ';

  @override
  String get bankName2 => '银行名称';

  @override
  String get otherBankNameTip => '自定义银行名称';

  @override
  String get otherBankNameHint => '请输入银行名称';

  @override
  String get bankCode => '银行代码';

  @override
  String get bankCodeHint => '请输入3位银行代码';

  @override
  String get bankCodeValid => '必须为3位数字';

  @override
  String get branchCode => '分行代码';

  @override
  String get branchCodeTip => '请输入3位分行代码';

  @override
  String get bankAccount => '银行户口号码';

  @override
  String get bankAccountTip => '请输入银行户口号码';

  @override
  String get bankAccountValid => '必须为7-12位数字';

  @override
  String get fpsAccount => '转数快(手机号码)';

  @override
  String get fpsAccountTip => '请输入FPS手机号码';

  @override
  String get submitData => '提交资料';

  @override
  String get bankSelectTip => '请选择银行';

  @override
  String get buildWithdraw => '建立提现';

  @override
  String get reviewYourData => '请在提交前仔细查看您的资料。';

  @override
  String get bankInfo => '银行信息';

  @override
  String get settingReceive => '设置收款资料';

  @override
  String get closeItem => '关闭订单';

  @override
  String get closeItemTip => '关闭后该订单将不能再被申请，此操作不能被撤销。';

  @override
  String get itemInactive => '订单已关闭或下架';

  @override
  String get auditingTip => '资料审核中,请耐心等待...';

  @override
  String get returnEdit => '返回编辑';

  @override
  String get asked => '询问';

  @override
  String get chatHistory => '聊天记录';

  @override
  String get itemFinishedChatTip => '订单已完成，无法继续发送消息';

  @override
  String get csProcessing2 => '客服正在进行审核此订单的争议';

  @override
  String get contactCs2Tip => '申请客服重新审核此账户。请注意，在过程中客服会与您联系。';

  @override
  String get receivingAccount => '收款户口';

  @override
  String get reportResult => '举报结果';

  @override
  String get reportInfo => '举报资料';

  @override
  String get verificationResult => '审核结果';

  @override
  String get pendingVerification => '等待审核';

  @override
  String get showActualAge => '显示实际年龄';

  @override
  String get showRangeAge => '显示年龄范围';

  @override
  String get cannotModifyTip => '您已通过实名认证，无法修改该资料。';

  @override
  String get settingBank => '收款户口';

  @override
  String get cannotVerifyBank => '无法认证银行信息';

  @override
  String get cannotVerifyBankTip => '未通过身份验证无法银行信息';

  @override
  String get gotoVerify => '去认证';

  @override
  String get ageShowModel => '年龄显示方式';

  @override
  String get verify => '审核中';

  @override
  String get confirmed => '已认证';

  @override
  String get jiebActivatedBadgeTip => '接B已激活';

  @override
  String get rejected => '已驳回';

  @override
  String get selfie => '个人近照';

  @override
  String get rejectedTip => '审核未通过，请重新填写';

  @override
  String rejectedTip2(Object rejectReason) {
    return '审核未通过: $rejectReason';
  }

  @override
  String get selfieTip => '个人近照用途说明';

  @override
  String get selfieTip2 => '照片仅用于需线下见面的交易，约见面时供双方核对身份，不会公开。';

  @override
  String get selfieTip3 => '保障双方安全：如见面交易、上门服务等，若容貌不符请提高警觉或终止交易。';

  @override
  String get selectDob => '选择出生日期';

  @override
  String get dateOfBirth => '出生日期';

  @override
  String get selectDobTip => '请选择出生日期';

  @override
  String get male => '男';

  @override
  String get female => '女';

  @override
  String get gender => '性别';

  @override
  String get selfiePostTip => '请上传个人近照';

  @override
  String get confirmedSubmit => '确认提交';

  @override
  String get returnSubmit => '重新提交';

  @override
  String get bankVerifyConfirmedTip => '您已通过验证，如需修改请重新提交';

  @override
  String get bankVerifyConfirmed => '银行账户已通过验证';

  @override
  String get verifyNCollection => '认证与收款';

  @override
  String get cvCenter2 => '贡献值中心';

  @override
  String get cv => '贡献值';

  @override
  String get totalCv => '看总贡献值';

  @override
  String get reviewBound => '评价奖励';

  @override
  String get cvHistoryTabTrade => '交易';

  @override
  String get cvHistoryTabReview => '评价';

  @override
  String get cvHistoryTabReward => '奖励';

  @override
  String get goodReviewBound => '好评奖励';

  @override
  String get verifyTip => '为了保障交易安全，请先完成身份认证。';

  @override
  String get juryDisputeConfirmTitle => '启动陪审团裁决';

  @override
  String get juryDisputeConfirmMsg => '即将进入陪审裁决程序，本争议将交由陪审员投票判定，结果一经产生即为最终裁定，不得异议或撤销。';

  @override
  String get juryEscalationSectionTitle => '仍无法协商一致？';

  @override
  String get juryEscalationSectionHint => '若双方争议未能自行解决，可申请陪审团裁决。平台将随机抽取五位陪审员审理案件并作出判决，全程公平公正。双方身份不会披露予陪审员，相关资料亦严格保密。';

  @override
  String get juryEscalationActionLabel => '申请陪审裁决';

  @override
  String get juryPartyConsentActionTitle => '陪审团介入确认';

  @override
  String get juryPartyConsentBadNotice => '无法载入请求资料，请返回通知列表重试。';

  @override
  String get juryPartyConsentDecline => '放弃争议';

  @override
  String get juryPartyConsentAccept => '接受陪审';

  @override
  String get juryPartyConsentRequestedToast => '已向对方发起确认';

  @override
  String get juryPartyConsentAcceptedNavigateHint => '陪审已开始';

  @override
  String get juryPartyConsentDeclinedDone => '已确认';

  @override
  String get juryPartyConsentOrderTitleLabel => '订单资料';

  @override
  String get juryPartyConsentScreenBody => '对方已申请由平台陪审团介入本订单争议之裁决，若接受将进入陪审裁决程序，本争议将交由陪审员投票判定，结果一经产生即为最终裁定，不得异议或撤销。';

  @override
  String get juryPartyConsentJuryFaqLink => '陪审团说明>';

  @override
  String get juryPartyConsentDeclineDialogTitle => '确认放弃争议';

  @override
  String get juryPartyConsentAcceptDialogTitle => '确认接受陪审';

  @override
  String get juryPartyConsentAcceptSupplementHint => '如需补充证明，此为最终提交资料';

  @override
  String get jurySupplementPhotosCaption => '补充图片（选填，最多 2 张）';

  @override
  String get jurySupplementSubmitConfirmMsg => '此为最终提交资料，提交后无法修改，是否确认提交？';

  @override
  String get juryPartyConsentDeclineMsgDoer => '您确认放弃争议，订单即视作未完成，您将得不到报酬。';

  @override
  String get juryPartyConsentDeclineMsgBuyer => '您确认放弃争议，订单即视作完成，不予退款。';

  @override
  String get juryPartyConsentTimeRemaining => '回应期限：';

  @override
  String get juryPartyConsentTimeoutSettled => '超时未回应，已自动结案';

  @override
  String get juryPartyConsentAlreadyResolved => '此确认已处理，无需再次回应。';

  @override
  String get juryStatusRecruiting => '招募陪审员中';

  @override
  String get juryStatusVoting => '投票进行中';

  @override
  String get juryStatusClosed => '已结案';

  @override
  String get juryResultDealerWins => '多数裁定：买家胜';

  @override
  String get juryResultApplicantWins => '多数裁定：卖家胜';

  @override
  String juryCvRewardCongrats(int points) {
    return '恭喜您！您的投票与裁定一致，获得 $points 贡献值。';
  }

  @override
  String get juryCvRewardVoteMismatch => '投票结果与胜诉方未能一致，此次无法获得贡献值。';

  @override
  String get juryVoteDealer => '裁定买家胜';

  @override
  String get juryVoteApplicant => '裁定卖家胜';

  @override
  String get juryVoteSubmit => '提交投票';

  @override
  String get juryVoteCvHint => '请审慎投票，投票结果与胜方一致即可获取贡献值。';

  @override
  String get juryVoted => '您已投票';

  @override
  String get juryWaitingVoteResult => '等待投票结果中';

  @override
  String get juryTaskTitleLabel => '订单标题：';

  @override
  String get juryTaskDescLabel => '任务描述：';

  @override
  String get jurySectionCompletionHeading => '完成凭证（卖家提供）';

  @override
  String get juryCompletionPhotosLabel => '相片';

  @override
  String get juryCompletionDescLabel => '完成描述';

  @override
  String get jurySectionTimelineHeading => '争议双方时间线';

  @override
  String get juryVoteCountdownIntro => '请于限时内投票，逾期视为自动放弃本次陪审。';

  @override
  String juryVoteCountdownLine(String time) {
    return '倒数：$time';
  }

  @override
  String get juryVoteDeadlinePassed => '投票时限已过，无法再提交投票。';

  @override
  String get juryExpand => '展开';

  @override
  String get juryCollapse => '收起';

  @override
  String get juryVoteConfirmTitle => '确认投票';

  @override
  String juryVoteConfirmBody(String party) {
    return '您已选择【$party】方胜诉，提交后无法修改，是否确认？';
  }

  @override
  String get juryVoteConfirmButton => '确认';

  @override
  String get juryVoteReasonLabel => '投票理由';

  @override
  String get juryVoteReasonHint => '请填写 20–100 字（必填）';

  @override
  String get juryVoteReasonTooShort => '投票理由须至少 20 字';

  @override
  String get juryVoteReasonTooLong => '投票理由不可超过 100 字';

  @override
  String get juryCaseTitle => '陪审案件';

  @override
  String juryJurorCaseIntro(int points) {
    return '请秉持公正客观之态度审理案件。请在限时内投票，若投票结果与最终胜出方一致，即可获得$points贡献值。';
  }

  @override
  String get juryPartyCaseAppBarTitle => '陪审进度';

  @override
  String get juryPartyCasePendingCounterpartyTitle => '等待对方确认';

  @override
  String get juryPartyCasePendingCounterpartyBody => '您已申请平台陪审团介入判决，现在等待对方在限时内确认接受。若对方不接受，即视为他放弃争议。';

  @override
  String get juryPartyCasePendingYourConsentTitle => '请您确认陪审';

  @override
  String get juryPartyCasePendingYourConsentBody => '对方已发起陪审介入确认，请您通过系统通知或「消息」打开相关提醒，在期限内选择「接受」或「不接受」。您可下拉刷新本页状态。';

  @override
  String get juryPartyCaseEmptyProgressBody => '暂无陪审进度';

  @override
  String get juryPartyCaseMetricJurorsCaption => '陪审员招募';

  @override
  String get juryPartyCaseMetricVotesCaption => '投票进度';

  @override
  String juryCaseCompletedAt(String time) {
    return '案件完成时间：$time';
  }

  @override
  String get juryInviteActionTitle => '陪审员邀请';

  @override
  String juryInviteCaseNo(String caseNo) {
    return '案件编号：$caseNo';
  }

  @override
  String juryInviteBodyLine1(int points) {
    return '邀请阁下担任陪审员，审核争议订单。若投票结果与最终胜出方一致，即可获得$points贡献值。请秉持公正客观之态度审理案件。';
  }

  @override
  String get juryInviteRewardRulesTitle => '贡献值发放规则：';

  @override
  String get juryInviteRewardRulesBody => '为杜绝随意投票，仅投票结果与最终胜诉方一致的陪审员，方可获得贡献值奖励。';

  @override
  String get juryInviteBodyLine2 => '请于倒数时限内确认是否参与本次陪审。';

  @override
  String get juryInviteExampleCaption => '举例说明：';

  @override
  String get juryInviteExampleBody => '5位陪审员投票，3票投甲方、2票投乙方，由甲方胜诉。只有投甲方的3位陪审员可获得贡献值。';

  @override
  String juryInviteCountdown(String time) {
    return '回应期限：$time';
  }

  @override
  String get juryInviteDecline => '放弃';

  @override
  String get juryInviteAcceptConfirmTitle => '确认接受';

  @override
  String get juryInviteAcceptConfirmMsg => '确认参与本次陪审？接受后请于时限内完成审阅与投票。';

  @override
  String get juryInviteDeclineConfirmTitle => '确认放弃';

  @override
  String get juryInviteDeclineConfirmMsg => '确认放弃此次陪审邀请？放弃后将无法再接受本邀请。';

  @override
  String get juryInviteBadNotice => '无法解析邀请信息';

  @override
  String get juryInviteAlreadyResponded => '您已回复过此陪审邀请，无需再次操作。';

  @override
  String get juryInviteEnteringCase => '正在进入陪审案件…';

  @override
  String get juryInviteExpired => '该陪审邀请已过期。';

  @override
  String get juryInviteDeclined => '已放弃';

  @override
  String get juryProfileDutyTitle => '我的陪审案件';

  @override
  String juryProfileDutyVoteCountdown(String time) {
    return '投票剩余：$time';
  }

  @override
  String get juryProfileDutyRecruiting => '陪审员招募中，请稍候进入投票';

  @override
  String get juryProfileDutyNotVoted => '您尚未投票，请点击进入阅读案件并投票';

  @override
  String get juryProfileDutyVoteDeadlinePassed => '投票时限已过，您尚未投票';

  @override
  String get juryProfileDutyVoted => '已投票，等待裁决结果';

  @override
  String get juryProfileDutyTapToOpen => '点击进入阅读案件并投票';

  @override
  String get juryCaseAlreadyOpenNavigate => '已有进行中的陪审案件，已为您打开';

  @override
  String get juryPartyCaseIntro => '陪审员将秉持公平公正原则进行投票，双方身份均会隐藏，所有资料严格保密。';

  @override
  String get juryPartyCaseDisputedItemsCaption => '争议双方时间线';

  @override
  String get juryPartyCaseTaskTitleCaption => '订单标题：';

  @override
  String get juryPartyCaseApplicationContentCaption => '服务内容';

  @override
  String get juryPartyCaseApplicationRequireCaption => '服务要求';

  @override
  String juryPartyProgressRecruiting(int accepted, int target, int pending) {
    return '已接受陪审员：$accepted / $target · 待回复邀请：$pending';
  }

  @override
  String juryPartyProgressVoting(int votes, int target) {
    return '已收投票：$votes / $target';
  }

  @override
  String get juryRoleDealerShort => '买家';

  @override
  String get juryRoleApplicantShort => '卖家';

  @override
  String get juryRolePartyShort => '一方';

  @override
  String juryEvidenceTimelineLine(String role, String time) {
    return '$role · $time';
  }

  @override
  String get juryEvidenceNoTimeline => '暂无协商记录。';

  @override
  String get juryEvidenceNoCompletionExtras => '暂无完成图片或说明。';

  @override
  String get meetingTip => '若为面交请买家设定见面时间，到约定见面时间，系统会自动显示对方近照及验证码，供双方核对身份。';

  @override
  String get setMeetingTime => '预约时间';

  @override
  String get waitMeeting => '等待买家设定见面时间';

  @override
  String get completeVerify => '完成认证';

  @override
  String get completedVerify => '已完成认证';

  @override
  String get cancelMeeting => '取消预约';

  @override
  String get cancelMeetingTip => '确定要取消本次见面吗？';

  @override
  String get cancelledMeeting => '已取消本次预约';

  @override
  String leftTime(Object time) {
    return '还剩 $time 次';
  }

  @override
  String leftModify(Object time) {
    return '提交后还剩下$time次修改';
  }

  @override
  String get modifyTime => '双方各有 2 次变更/取消预约的权利';

  @override
  String get confirmMeeting => '确认预约';

  @override
  String get meetingSuccess => '预约成功';

  @override
  String get modifyMeeting => '修改见面时间';

  @override
  String get setMeetingDate => '设定见面日期';

  @override
  String get setMeetingTime2 => '设定见面时间';

  @override
  String get yourVerifyCode => '您的验证码 (提供给对方)';

  @override
  String get inputPartnerCode => '请输入对方手机显示的 4 位验证码';

  @override
  String get orderUpdatedTip => '订单状态已更新，操作已取消';

  @override
  String get canceledMeetingTip => '对方已取消之前的预约，请重新商议时间';

  @override
  String get resetMeeting => '重新预约时间';

  @override
  String get next => '下一步';

  @override
  String get verifyOther => '双方身份核对';

  @override
  String get verifySuccess => '身份核对成功';

  @override
  String get cancelTimeExhausted => '取消次数已用完';

  @override
  String meetingTimeLock(Object timeStr) {
    return '预约时间$timeStr前，不可更改或取消';
  }

  @override
  String get cantCompletedOrder => '未完成订单';

  @override
  String get verifyCodeFailed => '验证码不匹配，请重新核对';

  @override
  String get cantCompletedOrderTip => '无法完成订单, 请先完成面交验证';

  @override
  String get cantCancel => '无法取消';

  @override
  String get errorRetry => '错误, 请重试';

  @override
  String get modifyCancelMeeting => '修改/取消预约';

  @override
  String meetupAutoRestoreTip(Object timeStr) {
    return '约定时间满$timeStr，对方未到场，按钮自动恢复。';
  }

  @override
  String durationMinutes(num count) {
    return '$count分钟';
  }

  @override
  String durationHours(num count) {
    return '$count小时';
  }

  @override
  String lockTimeWarningTitle(Object timeStr) {
    return '距离预约时间不足$timeStr，将无法修改或取消，需输入密码确认。';
  }

  @override
  String get distributing => '发放中';

  @override
  String qualifiedMissionPeriodBuySellLine(int buyCompleted, int buyRequired, int sellCompleted, int sellRequired) {
    return '倒数期内：买时间 $buyCompleted/$buyRequired | 卖时间 $sellCompleted/$sellRequired';
  }

  @override
  String get qualifiedMissionActivateGuide => '激活说明';

  @override
  String get qualifiedMissionActivateTitle => '激活接B奖励';

  @override
  String get qualifiedMissionRemainingCountdownEmpty => '还剩0秒';

  @override
  String get qualifiedMissionPostAppJiebPendingLine1 => '激活接B奖励 已完成';

  @override
  String get qualifiedMissionPostAppJiebPendingLine2 => '待怀疑人生计划达标';

  @override
  String get qualifiedMissionPreOpenHint => '激活接B将在测试版启动后立即开始倒计时7日';

  @override
  String get myCV => '我的贡献值';

  @override
  String get paying => '支付中';

  @override
  String get balance2 => '余额';

  @override
  String get toKnown => '去了解';

  @override
  String get invalidRefer => '无效邀请人';

  @override
  String get invalidReferTip => '该邀请人的手机号码无效，是否继续注册';

  @override
  String get postTip2 => '时间交易测试版即将开始，睇熟玩法，冲刺激活接B！留意随时启动！';

  @override
  String get afterAddTo => '后加至';

  @override
  String get gift => '驿站礼物';

  @override
  String homeAnnouncementCountdownDhms(String days, String hours, String minutes, String seconds) {
    return '$days天$hours时$minutes分$seconds秒';
  }

  @override
  String homeAnnouncementCountdownHms(String hours, String minutes, String seconds) {
    return '$hours时$minutes分$seconds秒';
  }

  @override
  String homeAnnouncementCountdownMs(String minutes, String seconds) {
    return '$minutes分$seconds秒';
  }

  @override
  String homeAnnouncementCountdownS(String seconds) {
    return '$seconds秒';
  }

  @override
  String get myWalletInfo => '我的收款户口';

  @override
  String get transTime => '提现申请';

  @override
  String get transType => '交易类型';

  @override
  String get transDetail => '提现详情';

  @override
  String get taxFee => '税费';

  @override
  String get finalReceivedAmount => '最终到账金额';

  @override
  String get withdrawSummary => '交易总结';

  @override
  String get transStatus => '提现状态';

  @override
  String get withdrawNo => '提现编号';

  @override
  String get paid => '已支付';

  @override
  String get withdrawAmount => '提现金额';

  @override
  String get selfiePrivacyTipPart1 => '基于私隐保护，查看对方近照只可';

  @override
  String get selfiePrivacyTipHighlight => '睇一次';

  @override
  String get selfiePrivacyTipPart2 => '。用以核实订单本人身份，保障交易安全。';

  @override
  String get toViewSelfie => '去看近照';

  @override
  String get orderContent => '订单资料';

  @override
  String get mysterySellerVoluntaryFailConfirm => '未能完成盲盒任务将视作任务失败，将记入评级档案，请输入密码确认。';

  @override
  String get acceptFailed => '此交易因未經審核而不能接受任何申請';

  @override
  String get cannotWechat => '無法打開微信';

  @override
  String get contact2 => '联络';

  @override
  String afterCompleted(Object time) {
    return '若 $time 内未确认，系统将自动确认完成订单';
  }

  @override
  String get registeredOnWebOnly => '此电话号码已被禁止注册';

  @override
  String get maxInputLimit => '最多只能输入1000个字';

  @override
  String get accountNo => '户口号码';

  @override
  String get settlement => '结算日期';

  @override
  String get membershipFee => '用户年费';

  @override
  String get membershipExpiredMessage => '您的用户年期已届满，需续缴年费方可继续使用。';

  @override
  String get toRenewal => '去续期';

  @override
  String get friendlyReminder => '温馨提示';

  @override
  String get idleMarketTabSearch => 'Search items';

  @override
  String get idleMarketRecentSearch => '最近搜寻';

  @override
  String get idleMarketClearRecent => '清空';

  @override
  String get idleMarketDetailComingSoon => '物品详情开发中';

  @override
  String get idleMarketSearchEmpty => '没有找到相关闲置物品';

  @override
  String get idleMarketSortItemPrice => '物品价格';

  @override
  String get idleMarketSortPublishTime => '发布时间';

  @override
  String get idleMarketFilterIdentity => '用户认证';

  @override
  String get idleMarketFilterVerified => '已认证';

  @override
  String get idleMarketFilterUnverified => '未认证';

  @override
  String get idleMarketFilterNotVerified => '未实名';

  @override
  String get idleMarketItemDetail => '物品详情';

  @override
  String get idleMarketDescription => '详细描述';

  @override
  String get idleMarketContact => '联系方式';

  @override
  String get idleMarketSellerVerified => '用户已认证';

  @override
  String get idleMarketSellerUnverified => '用户未认证';

  @override
  String get idleMarketNoDescription => '暂无描述';

  @override
  String get idleMarketNoContact => '暂无联系方式';

  @override
  String get noRelatedItems => '暂无相关物品';

  @override
  String get noMoreData => '没有更多数据了';

  @override
  String get delist => '下架';

  @override
  String get relist => '重新上架';

  @override
  String get postItem => '刊登物品';

  @override
  String get publishing => '刊登中';

  @override
  String get soldOut => '已售出';

  @override
  String get delisted => '已下架';

  @override
  String get idleGoodsHome => '物品首页';

  @override
  String get searchItems => '搜尋物品';

  @override
  String get timeTrade => '時間交易';

  @override
  String get editItem => '编辑物品';

  @override
  String get postItem2 => 'Post Item';

  @override
  String get contactInfo => '联系方式';

  @override
  String get uploadImageRequired => '请至少上传一张物品图片';

  @override
  String get idleGoodsNavLine1 => '闲置';

  @override
  String get idleGoodsNavLine2 => '物品';

  @override
  String get timeTradingNavLine1 => '时间';

  @override
  String get timeTradingNavLine2 => '买卖';

  @override
  String get withdrawMessage => '提现讯息';

  @override
  String balanceDeductMessage(String amount) {
    return '续年费 $amount 将由您的余额自动扣缴，请确认。';
  }

  @override
  String get processing => '处理中';

  @override
  String get wantToGo => '想去边？';

  @override
  String get idleGoods => '闲置物品';

  @override
  String get timeTrading => '时间买卖';

  @override
  String get activateTimeTradingAccount => '开通时间买卖';

  @override
  String get myTimeTrading => '我的时间买卖';

  @override
  String get changeBoundPhone => '修改绑定手机号';

  @override
  String get phoneUpdateTip => '若手机号已更换，请及时同步更新';

  @override
  String get timeTradingSubtitle => '时间变现，价值共创';

  @override
  String get idleGoodsSubtitle => '二手流转，物尽其用';

  @override
  String get idleGoodsMarketplace => '闲置物品买卖';

  @override
  String get confirmMarkAsSold => '确认标记为已售出';

  @override
  String get markAsSoldWarning => '确认出售后就不能更改资料，出售记录可在您的个人档案查看。';

  @override
  String get forSale => '出售';

  @override
  String get taskCenter => '任务中心';

  @override
  String get condition => '物品状况';

  @override
  String get selectCondition => '请选择物品状况';

  @override
  String get forFree => '免费';

  @override
  String get deliveryMethod => '交收方式(选填)';

  @override
  String get deliveryHint => '地区/地铁站/邮寄';

  @override
  String get forSaleCapsule => '出售';

  @override
  String get forFreeCapsule => '免费赠送';

  @override
  String get deliveryMethod2 => '交收方式';

  @override
  String get deleteItemTitle => '确定删除此物品吗？';

  @override
  String get deleteItemWarning => '该操作确认后无法撤回！';

  @override
  String get orderHasBeenCanceled => '该订单已被取消';

  @override
  String get loginToView => '登录查看';

  @override
  String get listingBlindBoxTitle => '物品刊登盲盒大奖';

  @override
  String get listingBlindBoxWebTitle => '抽盲盒';

  @override
  String get listingBlindBoxProgressLink => '挑战玩法/进度';

  @override
  String get listingBlindBoxApprovedCount => '累计刊登中(审核通过)';

  @override
  String listingBlindBoxPassedLevels(int passed, int total) {
    return '已通过 $passed/$total 关';
  }

  @override
  String get listingBlindBoxPassedPrefix => '已通';

  @override
  String get listingBlindBoxPassedSuffix => '关';

  @override
  String get listingBlindBoxGoDraw => '去开盲盒';

  @override
  String get listingBlindBoxInProgress => '通关中';

  @override
  String get listingBlindBoxAllCleared => '已全部通关';

  @override
  String get escortReservationFunction => '护航预约功能';

  @override
  String get refundFailed => '退款失败';

  @override
  String get totalEarned => '累计变现';

  @override
  String get checkPayment => '查看账目';

  @override
  String get dragTip => '长按图片可左右拖拽调整顺序';

  @override
  String get notificationSettings => '通知设置';

  @override
  String get receivePushNotifications => '接收推送通知';

  @override
  String get receivePushDesc => '关闭后您将不会收到任何设备的Push提醒';

  @override
  String get quietMode => '免打扰模式';

  @override
  String get enableQuietMode => '开启免打扰时段';

  @override
  String get quietModeActiveDesc => '在设置时段内将不会收到推送';

  @override
  String get quietModeInactiveDesc => '未设置，全天接收通知';

  @override
  String get endTime => '结束时间';

  @override
  String get orderFinished => '订单完成，要重新发布需求？';

  @override
  String get orderFinishedTip => '系统将复制本订单内容建立全新需求，原有申请者会为您保留。';

  @override
  String get notNeed => '不需要';

  @override
  String get block => '封锁';

  @override
  String get blockConfirmTitle => '确认封锁此用户';

  @override
  String get blockConfirmMsg => '一旦封锁该用户，对方将无法再发送任何消息给您。日后若想解锁恢复沟通，可前往「设置」→「通知设置」内操作解锁。';

  @override
  String get blockedUsersTitle => '封锁管理';

  @override
  String get unblock => '解除';

  @override
  String get unblockConfirmTitle => '解除封锁';

  @override
  String unblockConfirmMsg(String username) {
    return '确定要将 \"$username\" 移出封锁名单吗？移出后对方将可以重新给您发送消息。';
  }

  @override
  String get blockedListEmptyTitle => '你的封锁名单空空如也';

  @override
  String get blockedListEmptySubtitle => '被您封锁的用户将会显示在这里';

  @override
  String get freePlanLimitPostIdleItems => '免费计划限刊登闲置物品';

  @override
  String itemSelect(Object total) {
    return '已选中$total项';
  }

  @override
  String confirmMarkSold(Object count) {
    return '确定选中的 $count 个物品已售出吗？';
  }

  @override
  String confirmDelist(Object count) {
    return '确定要将选中的 $count 个物品下架吗？';
  }

  @override
  String confirmRelist(Object count) {
    return '确定要将选中的 $count 个物品重新上架吗？';
  }

  @override
  String confirmDeleteItems(Object count) {
    return '确定要永久删除选中的 $count 个物品吗？该操作无法撤回！';
  }

  @override
  String get cancelSelection => '取消全选';

  @override
  String get applicantRequirements => '申请者要求';

  @override
  String get applicantRequirementsOptionalHint => '选填，帮助筛选合适的接单者';

  @override
  String get applicantRequirementsNote => '需求说明';

  @override
  String get applicantRequirementsNoteHint => '经验/工作年限、擅长技能、自带工具/物料';

  @override
  String get applicantRequirementsAgeMin => '最低';

  @override
  String get applicantRequirementsAgeMax => '最高';

  @override
  String applicantRequirementsAgeRange(int min, int max) {
    return '$min–$max岁';
  }

  @override
  String applicantRequirementsAgeMinOnly(int min) {
    return '$min岁以上';
  }

  @override
  String applicantRequirementsAgeMaxOnly(int max) {
    return '$max岁以下';
  }

  @override
  String get applicantRequirementsAgeRangeInvalid => '最高年龄不能低于最低年龄';

  @override
  String get applicantRequirementsApplyMismatch => '您的年龄/性别未完全符合要求，获选机会较低，是否继续申请？';

  @override
  String get applicantRequirementsNotMet => '未符合要求';

  @override
  String get applicantRequirementsMet => '符合要求';
}

/// The translations for Chinese, as used in Hong Kong (`zh_HK`).
class L10nZhHk extends L10nZh {
  L10nZhHk(): super('zh_HK');

  @override
  String get price => '價格';

  @override
  String get rewardAmount => '報酬金額';

  @override
  String get orderAmount => '訂單金額';

  @override
  String get withinCircle => '此任務必須在地圖圈内才可申請';

  @override
  String get location => '任務起點';

  @override
  String get taskMode => '任務模式';

  @override
  String get continuousMode => '持續（可重複接）';

  @override
  String get singleMode => '單次（一次就完）';

  @override
  String get content => '内容';

  @override
  String get around => '約';

  @override
  String get anyLocation => '任何位置';

  @override
  String get notProvided => '没有提供';

  @override
  String get apply => '接任務';

  @override
  String get failDisplay => '未能顯示';

  @override
  String get setting => '設定';

  @override
  String get payment => '賬目';

  @override
  String get create => '建立';

  @override
  String get allRecords => '全部記錄';

  @override
  String get accept => '接受';

  @override
  String get keyword => '關鍵字';

  @override
  String get category => '分類';

  @override
  String get searchCategory => '搜尋分類';

  @override
  String get categoryAndTags => '類別/標簽';

  @override
  String get specifyRange => '指定範圍';

  @override
  String get filterRange => '任務範圍';

  @override
  String get sortNearestToMe => '離我最近';

  @override
  String get distance500m => '500米';

  @override
  String get distance800m => '800米';

  @override
  String get distance1km => '1公里';

  @override
  String get region => '區域';

  @override
  String get sorting => '排序';

  @override
  String get extra => '加碼';

  @override
  String get tenK => '萬';

  @override
  String get k => '千';

  @override
  String get locNotYetSelected => '尚未選擇地點';

  @override
  String get selectedLocation => '已選地點';

  @override
  String get mapSearch => '地圖搜尋';

  @override
  String get mapView => '地圖';

  @override
  String get photo => '相片';

  @override
  String get title => '標題';

  @override
  String get publish => '確定發佈';

  @override
  String get pReply => '回應/協商';

  @override
  String get pComplete => '待完成';

  @override
  String get pRate => '待評價';

  @override
  String get pApply => '待接單';

  @override
  String get pPost => '待發佈';

  @override
  String get applying => '申請中';

  @override
  String get orderTitleAlert => '最少5個字';

  @override
  String get required => '必填';

  @override
  String get mapRange800 => '用戶要在您選的地點800米範圍內才可申請';

  @override
  String get addressNotFound => '找不到地址';

  @override
  String get inputNumber => '請輸入數字';

  @override
  String get age => '歲';

  @override
  String get accSettings => '帳號設定';

  @override
  String get username15Char => '用戶名稱不可多於15個字元';

  @override
  String get username2Char => '用戶名稱不可少於2個字元';

  @override
  String get usernameNoSpace => '用戶名稱不得包含空格';

  @override
  String get usernameNoEmoji => '用戶名稱不得包含表情符號';

  @override
  String get username => '用戶名稱';

  @override
  String get birth => '生日';

  @override
  String get mr => '先生';

  @override
  String get lastname => '姓氏';

  @override
  String get firstname => '名字';

  @override
  String get validEmail => '請輸入有效的電郵地址';

  @override
  String get email => '電郵地址';

  @override
  String get des => '自我介紹';

  @override
  String get userProfUpdated => '個人資料已更新';

  @override
  String get save => '保存';

  @override
  String get changePhoneNo => '更改電話號碼';

  @override
  String get changePw => '更改密碼';

  @override
  String get apply800Alert => '此任務要在範圍內才可申請';

  @override
  String kmToEnterRange(String km) {
    return '您還有 $km Km進入範圍';
  }

  @override
  String get kmToEnterRangeHint => '距離正實時更新，當進入範圍內「接任務」按鈕會自動亮起。';

  @override
  String get inRangeClickToApply => '已進入範圍，請點擊下方按鈕申請';

  @override
  String get close => '關閉';

  @override
  String get language => '語言';

  @override
  String get platformGuide => '平台說明';

  @override
  String get playHow => '玩法';

  @override
  String get logout => '登出';

  @override
  String get en => '英文';

  @override
  String get applied => '已申請';

  @override
  String get searchCountry => '搜尋國家';

  @override
  String get inProgress => '進行中';

  @override
  String get hkd => '港幣 HKD';

  @override
  String get editDeal => '編輯任務';

  @override
  String get draft => '儲存草稿';

  @override
  String get edit => '更改資料';

  @override
  String get cancelDeal => '任務取消';

  @override
  String get done => '確定完成';

  @override
  String get dealDetail => '訂單內容';

  @override
  String get doer => '賣家';

  @override
  String get name => '姓氏稱謂';

  @override
  String get phoneNumber => '電話號碼';

  @override
  String get createdAt => '創建時間';

  @override
  String get paymentNumber => '付款編號';

  @override
  String get paymentMethod => '付款方式';

  @override
  String get paymentTime => '付款時間';

  @override
  String finishTimeLimit(Object mins) {
    return '$mins分鐘後<完成任務>按鈕才顯示，如$mins分鐘內已完成任務可聯絡發單者確認。';
  }

  @override
  String get proposeCancelDeal => '取消訂單';

  @override
  String get mysterySellerUnableToComplete => '未能完成';

  @override
  String get cancelDealConfirm => '確定要提出取消合作?';

  @override
  String get cancelDealRecordTip => '*提出取消將會記錄在您的個人評級檔案';

  @override
  String get no => '否';

  @override
  String get yes => '是';

  @override
  String get afterCancelDealTip => '成功取消合作後，款項將全額退還至您的支付帳戶。';

  @override
  String get cancelReasons => '取消原因';

  @override
  String get comment => '詳細説明...';

  @override
  String get considerBeforeSubmitting => '請考慮才提交';

  @override
  String get submit => '提交';

  @override
  String get selectReasonException => '請選擇原因';

  @override
  String get ratingsRecord => '評級記錄';

  @override
  String get proposedReasons => '提出理由';

  @override
  String get detailComment => '詳細説明';

  @override
  String get reject => '不接受';

  @override
  String get propose => '提出';

  @override
  String get notComplete => '沒有完成';

  @override
  String get rate => '評價';

  @override
  String get haveNo => '沒有';

  @override
  String get finishTime => '完成時間';

  @override
  String get confirmTime => '確認時間';

  @override
  String get writeComment => '寫下評語...';

  @override
  String get good => '好評';

  @override
  String get mid => '中評';

  @override
  String get bad => '差評';

  @override
  String get cancelApply => '取消申請';

  @override
  String get currentlyNoRecord => '暫時沒有任何記錄';

  @override
  String get marketTabAcceptTime => '接別人任務';

  @override
  String get marketTabBuyTime => '買別人時間';

  @override
  String get personalInformation => '個人資料';

  @override
  String get privacy => '賬號與安全';

  @override
  String get oldPwd => '現有密碼';

  @override
  String get newPwd => '新密碼';

  @override
  String get confirmPwd => '確認密碼';

  @override
  String get otp => '驗證碼';

  @override
  String get sendOtp => '發送驗證碼';

  @override
  String get finishImage => '完成相片';

  @override
  String get notCompleteReason => '沒有完成理由';

  @override
  String get notCompleteSubmitTip => '請與賣家協商解決才提出沒有完成';

  @override
  String get closedDeal => '任務關閉';

  @override
  String get closeTime => '關閉時間';

  @override
  String get failedVerification => '審核失敗';

  @override
  String get failedReason => '失敗原因';

  @override
  String get completedDeal => '訂單完成';

  @override
  String get failedDeal => '訂單失敗';

  @override
  String get refundTime => '退款時間';

  @override
  String get sureNotComplete => '確定提出沒有完成?';

  @override
  String get sureApply => '確定提出申請?';

  @override
  String get sureCancelApply => '確定取消申請任務?';

  @override
  String get cancelApplyTip => '同一任務最多只能申請兩次';

  @override
  String get home => '首頁';

  @override
  String get search => '搜尋';

  @override
  String get latest => '最新';

  @override
  String get nearby => '附近';

  @override
  String get profile => '戶口';

  @override
  String get register => '注冊';

  @override
  String get invalidPhoneNumber => '電話號碼錯誤';

  @override
  String get welcome => '歡迎回來';

  @override
  String get help => '幫助';

  @override
  String get proceed => '繼續';

  @override
  String get agreeTerms1 => '我已閲讀並同意';

  @override
  String get encounteredProblem => '遇到問題?';

  @override
  String get otpLogin => '驗證碼登入';

  @override
  String get pwdLogin => '密碼登入';

  @override
  String get login => '登入';

  @override
  String get agreeTermsValidate => '需閱讀並同意協議和政策';

  @override
  String get langSetting => '設置語言';

  @override
  String get newAccReg => '新用戶注冊';

  @override
  String get pwd => '密碼';

  @override
  String get sort => '排序';

  @override
  String get distance => '距離';

  @override
  String get time => '時間';

  @override
  String get area => '區域';

  @override
  String get searchLocation => '搜尋地點';

  @override
  String get confirm => '確定';

  @override
  String get userTitle => '稱謂';

  @override
  String get unpublish => '取消發佈';

  @override
  String get extraFee => '報酬加碼';

  @override
  String get userCloseDeal => '關閉任務';

  @override
  String get ageTitle => '年齡';

  @override
  String get profileMemberBasicUser => '基本用戶';

  @override
  String get profileMemberUpgradeChevron => '去升級';

  @override
  String get memberUpgradePageTitle => '用戶升級';

  @override
  String get report => '舉報';

  @override
  String get share => '分享';

  @override
  String get reportReason => '舉報原因';

  @override
  String get reportEvident => '圖片證據 (最多三張)';

  @override
  String get noCommentException => '請提供詳細説明';

  @override
  String get userInfo => '用戶資料';

  @override
  String get registerDate => '注冊日期';

  @override
  String get searchResult => '搜尋結果';

  @override
  String get searchUser => '用戶';

  @override
  String get searchFilterReset => '重設';

  @override
  String get searchFilterCollapse => '收起';

  @override
  String get searchFilterAny => '不限';

  @override
  String searchResultEmptyForKeyword(String keyword) {
    return '未找到與「$keyword」相關的內容，請換個關鍵詞再試';
  }

  @override
  String searchUserEmptyForKeyword(String keyword) {
    return '未找到與「$keyword」相關的用戶，請換個關鍵詞再試';
  }

  @override
  String get searchUserComingSoon => '用戶搜尋功能即將上線';

  @override
  String get filter => '篩選';

  @override
  String application(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個申請',
      one: '1 個申請',
    );
    return '$_temp0';
  }

  @override
  String get view => '查看';

  @override
  String get viewCurrentAreaOrders => '查看當前區域訂單';

  @override
  String get currentAreaOrders => '當前區域訂單';

  @override
  String get total => '總共';

  @override
  String get chosenDoer => '您選的賣家';

  @override
  String get selectPaymentMethod => '付款方式';

  @override
  String get selectPaymentMethodException => '請選擇付款方式';

  @override
  String get ms => '女士';

  @override
  String get cancel => '取消';

  @override
  String get noConnection => '未連接網絡';

  @override
  String get deleteDeal => '刪除任務';

  @override
  String get sureDelete => '確定刪除任務? 此操作不可被撤銷。';

  @override
  String get notLoggedIn => '您尚未登入';

  @override
  String get reason => '原因';

  @override
  String get respond => '作出回應';

  @override
  String get pwdSet => '已設置密碼';

  @override
  String get generalFieldException => '請確保資料正確';

  @override
  String get confirmPwdException => '密碼不一致';

  @override
  String get pwdRequirement => '密碼長度需爲6-16個字符';

  @override
  String get pwdSetting => '設置密碼';

  @override
  String get networkError => '網絡錯誤';

  @override
  String get enterPhoneNumber => '請先輸入電話號碼';

  @override
  String get cannotApply => '未能申請';

  @override
  String get cannotApplyTip => '您已兩次取消申請或取消合作此任務';

  @override
  String priceLimit(Object price) {
    return '任務金額不得少於$price元';
  }

  @override
  String dealPriceTooHigh(String max) {
    return '任務金額不得超過 $max 元';
  }

  @override
  String get timeout => '操作逾時';

  @override
  String get failedToSearch => '無法搜尋';

  @override
  String get noResult => '沒有結果';

  @override
  String get searchResultEmptyTryOtherTypes => '當前篩選條件暫無結果，可嘗試切換其他類別';

  @override
  String get pressAgainToQuit => '再按一次退出';

  @override
  String get googleServiceException => 'Google 暫時未能提供服務';

  @override
  String get unknownError => '未知的錯誤';

  @override
  String get dealWarned => '此任務因未經審核已被管理員警告';

  @override
  String get dealWarnedEdit => '訂單違規了去看原因';

  @override
  String get selectLocation => '選擇地區';

  @override
  String get extraFeeAmount => '加碼金額';

  @override
  String get enterFee => '輸入金額...';

  @override
  String get cancelled => '已取消';

  @override
  String get closeDealTip => '關閉後該任務將不能再被申請，此操作不能被撤銷。';

  @override
  String get pwdEmpty => '密碼不得爲空';

  @override
  String get enterPwd => '輸入密碼';

  @override
  String get completeDeal => '訂單完成';

  @override
  String get completionInfo => '完成資料';

  @override
  String get canAddPhoto => '可添加相片';

  @override
  String get contactCs => '聯絡客服';

  @override
  String get reminded => '已提醒';

  @override
  String get connectToInternet => '請連接網絡後繼續...';

  @override
  String get failToConnect => '連接失敗';

  @override
  String get retry => '重試';

  @override
  String get slowNetwork => '網路緩慢';

  @override
  String get dealer => '買家';

  @override
  String get noDetailComment => '沒有詳細説明';

  @override
  String get response => '回應';

  @override
  String get waitFor => '等待';

  @override
  String get orderRatings => '訂單評級';

  @override
  String get startTime => '開始時間';

  @override
  String get dealerReview => '買家評價';

  @override
  String get doerReview => '賣家評價';

  @override
  String get rComment => '評語';

  @override
  String get noRComment => '沒有評語';

  @override
  String get proposeTime => '提出時間';

  @override
  String get dealerNoRespondTip => '若您超時未回應，系統將自動確認訂單完成。';

  @override
  String get doerNoRespondTip => '若您超時未回應，系統將自動確認訂單失敗。';

  @override
  String get dealerWaitingRespondTip => '請耐心等待賣家回應，若賣家超時未回應，系統將自動確認訂單失敗。';

  @override
  String get doerWaitingRespondTip => '請耐心等待買家回應，若買家超時未回應，系統將自動確認訂單完成。';

  @override
  String waitingRespond(Object partner) {
    return '請等待$partner回應';
  }

  @override
  String get doerAgreeNotCompleteTip => '接受代表訂單沒有完成，因此不會獲得報酬';

  @override
  String get dealerAgreeNotCompleteTip => '接受代表您確定訂單完成';

  @override
  String get selectRatingException => '請選擇評分';

  @override
  String get reviewSubmitted => '已記錄評價';

  @override
  String get phoneUpdated => '已更改電話號碼';

  @override
  String get pwdUpdated => '已更改密碼';

  @override
  String get langUpdated => '已更改語言';

  @override
  String get doerComplete => '接者已完成';

  @override
  String get toBeAccepted => '待接受';

  @override
  String get remindConfirm => '提醒確認';

  @override
  String get cantComplete => '待完成';

  @override
  String get findSomeGoodStuff => '今天想接什麼...';

  @override
  String get noMore => '已到底';

  @override
  String get loading => '加載中...';

  @override
  String get pullToLoadMore => '上拉以加載更多';

  @override
  String get favorite => '收藏';

  @override
  String get favorited => '已收藏';

  @override
  String get favoriteScreenTitle => '我的收藏';

  @override
  String get refreshed => '已重新整理';

  @override
  String get profile2 => '我的';

  @override
  String get mapRangeSearch => '任務起點800米範圍內才能申請的任務';

  @override
  String get searchDeal => '搜尋任務';

  @override
  String get locationDisabled => '位置權限未開啟';

  @override
  String get locationDenied => '位置權限被拒絕';

  @override
  String get enterNewPhone => '輸入新電話號碼';

  @override
  String get receiveOTP => '您將會收到6位數字的驗證碼';

  @override
  String get captchaTip => '滑動拼圖到對應位置以驗證您不是機器人';

  @override
  String get enterOtp => '輸入驗證碼';

  @override
  String get didNotReceive => '沒有收到驗證碼?';

  @override
  String get authFailed => '驗證失敗';

  @override
  String get incorrectOtp => '驗證碼錯誤';

  @override
  String get resend => '重新發送';

  @override
  String get noFavorite => '尚未有收藏';

  @override
  String get inactiveFavorites => '以下任務已失效，將會自動移岀收藏';

  @override
  String get unfavorite => '取消收藏';

  @override
  String get sureToUnfavorite => '確定取消收藏?';

  @override
  String get sureUnpublish => '訂單將轉為草稿，狀態為待發佈。';

  @override
  String get selectAll => '全選';

  @override
  String get unpublished => '已取消發佈';

  @override
  String get published => '已刊登';

  @override
  String get chooseInterest => '選擇興趣';

  @override
  String maxInterest(Object count) {
    return '最多可選$count項興趣';
  }

  @override
  String get skip => '略過';

  @override
  String get interest => '興趣類別';

  @override
  String get keywordEmpty => '請輸入關鍵字';

  @override
  String get post => '發佈';

  @override
  String get paymentRecord => '交易記錄';

  @override
  String get sellTimeOrder => '賣時間單';

  @override
  String get buyTimeOrder => '買時間單';

  @override
  String jieBAccountPartner(String name) {
    return '接B戶: $name';
  }

  @override
  String get pay => '付款';

  @override
  String get receive => '收款';

  @override
  String get refund => '退款';

  @override
  String get deal => '任務';

  @override
  String get reviewPublish => '對方查看先要給您評價，或等3至14天後發佈在他的個人檔案。';

  @override
  String get goToReview => '立即評價';

  @override
  String get reportSubmitted => '舉報已提交';

  @override
  String get reportTip => '我們會盡快跟進，如日需要更多資料會聯絡閣下';

  @override
  String get cancelTime => '取消時間';

  @override
  String get failedTime => '失敗時間';

  @override
  String get dealDeleted => '此任務已被刪除';

  @override
  String get publishedDeal => '發佈中';

  @override
  String totalApplication(num count) {
    return '申請者共有: $count';
  }

  @override
  String get buyerInformationShort => '買家信息';

  @override
  String get sellerInformationShort => '賣家信息';

  @override
  String get paymentDetails => '款項資料';

  @override
  String get selectDoer => '選擇賣家';

  @override
  String get createNewTag => '建立新標籤';

  @override
  String maxTags(num count) {
    return '最多可選$count個標籤';
  }

  @override
  String get tags => '標籤';

  @override
  String get selectedTags => '已選標籤';

  @override
  String get searchTag => '搜尋標籤...';

  @override
  String get selectTagOrCategory => '選擇類別或標籤';

  @override
  String get maxTagsException => '標籤數量已達上限';

  @override
  String get tagNoSpecialChar => '標籤不得包含特殊或表情符號';

  @override
  String get confirmPayment => '確認付款';

  @override
  String get mysteryBuyerGoToStart => '確認開始';

  @override
  String get mysteryAwaitPartnerReviewStatus => '訂單完成';

  @override
  String get paymentDetails2 => '預付款資料';

  @override
  String get paymentProcess => '收費細明';

  @override
  String get confirming => '待確認';

  @override
  String get back => '返回';

  @override
  String get dealInactive => '任務已關閉或下架';

  @override
  String get refresh => '立即刷新';

  @override
  String get newVersionDeal => '任務有更新的版本';

  @override
  String get dealerEdited => '買家更改了訂單資料';

  @override
  String get cantEdit => '未能編輯';

  @override
  String get userApplying => '任務有用戶申請中';

  @override
  String get checkNow => '立即查看';

  @override
  String get turnOnLocation => '請開啟定位';

  @override
  String get loginRegister => '登入/註冊';

  @override
  String get unregisterPhoneNumber => '未註冊的手機號驗證通過後將自動註冊';

  @override
  String get notification => '消息';

  @override
  String get reviewFirst => '查看前請給對方評價';

  @override
  String get checkAfterReview => '評價對方後您得到此任務的評價會發佈在您的個人檔案。';

  @override
  String get cannotCancelApply => '無法取消申請';

  @override
  String get selectedAsDoer => '您已經被選中為賣家';

  @override
  String get cannotFinishDeal => '無法完成';

  @override
  String get doerCancelled => '賣家已提出取消合作';

  @override
  String get entire => '全';

  @override
  String get overallRating => '綜合評價';

  @override
  String get reviewer => '評價者';

  @override
  String get notSelectedTip => '任務進行中。您目前為待候選人，您可以在此期間取消申請。';

  @override
  String get waitingCandidate => '待候選...';

  @override
  String get dealIsClosed => '任務已關閉';

  @override
  String get noPassword => '尚未設置密碼';

  @override
  String get markAllAsRead => '全部已讀';

  @override
  String get passwordRule => '密碼必須同時包含字母及數字';

  @override
  String get pwdTip => '6-16位密碼，同時包含字母和數字';

  @override
  String get serviceFee => '平台費';

  @override
  String get totalAmount => '總共金額';

  @override
  String get refundTip => '款項將於2至5個工作天退回至您的支付帳戶。';

  @override
  String get refundAmount => '退款金額';

  @override
  String get refundId => '退款編號';

  @override
  String get cannotCancel => '無法取消合作';

  @override
  String get doerFinished => '賣家已完成任務';

  @override
  String get dealerConfirmed => '買家已確認完成';

  @override
  String get partnerCancelled => '對方已提出取消合作';

  @override
  String get cannotRemind => '無法提醒';

  @override
  String get dealerNotComplete => '買家已提出沒有完成';

  @override
  String get goToReply => '前往回應';

  @override
  String get phoneAuth => '手機號碼驗證';

  @override
  String get pwdAuth => '原密碼驗證';

  @override
  String get noReview => '尚未有評價';

  @override
  String get orderNotReviewedYet => '該訂單未評價';

  @override
  String get cancelSuccess => '成功取消合作';

  @override
  String get contPublishOrClose => '請選擇繼續發佈任務或關閉任務';

  @override
  String get contPublish => '繼續發佈';

  @override
  String get cannotNotComplete => '無法提出沒有完成';

  @override
  String get proposedReasons2 => '提出與協商';

  @override
  String get responseLimit => '回應長度不得少於10個字符';

  @override
  String get disputeReplyHint => '請詳述說明內容 (若啟用此為陪審團裁決依據)';

  @override
  String get rejectNotCompleteConfirmMsg => '確認不接受和提交的資料無誤。';

  @override
  String get commentLimit => '説明長度不得少於10個字符';

  @override
  String get respondNow => '請立即回應';

  @override
  String timeLeft(Object time) {
    return '還剩$time';
  }

  @override
  String get proposer => '提出者';

  @override
  String get you => '您';

  @override
  String get partner => '對方';

  @override
  String get goToSettings => '前往設置';

  @override
  String get cancelledPartner => '被取消者';

  @override
  String get gotCancelled => '被取消';

  @override
  String get orderCancelled => '訂單取消';

  @override
  String get proposeCancellation => '提出取消';

  @override
  String get completedDeal2 => '完成';

  @override
  String get cancelDeal2 => '取消';

  @override
  String get failedDeal2 => '失敗';

  @override
  String get confirmSubmit => '確認提交';

  @override
  String get requestCsTip => '申請客服審核和調解此任務的爭議。 請注意，在過程中客服會與您聯繫。';

  @override
  String get customerService => '客服調解';

  @override
  String get csProcessing => '客服正在進行審核此任務的爭議。';

  @override
  String get csProcessingTip => '在此期間，建議雙方協商達成一致，以減少雙方的成本和時間。';

  @override
  String get details => '詳情';

  @override
  String get noDetail => '沒有詳細';

  @override
  String get acceptResponse => '接受回應';

  @override
  String get searchArea => '搜尋地區...';

  @override
  String get popularArea => '熱門地區';

  @override
  String get currentSelection => '當前選擇';

  @override
  String get useCurrentLocation => '使用當前定位';

  @override
  String outOfCountry(Object country) {
    return '您目前不在$country境内';
  }

  @override
  String get balance => '可用餘額';

  @override
  String get withdraw => '提現';

  @override
  String get topUp => '增值';

  @override
  String get all => '全部';

  @override
  String get thisMonth => '本月';

  @override
  String get contactCs2 => '聯絡客服';

  @override
  String get underReview => '審核中';

  @override
  String get inactiveUser => '尚未完成個人資料和認證帳戶';

  @override
  String get cannotApply2 => '無法提出申請';

  @override
  String get cannotCreate => '無法創建訂單';

  @override
  String get cannotPublish => '無法發佈任務';

  @override
  String get all2 => '全';

  @override
  String get popularTags => '熱門標籤';

  @override
  String get searchTabSpeed => '王牌區';

  @override
  String get instantCash => '極速變現';

  @override
  String get homeFeatureInstantCashSubtitle => '隨時隨地緊急變現單';

  @override
  String get homeFeatureAceZoneTitle => '王牌專區';

  @override
  String get homeFeatureAceZoneSubtitle => '優質服務 · 信心保證';

  @override
  String get instantCashDialogTitle => '極速變現訂單';

  @override
  String get instantCashDialogDescription => '唔使見面，唔使預約，唔受時間地點束縛，隨時隨地做到嘅訂單，輕鬆變現。';

  @override
  String get instantCashDialogInstruction => '如您是發佈這種類型的訂單，請揀選為極速變現訂單。';

  @override
  String get instantCashDialogExamplesLabel => '訂單例子';

  @override
  String get instantCashDialogExamples => '閒時陪通電話傾計\n雨天即時撐傘接送\n就近緊急小件速送\n臨時就近睇實物件\n街頭臨時幫手搭把手\n就近臨時佔位排隊\n即時順路代買飲品零食\n現場臨時協助打理瑣事\n短途即時順路接送\n遠程協助資訊查詢\n傾聽心事紓緩壓力\n線上陪伴打氣鼓勵';

  @override
  String get buyTime => '發佈我的需求';

  @override
  String get sellMystery => '發佈我可提供的服務';

  @override
  String get online => '綫上';

  @override
  String get offline => '綫下';

  @override
  String get person => '人';

  @override
  String get enterPrise => '企業';

  @override
  String get welfare => '公益';

  @override
  String get profileMineTabTimeSeller => '收入單';

  @override
  String get profileMineTabTimeBuyer => '付款單';

  @override
  String get profileMineCardActiveOrders => '我接別人的任務';

  @override
  String get profileMineCardPassiveOrders => '我願意提供的服務';

  @override
  String get profileMineCardPostedTasks => '我發佈的需求';

  @override
  String get profileMineCardInvitedExperts => '我買別人服務';

  @override
  String get partnerTaPassiveOrders => 'Ta提供的服務';

  @override
  String get partnerTaPostedTasks => 'Ta發佈的需求';

  @override
  String get hourlyWage => '時薪';

  @override
  String get miniDuration => '最低時長';

  @override
  String get maxPeople => '最多人數';

  @override
  String get delete => '刪除';

  @override
  String get edit2 => '編輯';

  @override
  String get buyMystery => '發出盲盒任務';

  @override
  String get mysteryArchived => '已關閉';

  @override
  String get noLimit => '無限';

  @override
  String get terminationAccount => '永久注銷賬號';

  @override
  String get terminationCurrent => '注銷當前賬號';

  @override
  String get readAndAgree => '已閲讀並同意';

  @override
  String get terminationNotice => '注銷接不接賬號須知';

  @override
  String get terminationNotice2 => '如果您注銷賬號，請仔細閲讀並同意以下注銷須知。';

  @override
  String terminationConfirm(String phone) {
    return '將您接不接號的手機號碼 $phone 所綁定的帳號註銷。';
  }

  @override
  String get terminationTip => '注銷賬號會清空所有信息和數據\n請輸入密碼確認注銷';

  @override
  String get terminationTip2 => '請輸入登錄密碼以確認';

  @override
  String get termination => '注銷';

  @override
  String get accountInfo => '賬號訊息與管理';

  @override
  String get terminationTip3 => '操作后賬號信息無法恢復，請謹慎操作';

  @override
  String get registerUser => '註冊用戶';

  @override
  String get viewUserPlanDetails => '去看計劃對比 • 揀錯憾一生！';

  @override
  String get planPricePerYearSuffix => ' /年';

  @override
  String get normalPlan => '普通計劃';

  @override
  String get vipPlan => '尊享計劃';

  @override
  String get introducerPhone => '邀請人手機號碼(選填)';

  @override
  String get selectPayment => '選擇付款方式';

  @override
  String get goToPay => '去付款';

  @override
  String get tabled => '提交';

  @override
  String get limitTime => '限時選購';

  @override
  String get paymentFailed => '支付失败';

  @override
  String get paymentSuccess => '支付成功';

  @override
  String get paymentSuccessTip => '支付成功！已為您自動登錄';

  @override
  String get loadPaymentError => '無法加載支付方式';

  @override
  String get jumpPaymentPage => '正在跳轉到支付頁面...';

  @override
  String get paymentCancel => '支付已取消';

  @override
  String get createOrderError => '創建支付訂單失敗，請稍後再試';

  @override
  String get syncingPayment => '正在同步支付結果...';

  @override
  String get paymentProcessed => '支付處理中，請稍後檢查賬戶狀態';

  @override
  String get cantPostTip => '現已開啓明星專屬發佈！立即去接明星訂單，平台正式上線後將面向所有用戶開放。';

  @override
  String get cantApplyTip => '您賬戶申請已受限制，請聯係平台客服了解。';

  @override
  String get cantPostTitle => '暫不支持發佈';

  @override
  String get cantApplyTitle => '暫不支持申請';

  @override
  String get postTipTitle => '發佈合規提示';

  @override
  String get postTip => '根據國家《電子商務法》規定，本平臺僅支持個人用戶開展以下活動：\n\n· 銷售自產農副產品或家庭手工業產品\n· 提供無需許可的個人便民勞務（如修理、家政等）\n· 進行零星小額交易\n\n請您確認您即將發佈的內容是嚴格屬於以上個人行爲範疇。';

  @override
  String get postTipConfirm => '我確認並承諾本人爲服務提供者，本次發佈內容符合上述法律規定的個人豁免情形，信息真實，並願承擔由此產生的一切法律責任。';

  @override
  String get goToPost => '去發佈';

  @override
  String get completeOrder => '確認訂單完成';

  @override
  String get confirmFailedOrder => '確認訂單失敗';

  @override
  String get minimumTotal => '最低';

  @override
  String get mysteryHourlyWage => '服務時薪';

  @override
  String hourUnit(int hour) {
    return '$hour小時';
  }

  @override
  String personUnit(int person) {
    return '$person人';
  }

  @override
  String get submitApplication => '提交申請';

  @override
  String cantLess(String amount) {
    return '最低 $amount';
  }

  @override
  String get participants => '參與人數';

  @override
  String get pendingPayment => '待支付';

  @override
  String get cvCenter => '邀請中心';

  @override
  String get inviteReward => '邀請獎賞';

  @override
  String get buyTime2 => '買時間';

  @override
  String get takeTime => '賣時間';

  @override
  String get buyService => '買服務';

  @override
  String get giveMystery => '出售時間盲盒(限發一個)';

  @override
  String get establishMystery => '出售時間盲盒';

  @override
  String get mystery => '盲盒';

  @override
  String get findNewVersion => '發現新版本';

  @override
  String newVersionTip(String version) {
    return '最新版本 $version 可用，請更新以獲得最新功能與修復。';
  }

  @override
  String get later => '稍後';

  @override
  String get updating => '立即更新';

  @override
  String get mysteryTitleTip => '自我介紹(10-100)';

  @override
  String get serviceTitleTip => '請輸入標題(5-30)';

  @override
  String get minPrice => '最低價格';

  @override
  String get minPriceTip => '請輸入價格';

  @override
  String get titleEmptyTip => '標題不能為空';

  @override
  String get defaultUnlimited => '默認無限制';

  @override
  String get hour => '小時';

  @override
  String get editService => '編輯服務';

  @override
  String titleMaxTip(Object count) {
    return '標題不能超過$count個字符';
  }

  @override
  String titleMinTip(Object count) {
    return '標題不能少於$count個字符';
  }

  @override
  String photoWithNumber(Object count) {
    return '照片 (最多$count張)';
  }

  @override
  String get editMystery => '編輯盲盒';

  @override
  String get reward => '報酬';

  @override
  String get quote => '開價';

  @override
  String get purchaseItems => '購買訂單';

  @override
  String get purchaseAmount => '購買金額';

  @override
  String get purchaseDuration => '購買時長';

  @override
  String get executionForm => '執行形式';

  @override
  String get executionContent => '執行內容';

  @override
  String get executionContentTip => '請簡述您的需求';

  @override
  String get chosePartner => '選擇合作者';

  @override
  String get acceptCooperation => '接受合作';

  @override
  String get confirmCooperation => '確認合作開始';

  @override
  String get toBePaidPrepay => '待買家預付';

  @override
  String get waitBuyerConfirm => '待買家確認';

  @override
  String get form => '形式';

  @override
  String get orderNumber => '訂單編號';

  @override
  String get serviceDuration => '時長';

  @override
  String get serviceForm => '形式';

  @override
  String get requireTip => '特殊要求 (選填)';

  @override
  String get servicePeoples => '人限';

  @override
  String get noLimit2 => '無限制';

  @override
  String get require => '特殊要求';

  @override
  String get noLimit1 => '無限人數';

  @override
  String peopleCap(Object count) {
    return '$count人上限';
  }

  @override
  String get itemHourlyWage => '訂單時薪';

  @override
  String get baseInfo => '基本訊息';

  @override
  String get peopleTip => '請輸入人數';

  @override
  String get durationTip => '請輸入時長';

  @override
  String get applyContentTip => '請填寫申請內容';

  @override
  String get amountTip => '請輸入金額';

  @override
  String minDurationTip(Object duration) {
    return '至少$duration小時';
  }

  @override
  String get requireHint => '如有特殊時間或條件要求請備註...';

  @override
  String amountCantLess(Object amountStr) {
    return '金額不能低於$amountStr';
  }

  @override
  String get formatError => '格式錯誤';

  @override
  String maxRequireTip(Object count) {
    return '特殊要求不得多於$count字';
  }

  @override
  String minApplyTip(Object count) {
    return '內容太少，請至少輸入$count個字';
  }

  @override
  String maxApplyTip(Object count) {
    return '內容太多，至多輸入$count個字';
  }

  @override
  String minParticipantsTip(Object count) {
    return '至少$count人參與';
  }

  @override
  String maxParticipantsTip(Object count) {
    return '最多$count人參與';
  }

  @override
  String limitParticipantsHelper(Object count) {
    return '限制: 1-$count人';
  }

  @override
  String limitDurationHelper(Object count) {
    return '最低$count小時';
  }

  @override
  String get priceDesc => '價格 (高至低)';

  @override
  String get priceAsc => '價格 (低至高)';

  @override
  String get durationDesc => '時長 (高至低)';

  @override
  String get durationAsc => '時長 (低至高)';

  @override
  String get noApplicants => '未有申請者';

  @override
  String get confirmAccept => '確認接受';

  @override
  String get playExplain => '玩法説明';

  @override
  String get mysteryTran => '被動訂單';

  @override
  String get dealTran => '任務訂單';

  @override
  String get membershipReg => '會員註冊';

  @override
  String get cvBizJuryReward => '陪審獎勵';

  @override
  String get postSuccess => '發佈成功';

  @override
  String get postFailed => '發佈失敗';

  @override
  String get saveSuccess => '保存成功';

  @override
  String get canceledApply => '您已經取消申請';

  @override
  String get payFailedTip => '支付確認失敗，請聯繫客服';

  @override
  String get acceptCompleteTip => '對方已接受訂單完成';

  @override
  String get changeToPending => '任務狀態已轉爲待評價';

  @override
  String get rating => '評級';

  @override
  String get applySuccessTip => '申請提交成功！等待審核';

  @override
  String get applyFailedTip => '申請失敗! 未知錯誤';

  @override
  String get loadFailed => '加載失敗';

  @override
  String get withdrawal => '提現';

  @override
  String get completedOrder => '訂單完成';

  @override
  String get reviewAccount => '審核賬戶';

  @override
  String get accountBlockedTitle => '帳戶被封';

  @override
  String get accountBlockedMainLine => '你的帳戶已被封鎖。';

  @override
  String get accountBlockedDetailPrefix => '詳細：';

  @override
  String get accountBannedTip => '您的帳戶已被封鎖，詳細內容如下。如有任何問題，請聯絡客服。';

  @override
  String get accountBannedTip2 => '您的帳戶已被禁用，詳細內容如下：';

  @override
  String get known => '知道了';

  @override
  String get cancellationSuccess => '註銷成功';

  @override
  String get deleteItem => '刪除訂單';

  @override
  String get sureDeleteItem => '確定刪除訂單? 此操作不可被撤銷。';

  @override
  String get dealerNoRespondTip2 => '若您超時未回應，系統將自動確認訂單完成。';

  @override
  String get doerNoRespondTip2 => '若您超時未回應，系統將自動確認訂單失敗。';

  @override
  String get dealerWaitingRespondTip2 => '請耐心等待賣家回應，若賣家超時未回應，系統將自動確認訂單失敗。';

  @override
  String get doerWaitingRespondTip2 => '請耐心等待買家回應，若買家超時未回應，系統將自動確認訂單完成。';

  @override
  String get doerAgreeNotCompleteTip2 => '接受代表訂單沒有完成，因此不會獲得報酬';

  @override
  String get dealerAgreeNotCompleteTip2 => '接受代表您確定訂單完成';

  @override
  String get emptyChatTip => '暫無聊天記錄, 快去打個招呼吧';

  @override
  String get contact => '聯絡對方';

  @override
  String get timeTran => '返回時間交易';

  @override
  String get returnIdleGoods => '返回閒置物品';

  @override
  String get playMystery => '玩盲盒';

  @override
  String get publishDealZoneLabel => '選擇專區';

  @override
  String get searchDealCategoryFilter => '專區';

  @override
  String get searchType => '搜尋類型';

  @override
  String get searchTypeAcceptTime => '接任務';

  @override
  String get searchTypeBuyTime => '買時間';

  @override
  String get failedOrder => '訂單失敗';

  @override
  String get acceptNotCompleted => '對方已接受沒有完成';

  @override
  String get changedToFailed => '订单狀態已轉爲订单失敗';

  @override
  String get camera => '拍照';

  @override
  String get gallery => '從相簿選擇';

  @override
  String fileTooLarge(Object size) {
    return '圖片大小不能超過${size}MB';
  }

  @override
  String get searchDealTip => '搜尋任務單適用';

  @override
  String get sureUnpublish2 => '如有申請者所有將失效';

  @override
  String fromHour(Object count) {
    return '$count小時起';
  }

  @override
  String get sendMessage => '發信息';

  @override
  String get orderNotification => '訂單';

  @override
  String get chatMessage => '聊天';

  @override
  String get systemNotification => '通知';

  @override
  String get mysteryPostTip => '每位用戶僅可發佈一個盲盒，請認真填寫自我介紹。如需多筆訂單或賣時間，請至【我想賣自己時間】創建專屬被動訂單。';

  @override
  String get mysteryApplyPrivacyBanner => '提交後內容將保密，待賣家確認接單，和您確認開始後，賣家方可查看盲盒任務內容。';

  @override
  String get submitMysteryTask => '提交盲盒任務';

  @override
  String get mysteryDetailPrivacyBanner => '盲盒任務內容保密，待賣家確認接單，和您確認開始後，賣家方可查看內容。';

  @override
  String get mysterySelectPartnerPrivacyBanner => '盲盒任務內容保密，待您確認接單，和買家確認開始後，方可查看內容。';

  @override
  String get mysteryPublisherPassiveCardPrivacyBanner => '盲盒任務內容保密，待買家確認開始後即可查看。';

  @override
  String get favoriteSuccess => '收藏成功';

  @override
  String get favoriteFailed => '收藏失敗';

  @override
  String get unFavoriteSuccess => '取消收藏成功';

  @override
  String get unFavoriteFailed => '取消收藏失敗';

  @override
  String get hadAccept => '您已接受';

  @override
  String get sureCancelApply2 => '確定取消申請?';

  @override
  String get myWallet => '我的餘額';

  @override
  String get withdrawAmountTip => '輸入提現金額';

  @override
  String get withdrawAmountTip2 => '請輸入提現金額';

  @override
  String get validAmountTip => '請輸入有效金額';

  @override
  String get minAmountTip => '提現金額必須大於0';

  @override
  String minBalanceTip(Object amount) {
    return '最少成功提現$amount元';
  }

  @override
  String get noBalanceTip => '餘額不足';

  @override
  String get withdrawFee => '提現費';

  @override
  String get finalAmount => '最終收款金額';

  @override
  String bankAndAccount(Object account_num, Object bankName) {
    return '收款銀行: $bankName (戶口尾號 $account_num)';
  }

  @override
  String get withdrawSuccess => '提現成功';

  @override
  String get confirmWithdraw => '確認提現';

  @override
  String get idVerify => '身份驗證';

  @override
  String get identityVerifyIncomplete => '未認證';

  @override
  String get idFullNameTip => '身份證英文全名';

  @override
  String get idFullNameHint => '英文全名例: CHAN Siu Ming';

  @override
  String minCharacters(Object count) {
    return '至少$count個字符';
  }

  @override
  String get idNumberTip => '身份證號碼';

  @override
  String get idNumberHint => '例如: A1234567';

  @override
  String get idNumberValid => '請輸入正確的香港身份證格式（如：A1234567）';

  @override
  String get idFrontImage => '身份證正面';

  @override
  String get idFrontImageValid => '請添加身份證正面圖片';

  @override
  String get idFrontImageTip => '請上傳身份證正面照片(支持格式: JPG， PNG， 最大: 5MB)';

  @override
  String get emailTip => '電郵地址';

  @override
  String get emailHint => '請輸入電子郵件地址';

  @override
  String get emailValid => '請輸入有效電郵';

  @override
  String get bankName => '銀行戶口名稱: ';

  @override
  String get bankName2 => '銀行名稱';

  @override
  String get otherBankNameTip => '自定義銀行名稱';

  @override
  String get otherBankNameHint => '請輸入銀行名稱';

  @override
  String get bankCode => '銀行代碼';

  @override
  String get bankCodeHint => '請輸入3位銀行代碼';

  @override
  String get bankCodeValid => '必須為3位數字';

  @override
  String get branchCode => '分行代碼';

  @override
  String get branchCodeTip => '請輸入3位分行代碼';

  @override
  String get bankAccount => '銀行戶口號碼';

  @override
  String get bankAccountTip => '請輸入銀行戶口號碼';

  @override
  String get bankAccountValid => '必須為7-12位數字';

  @override
  String get fpsAccount => '轉數快(手機號碼)';

  @override
  String get fpsAccountTip => '請輸入FPS手機號碼';

  @override
  String get submitData => '提交資料';

  @override
  String get bankSelectTip => '請選擇銀行';

  @override
  String get buildWithdraw => '建立提現';

  @override
  String get reviewYourData => '請在提交前仔細查看您的資料。';

  @override
  String get bankInfo => '銀行信息';

  @override
  String get settingReceive => '設置收款資料';

  @override
  String get closeItem => '關閉訂單';

  @override
  String get closeItemTip => '關閉後該訂單將不能再被申請，此操作不能被撤銷。';

  @override
  String get itemInactive => '訂單已關閉或下架';

  @override
  String get auditingTip => '資料審核中,請耐心等待...';

  @override
  String get returnEdit => '返回編輯';

  @override
  String get asked => '詢問';

  @override
  String get chatHistory => '聊天記錄';

  @override
  String get itemFinishedChatTip => '訂單已完成，無法繼續發送消息';

  @override
  String get csProcessing2 => '客服正在進行審核此訂單的爭議';

  @override
  String get contactCs2Tip => '申請客服重新審核此賬戶。請注意，在過程中客服會與您聯繫。';

  @override
  String get receivingAccount => '收款戶口';

  @override
  String get reportResult => '舉報結果';

  @override
  String get reportInfo => '舉報資料';

  @override
  String get verificationResult => '審核結果';

  @override
  String get pendingVerification => '等待審核';

  @override
  String get showActualAge => '顯示實際年齡';

  @override
  String get showRangeAge => '顯示年齡範圍';

  @override
  String get cannotModifyTip => '您已通過實名認證，無法修改該資料。';

  @override
  String get settingBank => '收款戶口';

  @override
  String get cannotVerifyBank => '無法認證銀行信息';

  @override
  String get cannotVerifyBankTip => '未通過身份驗證無法銀行信息';

  @override
  String get gotoVerify => '去認證';

  @override
  String get ageShowModel => '年齡顯示方式';

  @override
  String get verify => '審核中';

  @override
  String get confirmed => '已認證';

  @override
  String get jiebActivatedBadgeTip => '接B已激活';

  @override
  String get rejected => '已駁回';

  @override
  String get selfie => '個人近照';

  @override
  String get rejectedTip => '審核未通過，請重新填寫';

  @override
  String rejectedTip2(Object rejectReason) {
    return '審核未通過: $rejectReason';
  }

  @override
  String get selfieTip => '個人近照用途說明';

  @override
  String get selfieTip2 => '照片只用於需線下見面的交易，約見面時供雙方核對身份，不會公開。';

  @override
  String get selfieTip3 => '保障雙方安全：如見面交易、上門服務等，若容貌不符請提高警覺或終止交易。';

  @override
  String get selectDob => '選擇出生日期';

  @override
  String get dateOfBirth => '出生日期';

  @override
  String get selectDobTip => '請選擇出生日期';

  @override
  String get male => '男';

  @override
  String get female => '女';

  @override
  String get gender => '性別';

  @override
  String get selfiePostTip => '請上傳個人近照';

  @override
  String get confirmedSubmit => '確認提交';

  @override
  String get returnSubmit => '重新提交';

  @override
  String get bankVerifyConfirmedTip => '您已通過驗證，如需修改請重新提交';

  @override
  String get bankVerifyConfirmed => '銀行賬户已通過驗證';

  @override
  String get verifyNCollection => '認證與收款';

  @override
  String get cvCenter2 => '貢獻值中心';

  @override
  String get cv => '貢獻值';

  @override
  String get totalCv => '看總貢獻值';

  @override
  String get reviewBound => '評價獎勵';

  @override
  String get cvHistoryTabTrade => '交易';

  @override
  String get cvHistoryTabReview => '評價';

  @override
  String get cvHistoryTabReward => '獎勵';

  @override
  String get goodReviewBound => '好評獎勵';

  @override
  String get verifyTip => '為了保障交易安全，請先完成身份認證。';

  @override
  String get juryDisputeConfirmTitle => '啟動陪審團裁決';

  @override
  String get juryDisputeConfirmMsg => '即將進入陪審裁決程序，本爭議將交由陪審員投票判定，結果一經產生即為最終裁定，不得異議或撤銷。';

  @override
  String get juryEscalationSectionTitle => '仍無法協商一致？';

  @override
  String get juryEscalationSectionHint => '若雙方爭議未能自行解決，可申請陪審團裁決。平台將隨機抽取五位陪審員審理案件並作出判決，全程公平公正。雙方身份不會披露予陪審員，相關資料亦嚴格保密。';

  @override
  String get juryEscalationActionLabel => '申請陪審裁決';

  @override
  String get juryPartyConsentActionTitle => '陪審團介入確認';

  @override
  String get juryPartyConsentBadNotice => '無法載入請求資料，請返回通知列表重試。';

  @override
  String get juryPartyConsentDecline => '放棄爭議';

  @override
  String get juryPartyConsentAccept => '接受陪審';

  @override
  String get juryPartyConsentRequestedToast => '已向對方發起確認';

  @override
  String get juryPartyConsentAcceptedNavigateHint => '陪審已開始';

  @override
  String get juryPartyConsentDeclinedDone => '已確認';

  @override
  String get juryPartyConsentOrderTitleLabel => '訂單資料';

  @override
  String get juryPartyConsentScreenBody => '對方已申請由平台陪審團介入本訂單爭議之裁決，若接受將進入陪審裁決程序，本爭議將交由陪審員投票判定，結果一經產生即為最終裁定，不得異議或撤銷。';

  @override
  String get juryPartyConsentJuryFaqLink => '陪審團說明>';

  @override
  String get juryPartyConsentDeclineDialogTitle => '確認放棄爭議';

  @override
  String get juryPartyConsentAcceptDialogTitle => '確認接受陪審';

  @override
  String get juryPartyConsentAcceptSupplementHint => '如需補充證明，此為最終提交資料';

  @override
  String get jurySupplementPhotosCaption => '補充圖片（選填，最多 2 張）';

  @override
  String get jurySupplementSubmitConfirmMsg => '此為最終提交資料，提交後無法修改，是否確認提交？';

  @override
  String get juryPartyConsentDeclineMsgDoer => '您確認放棄爭議，訂單即視作未完成，您將得不到報酬。';

  @override
  String get juryPartyConsentDeclineMsgBuyer => '您確認放棄爭議，訂單即視作完成，不予退款。';

  @override
  String get juryPartyConsentTimeRemaining => '回應期限：';

  @override
  String get juryPartyConsentTimeoutSettled => '超時未回應，已自動結案';

  @override
  String get juryPartyConsentAlreadyResolved => '此確認已處理，無需再次回應。';

  @override
  String get juryStatusRecruiting => '招募陪審員中';

  @override
  String get juryStatusVoting => '投票進行中';

  @override
  String get juryStatusClosed => '已結案';

  @override
  String get juryResultDealerWins => '多數裁定：買家勝';

  @override
  String get juryResultApplicantWins => '多數裁定：賣家勝';

  @override
  String juryCvRewardCongrats(int points) {
    return '恭喜您！您的投票與裁定一致，已獲得 $points 貢獻值。';
  }

  @override
  String get juryCvRewardVoteMismatch => '投票結果與勝訴方未能一致，此次無法獲得貢獻值。';

  @override
  String get juryVoteDealer => '裁定買家勝';

  @override
  String get juryVoteApplicant => '裁定賣家勝';

  @override
  String get juryVoteSubmit => '提交投票';

  @override
  String get juryVoteCvHint => '請審慎投票，投票結果與勝方一致即可獲取貢獻值。';

  @override
  String get juryVoted => '您已投票';

  @override
  String get juryWaitingVoteResult => '等待投票結果中';

  @override
  String get juryTaskTitleLabel => '訂單標題：';

  @override
  String get juryTaskDescLabel => '任務描述：';

  @override
  String get jurySectionCompletionHeading => '完成憑證（賣家提供）';

  @override
  String get juryCompletionPhotosLabel => '相片';

  @override
  String get juryCompletionDescLabel => '完成描述';

  @override
  String get jurySectionTimelineHeading => '爭議雙方時間線';

  @override
  String get juryVoteCountdownIntro => '請於限時內投票，逾期視為自動放棄本次陪審。';

  @override
  String juryVoteCountdownLine(String time) {
    return '倒數：$time';
  }

  @override
  String get juryVoteDeadlinePassed => '投票時限已過，無法再提交投票。';

  @override
  String get juryExpand => '展開';

  @override
  String get juryCollapse => '收起';

  @override
  String get juryVoteConfirmTitle => '確認投票';

  @override
  String juryVoteConfirmBody(String party) {
    return '您已選擇【$party】方勝訴，提交後無法修改，是否確認？';
  }

  @override
  String get juryVoteConfirmButton => '確認';

  @override
  String get juryVoteReasonLabel => '投票理由';

  @override
  String get juryVoteReasonHint => '請填寫 20–100 字（必填）';

  @override
  String get juryVoteReasonTooShort => '投票理由須至少 20 字';

  @override
  String get juryVoteReasonTooLong => '投票理由不可超過 100 字';

  @override
  String get juryCaseTitle => '陪審案件';

  @override
  String juryJurorCaseIntro(int points) {
    return '請秉持公正客觀之態度審理案件。請在限時內投票，若投票結果與最終勝出方一致，即可獲得$points貢獻值。';
  }

  @override
  String get juryPartyCaseAppBarTitle => '陪審進度';

  @override
  String get juryPartyCasePendingCounterpartyTitle => '等待對方確認';

  @override
  String get juryPartyCasePendingCounterpartyBody => '您已申請平台陪審團介入判決，現在等待對方在限時內確認接受。若對方不接受，即視為他放棄爭議。';

  @override
  String get juryPartyCasePendingYourConsentTitle => '請您確認陪審';

  @override
  String get juryPartyCasePendingYourConsentBody => '對方已發起陪審介入確認，請您透過系統通知或「消息」打開相關提醒，在期限內選擇「接受」或「不接受」。您可下拉重新整理本頁狀態。';

  @override
  String get juryPartyCaseEmptyProgressBody => '暫無陪審進度';

  @override
  String get juryPartyCaseMetricJurorsCaption => '陪審員招募';

  @override
  String get juryPartyCaseMetricVotesCaption => '投票進度';

  @override
  String juryCaseCompletedAt(String time) {
    return '案件完成時間：$time';
  }

  @override
  String get juryInviteActionTitle => '陪審員邀請';

  @override
  String juryInviteCaseNo(String caseNo) {
    return '案件編號：$caseNo';
  }

  @override
  String juryInviteBodyLine1(int points) {
    return '邀請閣下擔任陪審員，審核爭議訂單。若投票結果與最終勝出方一致，即可獲得$points貢獻值。請秉持公正客觀之態度審理案件。';
  }

  @override
  String get juryInviteRewardRulesTitle => '貢獻值發放規則：';

  @override
  String get juryInviteRewardRulesBody => '為杜絕隨意投票，僅投票結果與最終勝訴方一致的陪審員，方可獲得貢獻值獎勵。';

  @override
  String get juryInviteBodyLine2 => '請於倒數時限內確認是否參與本次陪審。';

  @override
  String get juryInviteExampleCaption => '舉例說明：';

  @override
  String get juryInviteExampleBody => '5位陪審員投票，3票投甲方、2票投乙方，由甲方勝訴。只有投甲方的3位陪審員可獲得貢獻值。';

  @override
  String juryInviteCountdown(String time) {
    return '回應期限：$time';
  }

  @override
  String get juryInviteDecline => '放棄';

  @override
  String get juryInviteAcceptConfirmTitle => '確認接受';

  @override
  String get juryInviteAcceptConfirmMsg => '確認參與本次陪審？接受後請於時限內完成審閱與投票。';

  @override
  String get juryInviteDeclineConfirmTitle => '確認放棄';

  @override
  String get juryInviteDeclineConfirmMsg => '確認放棄此次陪審邀請？放棄後將無法再接受本邀請。';

  @override
  String get juryInviteBadNotice => '無法解析邀請資訊';

  @override
  String get juryInviteAlreadyResponded => '您已回覆過此陪審邀請，無需再次操作。';

  @override
  String get juryInviteEnteringCase => '正在進入陪審案件…';

  @override
  String get juryInviteExpired => '該陪審邀請已過期。';

  @override
  String get juryInviteDeclined => '已放棄';

  @override
  String get juryProfileDutyTitle => '我的陪審案件';

  @override
  String juryProfileDutyVoteCountdown(String time) {
    return '投票剩餘：$time';
  }

  @override
  String get juryProfileDutyRecruiting => '陪審員招募中，請稍候進入投票';

  @override
  String get juryProfileDutyNotVoted => '您尚未投票，請點擊進入閱讀案件並投票';

  @override
  String get juryProfileDutyVoteDeadlinePassed => '投票時限已過，您尚未投票';

  @override
  String get juryProfileDutyVoted => '已投票，等待裁決結果';

  @override
  String get juryProfileDutyTapToOpen => '點擊進入閱讀案件並投票';

  @override
  String get juryCaseAlreadyOpenNavigate => '已有進行中的陪審案件，已為您打開';

  @override
  String get juryPartyCaseIntro => '陪審員將秉持公平公正原則進行投票，雙方身份均會隱藏，所有資料嚴格保密。';

  @override
  String get juryPartyCaseDisputedItemsCaption => '爭議雙方時間線';

  @override
  String get juryPartyCaseTaskTitleCaption => '訂單標題：';

  @override
  String get juryPartyCaseApplicationContentCaption => '服務內容';

  @override
  String get juryPartyCaseApplicationRequireCaption => '服務要求';

  @override
  String juryPartyProgressRecruiting(int accepted, int target, int pending) {
    return '已接受陪審員：$accepted / $target · 待回覆邀請：$pending';
  }

  @override
  String juryPartyProgressVoting(int votes, int target) {
    return '已收投票：$votes / $target';
  }

  @override
  String get juryRoleDealerShort => '買家';

  @override
  String get juryRoleApplicantShort => '賣家';

  @override
  String get juryRolePartyShort => '一方';

  @override
  String juryEvidenceTimelineLine(String role, String time) {
    return '$role · $time';
  }

  @override
  String get juryEvidenceNoTimeline => '暫無協商記錄。';

  @override
  String get juryEvidenceNoCompletionExtras => '暫無完成圖片或說明。';

  @override
  String get meetingTip => '若為面交請買家設定見面時間，到約定見面時間，系統會自動顯示對方近照及驗證碼，供雙方核對身份。';

  @override
  String get setMeetingTime => '預約時間';

  @override
  String get waitMeeting => '等待買家設定見面時間';

  @override
  String get completeVerify => '完成認證';

  @override
  String get completedVerify => '已完成認證';

  @override
  String get cancelMeeting => '取消預約';

  @override
  String get cancelMeetingTip => '確定要取消本次見面嗎？';

  @override
  String get cancelledMeeting => '已取消本次預約';

  @override
  String leftTime(Object time) {
    return '還剩 $time 次';
  }

  @override
  String leftModify(Object time) {
    return '提交後還剩下$time次修改';
  }

  @override
  String get modifyTime => '雙方各有 2 次變更/取消預約的權利';

  @override
  String get confirmMeeting => '確認預約';

  @override
  String get meetingSuccess => '預約成功';

  @override
  String get modifyMeeting => '修改見面時間';

  @override
  String get setMeetingDate => '設定見面日期';

  @override
  String get setMeetingTime2 => '設定見面時間';

  @override
  String get yourVerifyCode => '您的验证码 (提供給對方)';

  @override
  String get inputPartnerCode => '請輸入對方手機顯示的 4 位驗證碼';

  @override
  String get orderUpdatedTip => '訂單狀態已更新，操作已取消';

  @override
  String get canceledMeetingTip => '對方已取消之前的預約，請重新商議時間';

  @override
  String get resetMeeting => '重新預約時間';

  @override
  String get next => '下一步';

  @override
  String get verifyOther => '雙方身份核對';

  @override
  String get verifySuccess => '身份核對成功';

  @override
  String get cancelTimeExhausted => '取消次數已用完';

  @override
  String meetingTimeLock(Object timeStr) {
    return '預約時間$timeStr前，不可更改或取消';
  }

  @override
  String get cantCompletedOrder => '未完成訂單';

  @override
  String get verifyCodeFailed => '驗證碼不匹配，請重新核對';

  @override
  String get cantCompletedOrderTip => '無法完成訂單, 請先完成面交驗證';

  @override
  String get cantCancel => '無法取消';

  @override
  String get errorRetry => '錯誤, 請重試';

  @override
  String get modifyCancelMeeting => '修改/取消預約';

  @override
  String meetupAutoRestoreTip(Object timeStr) {
    return '約定時間滿$timeStr，對方未到場，按鈕自動恢復。';
  }

  @override
  String durationMinutes(num count) {
    return '$count分鐘';
  }

  @override
  String durationHours(num count) {
    return '$count小時';
  }

  @override
  String lockTimeWarningTitle(Object timeStr) {
    return '距離預約時間不足$timeStr，將無法修改或取消，需輸入密碼確認。';
  }

  @override
  String get distributing => '發放中';

  @override
  String qualifiedMissionPeriodBuySellLine(int buyCompleted, int buyRequired, int sellCompleted, int sellRequired) {
    return '倒數期內：買時間 $buyCompleted/$buyRequired | 賣時間 $sellCompleted/$sellRequired';
  }

  @override
  String get qualifiedMissionActivateGuide => '激活說明';

  @override
  String get qualifiedMissionActivateTitle => '激活接B獎勵';

  @override
  String get qualifiedMissionRemainingCountdownEmpty => '還剩0秒';

  @override
  String get qualifiedMissionPostAppJiebPendingLine1 => '激活接B獎勵 已完成';

  @override
  String get qualifiedMissionPostAppJiebPendingLine2 => '待懷疑人生計劃達標';

  @override
  String get qualifiedMissionPreOpenHint => '激活接B將會在測試版啟動立即開始倒數7日';

  @override
  String get myCV => '我的貢獻值';

  @override
  String get paying => '支付中';

  @override
  String get balance2 => '餘額';

  @override
  String get toKnown => '去了解';

  @override
  String get invalidRefer => '無效邀請人';

  @override
  String get invalidReferTip => '該邀請人的手機號碼無效，是否繼續注冊';

  @override
  String get postTip2 => '時間交易測試版即將開始，睇熟玩法，衝刺激活接B！留意隨時啟動！';

  @override
  String get afterAddTo => '後加至';

  @override
  String get gift => '驛站禮物';

  @override
  String homeAnnouncementCountdownDhms(String days, String hours, String minutes, String seconds) {
    return '$days天$hours時$minutes分$seconds秒';
  }

  @override
  String homeAnnouncementCountdownHms(String hours, String minutes, String seconds) {
    return '$hours時$minutes分$seconds秒';
  }

  @override
  String homeAnnouncementCountdownMs(String minutes, String seconds) {
    return '$minutes分$seconds秒';
  }

  @override
  String homeAnnouncementCountdownS(String seconds) {
    return '$seconds秒';
  }

  @override
  String get myWalletInfo => '我的收款戶口';

  @override
  String get transTime => '提現申請';

  @override
  String get transType => '交易類型';

  @override
  String get transDetail => '提現詳情';

  @override
  String get taxFee => '税費';

  @override
  String get finalReceivedAmount => '最終到賬金額';

  @override
  String get withdrawSummary => '交易總結';

  @override
  String get transStatus => '提現狀態';

  @override
  String get withdrawNo => '提現編號';

  @override
  String get paid => '已支付';

  @override
  String get withdrawAmount => '提現金額';

  @override
  String get selfiePrivacyTipPart1 => '基於私隱保護，查看對方近照只可';

  @override
  String get selfiePrivacyTipHighlight => '睇一次';

  @override
  String get selfiePrivacyTipPart2 => '。用以核實訂單本人身份，保障交易安全。';

  @override
  String get toViewSelfie => '去看近照';

  @override
  String get orderContent => '訂單資料';

  @override
  String get mysterySellerVoluntaryFailConfirm => '未能完成盲盒任務將視作任務失敗，將記入評級檔案，請輸入密碼確認。';

  @override
  String get acceptFailed => '此交易因未经审核而不能接受任何申请';

  @override
  String get cannotWechat => '无法打开微信';

  @override
  String get contact2 => '聯絡';

  @override
  String afterCompleted(Object time) {
    return '若 $time 內未確認，系統將自動確認完成訂單';
  }

  @override
  String get registeredOnWebOnly => '此電話號碼已被禁止註册';

  @override
  String get maxInputLimit => '最多只能輸入1000個字';

  @override
  String get accountNo => '戶口號碼';

  @override
  String get settlement => '結算日期';

  @override
  String get membershipFee => '用戶年費';

  @override
  String get membershipExpiredMessage => '您的用戶年期已屆滿，需續繳年費方可繼續使用。';

  @override
  String get toRenewal => '去續期';

  @override
  String get friendlyReminder => '溫馨提示';

  @override
  String get idleMarketRecentSearch => '最近搜尋';

  @override
  String get idleMarketClearRecent => '清空';

  @override
  String get idleMarketDetailComingSoon => '物品詳情開發中';

  @override
  String get idleMarketSearchEmpty => '沒有找到相關閒置物品';

  @override
  String get idleMarketSortItemPrice => '物品價格';

  @override
  String get idleMarketSortPublishTime => '發佈時間';

  @override
  String get idleMarketFilterIdentity => '用戶認證';

  @override
  String get idleMarketFilterVerified => '已認證';

  @override
  String get idleMarketFilterUnverified => '未認證';

  @override
  String get idleMarketFilterNotVerified => '未實名';

  @override
  String get idleMarketItemDetail => '物品詳情';

  @override
  String get idleMarketDescription => '詳細描述';

  @override
  String get idleMarketContact => '聯絡方式';

  @override
  String get idleMarketSellerVerified => '用戶已認證';

  @override
  String get idleMarketSellerUnverified => '用戶未認證';

  @override
  String get idleMarketNoDescription => '暫無描述';

  @override
  String get idleMarketNoContact => '暫無聯絡方式';

  @override
  String get noRelatedItems => '暫無相關物品';

  @override
  String get noMoreData => '沒有更多數據了';

  @override
  String get delist => '下架';

  @override
  String get relist => '重新上架';

  @override
  String get postItem => '刊登物品';

  @override
  String get publishing => '刊登中';

  @override
  String get soldOut => '已售出';

  @override
  String get delisted => '已下架';

  @override
  String get idleGoodsHome => '物品首頁';

  @override
  String get searchItems => '搜尋物品';

  @override
  String get timeTrade => '時間交易';

  @override
  String get editItem => '編輯物品';

  @override
  String get postItem2 => '刊登物品';

  @override
  String get contactInfo => '聯繫方式';

  @override
  String get uploadImageRequired => '請至少上傳一張物品圖片';

  @override
  String get idleGoodsNavLine1 => '閒置';

  @override
  String get idleGoodsNavLine2 => '物品';

  @override
  String get timeTradingNavLine1 => '時間';

  @override
  String get timeTradingNavLine2 => '買賣';

  @override
  String get withdrawMessage => '提現訊息';

  @override
  String balanceDeductMessage(String amount) {
    return '續年費 $amount 將由您的餘額自動扣繳，請確認。';
  }

  @override
  String get processing => '處理中';

  @override
  String get wantToGo => '想去邊？';

  @override
  String get idleGoods => '閒置物品';

  @override
  String get timeTrading => '時間買賣';

  @override
  String get activateTimeTradingAccount => '開通時間買賣';

  @override
  String get myTimeTrading => '我的時間買賣';

  @override
  String get changeBoundPhone => '修改綁定手機號';

  @override
  String get phoneUpdateTip => '若手機號已更換，請及時同步更新';

  @override
  String get timeTradingSubtitle => '時間變現，價值共創';

  @override
  String get idleGoodsSubtitle => '二手流轉，物盡其用';

  @override
  String get idleGoodsMarketplace => '閒置物品買賣';

  @override
  String get confirmMarkAsSold => '確認標記為已售出';

  @override
  String get markAsSoldWarning => '確認出售後就不能更改資料，出售記錄可在您的個人檔案查看。';

  @override
  String get forSale => '出售';

  @override
  String get taskCenter => '任務中心';

  @override
  String get condition => '物品狀況';

  @override
  String get selectCondition => '請選擇物品狀況';

  @override
  String get forFree => '免費';

  @override
  String get deliveryMethod => '交收方式(選填)';

  @override
  String get deliveryHint => '地區/地鐵站/郵寄';

  @override
  String get forSaleCapsule => '出售';

  @override
  String get forFreeCapsule => '免費贈送';

  @override
  String get deliveryMethod2 => '交收方式';

  @override
  String get deleteItemTitle => '確定刪除此物品嗎？';

  @override
  String get deleteItemWarning => '該操作確認後無法撤回！';

  @override
  String get orderHasBeenCanceled => '該訂單已被取消';

  @override
  String get loginToView => '登入查看';

  @override
  String get listingBlindBoxTitle => '物品刊登盲盒大獎';

  @override
  String get listingBlindBoxWebTitle => '抽盲盒';

  @override
  String get listingBlindBoxProgressLink => '挑戰玩法/進度';

  @override
  String get listingBlindBoxApprovedCount => '累計刊登中（審核通過）';

  @override
  String listingBlindBoxPassedLevels(int passed, int total) {
    return '已通 $passed/$total 關';
  }

  @override
  String get listingBlindBoxPassedPrefix => '已通';

  @override
  String get listingBlindBoxPassedSuffix => '關';

  @override
  String get listingBlindBoxGoDraw => '去開盲盒';

  @override
  String get listingBlindBoxInProgress => '通關中';

  @override
  String get listingBlindBoxAllCleared => '已全通關';

  @override
  String get escortReservationFunction => '護航預約功能';

  @override
  String get refundFailed => '退款失敗';

  @override
  String get totalEarned => '累計變現';

  @override
  String get checkPayment => '查看帳目';

  @override
  String get dragTip => '長按圖片可左右拖拽調整順序';

  @override
  String get notificationSettings => '通知設定';

  @override
  String get receivePushNotifications => '接收推送通知';

  @override
  String get receivePushDesc => '關閉後您將不會收到任何設備的Push提醒';

  @override
  String get quietMode => '免打擾模式';

  @override
  String get enableQuietMode => '開啟免打擾時段';

  @override
  String get quietModeActiveDesc => '在設定時段內將不會收到推送';

  @override
  String get quietModeInactiveDesc => '未設定，全天接收通知';

  @override
  String get endTime => '結束時間';

  @override
  String get orderFinished => '訂單完成，要重新發布需求？';

  @override
  String get orderFinishedTip => '系統將複製本訂單內容建立全新需求，原有申請者會為您保留。';

  @override
  String get notNeed => '不需要';

  @override
  String get block => '封鎖';

  @override
  String get blockConfirmTitle => '確認封鎖此用戶';

  @override
  String get blockConfirmMsg => '一旦封鎖該用戶，對方將無法再發送任何訊息給您。日後若想解鎖恢復溝通，可前往「設置」→「通知設定」內操作解鎖。';

  @override
  String get blockedUsersTitle => '封鎖管理';

  @override
  String get unblock => '解除';

  @override
  String get unblockConfirmTitle => '解除封鎖';

  @override
  String unblockConfirmMsg(String username) {
    return '確定要將「$username」移出封鎖名單嗎？移出後對方將可以重新給您發送消息。';
  }

  @override
  String get blockedListEmptyTitle => '你的封鎖名單空空如也';

  @override
  String get blockedListEmptySubtitle => '被您封鎖的用戶將會顯示在這裡';

  @override
  String get freePlanLimitPostIdleItems => '免費計劃限刊登閒置物品';

  @override
  String itemSelect(Object total) {
    return '已選中$total項';
  }

  @override
  String confirmMarkSold(Object count) {
    return '確定將選中的$count個物品更新為已售出？\n此操作無法撤回！';
  }

  @override
  String confirmDelist(Object count) {
    return '確定將選中的$count個物品更新為下架？';
  }

  @override
  String confirmRelist(Object count) {
    return '確定將選中的$count個物品重新上架？';
  }

  @override
  String confirmDeleteItems(Object count) {
    return '確定將選中的$count個物品永久刪除？\n此操作無法撤回！';
  }

  @override
  String get cancelSelection => '取消全選';

  @override
  String get applicantRequirements => '申請者要求';

  @override
  String get applicantRequirementsOptionalHint => '選填，幫助篩選合適的接單者';

  @override
  String get applicantRequirementsNote => '需求說明';

  @override
  String get applicantRequirementsNoteHint => '經驗/工作年限、擅長技能、自帶工具/物料';

  @override
  String get applicantRequirementsAgeMin => '最低';

  @override
  String get applicantRequirementsAgeMax => '最高';

  @override
  String applicantRequirementsAgeRange(int min, int max) {
    return '$min–$max歲';
  }

  @override
  String applicantRequirementsAgeMinOnly(int min) {
    return '$min歲以上';
  }

  @override
  String applicantRequirementsAgeMaxOnly(int max) {
    return '$max歲以下';
  }

  @override
  String get applicantRequirementsAgeRangeInvalid => '最高年齡不能低於最低年齡';

  @override
  String get applicantRequirementsApplyMismatch => '您的年齡/性別未完全符合要求，獲選機會較低，是否繼續申請？';

  @override
  String get applicantRequirementsNotMet => '未符合要求';

  @override
  String get applicantRequirementsMet => '符合要求';
}
