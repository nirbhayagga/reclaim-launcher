import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get aboutFlauncher => 'حول Reclaim Launcher';

  @override
  String get addCategory => 'إضافة فئة';

  @override
  String get addSection => 'إضافة قسم';

  @override
  String get alphabetical => 'أبجدي';

  @override
  String get appCardHighlightAnimation => 'رسوم متحركة لإبراز بطاقة التطبيق';

  @override
  String get appInfo => 'معلومات التطبيق';

  @override
  String get appKeyClick => 'صوت نقر عند الضغط على المفتاح';

  @override
  String get applications => 'التطبيقات';

  @override
  String get autoHideAppBar => 'إخفاء شريط الحالة تلقائياً';

  @override
  String get backButtonAction => 'إجراء زر الرجوع';

  @override
  String get category => 'فئة';

  @override
  String get categories => 'الفئات';

  @override
  String get columnCount => 'عدد الأعمدة';

  @override
  String get date => 'التاريخ';

  @override
  String get dateAndTimeFormat => 'تنسيق التاريخ والوقت';

  @override
  String get delete => 'حذف';

  @override
  String get dialogOptionBackButtonActionDoNothing => 'عدم القيام بشيء';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'إظهار شاشة التوقف';

  @override
  String get dialogOptionBackButtonActionShowClock => 'إظهار الساعة';

  @override
  String get dialogTextNoFileExplorer => 'يرجى تثبيت مستكشف الملفات لاختيار صورة.';

  @override
  String get dialogTitleBackButtonAction => 'اختر إجراء زر الرجوع';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (فئة)';
  }

  @override
  String formattedDate(String dateString) {
    return 'التاريخ المنسق: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'الوقت المنسق: $timeString';
  }

  @override
  String get gradient => 'تدرج لوني';

  @override
  String get favoriteApps => 'التطبيقات المفضلة';

  @override
  String get grid => 'شبكة';

  @override
  String get height => 'الارتفاع';

  @override
  String get hide => 'إخفاء';

  @override
  String get hiddenApplications => 'التطبيقات المخفية';

  @override
  String get launcherSections => 'الأقسام';

  @override
  String get layout => 'التخطيط';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get manual => 'يدوي';

  @override
  String get modifySection => 'تعديل القسم';

  @override
  String get mustNotBeEmpty => 'يجب ألا يكون فارغاً';

  @override
  String get name => 'الاسم';

  @override
  String get newSection => 'قسم جديد';

  @override
  String get noDateFormatSpecified => 'لم يتم تحديد تنسيق التاريخ';

  @override
  String get noTimeFormatSpecified => 'لم يتم تحديد تنسيق الوقت';

  @override
  String get nonTvApplications => 'تطبيقات غير تلفزيونية';

  @override
  String get open => 'فتح';

  @override
  String get orSelectFormatSpecifiers => 'أو حدد محددات التنسيق';

  @override
  String get picture => 'صورة';

  @override
  String removeFrom(String name) {
    return 'إزالة من $name';
  }

  @override
  String get renameCategory => 'إعادة تسمية الفئة';

  @override
  String get reorder => 'إعادة ترتيب';

  @override
  String get row => 'صف';

  @override
  String get rowHeight => 'ارتفاع الصف';

  @override
  String get save => 'حفظ';

  @override
  String get spacer => 'فاصل';

  @override
  String get spacerMaxHeightRequirement => 'يجب أن يكون أكبر من 0 وأقل من أو يساوي 500';

  @override
  String get statusBar => 'شريط الحالة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get show => 'إظهار';

  @override
  String get showCategoryTitles => 'إظهار عناوين الفئات';

  @override
  String get showCategoryAppCount => 'إظهار عدد التطبيقات في الفئات';

  @override
  String get themes => 'السمات';

  @override
  String get hideHighlightOutlineOnHomescreen => 'إخفاء مخطط التمييز على الشاشة الرئيسية';

  @override
  String get appSelectorTransitionAnimation => 'رسوم متحركة لانتقال محدد التطبيقات';

  @override
  String get sort => 'فرز';

  @override
  String get systemSettings => 'إعدادات النظام';

  @override
  String textAboutDialog(String repoUrl) {
    return 'Reclaim Launcher is a fork of LTvLauncher by LeanBitLab, itself based on FLauncher.\n\nSource code available at $repoUrl.';
  }

  @override
  String get textEmptyCategory => 'هذه الفئة فارغة.';

  @override
  String get time => 'الوقت';

  @override
  String get titleStatusBarSettingsPage => 'اختر ما سيتم عرضه في شريط الحالة';

  @override
  String get tvApplications => 'تطبيقات التلفزيون';

  @override
  String get type => 'النوع';

  @override
  String get typeInTheDateFormat => 'اكتب تنسيق التاريخ';

  @override
  String get typeInTheHourFormat => 'اكتب تنسيق الوقت';

  @override
  String get uninstall => 'إلغاء التثبيت';

  @override
  String get wallpaper => 'خلفية';

  @override
  String get withEllipsisAddTo => 'إضافة إلى...';

  @override
  String get timeBasedWallpaper => 'خلفية تعتمد على الوقت';

  @override
  String get pickDayWallpaper => 'اختيار خلفية النهار';

  @override
  String get pickNightWallpaper => 'اختيار خلفية الليل';

  @override
  String get accessibility => 'إمكانية الوصول';

  @override
  String get defaultLauncherIsDefault => 'Reclaim Launcher هو المشغل الافتراضي';

  @override
  String get defaultLauncherNotDefault => 'Reclaim Launcher ليس المشغل الافتراضي';

  @override
  String get setAsDefaultLauncher => 'تعيين كمشغل افتراضي';

  @override
  String get defaultLauncherDescription => 'عند تعيينه كمشغل افتراضي، سيعود زر الصفحة الرئيسية دائماً إلى Reclaim Launcher. سيتم أيضاً تشغيل التلفزيون مباشرة في Reclaim Launcher.';

  @override
  String get inputs => 'المدخلات';

  @override
  String get inputSources => 'مصادر الإدخال';

  @override
  String get backupAndRestore => 'النسخ الاحتياطي والاستعادة';

  @override
  String get exportBackup => 'تصدير النسخ الاحتياطي';

  @override
  String get importBackup => 'استيراد النسخ الاحتياطي';

  @override
  String exportSuccess(String path) {
    return 'تم تصدير النسخ الاحتياطي بنجاح إلى $path';
  }

  @override
  String get importSuccess => 'تم استيراد النسخ الاحتياطي بنجاح';

  @override
  String get importConfirm => 'هل أنت متأكد أنك تريد استيراد النسخ الاحتياطي؟ سيؤدي هذا إلى الكتابة فوق إعداداتك وتخطيطك الحاليين.';

  @override
  String importError(String error) {
    return 'فشل استيراد النسخ الاحتياطي: $error';
  }

  @override
  String exportError(String error) {
    return 'فشل تصدير النسخ الاحتياطي: $error';
  }

  @override
  String get shareBackup => 'مشاركة النسخ الاحتياطي';

  @override
  String get shareBackupDescription => 'مشاركة النسخ الاحتياطي مع الأجهزة الأخرى على الشبكة المحلية';

  @override
  String get stopSharing => 'إيقاف المشاركة';

  @override
  String get localNetworkSharingActive => 'مشاركة الشبكة المحلية نشطة!';

  @override
  String get localNetworkSharingInstructions => 'قم بتوصيل جهاز آخر بنفس شبكة Wi-Fi وافتح عنوان URL التالي في متصفح الويب:';

  @override
  String get localNetworkSharingDetails => 'هنا يمكنك تنزيل إعدادات/تخطيط التلفزيون الخاص بك أو رفع ملف نسخ احتياطي مرة أخرى إلى هذا التلفزيون.';

  @override
  String failedToStartServer(String error) {
    return 'فشل بدء خادم المشاركة: $error';
  }

  @override
  String get notificationBell => 'جرس الإشعارات';

  @override
  String get autoHideNotificationBell => 'إخفاء جرس الإشعارات تلقائياً';

  @override
  String get continueWatching => 'متابعة المشاهدة';

  @override
  String get showContinueWatchingOnHome => 'إظهار متابعة المشاهدة على الصفحة الرئيسية';

  @override
  String get permissionDeniedContinueWatching => 'الإذن مطلوب لإظهار متابعة المشاهدة';

  @override
  String get interface => 'الواجهة';

  @override
  String get system => 'النظام';

  @override
  String get accentColor => 'لون التمييز';

  @override
  String get miscellaneous => 'متنوع';

  @override
  String get brightnessScheduler => 'مجدول السطوع';

  @override
  String get screensaverSettings => 'إعدادات شاشة التوقف';

  @override
  String get screensaverClockStyle => 'نمط ساعة شاشة التوقف';

  @override
  String get screensaverAnimation => 'Screensaver Animation';

  @override
  String get screensaverAnimationBounce => 'DVD Bounce';

  @override
  String get screensaverAnimationBounceSubtitle => 'Classic floating DVD logo bounce with wall color shifts';

  @override
  String get screensaverAnimationFade => 'Minimal Fade';

  @override
  String get screensaverAnimationFadeSubtitle => 'Smooth fade out and in at new positions';

  @override
  String get screensaverAnimationScatter => 'Character Scatter';

  @override
  String get screensaverAnimationScatterSubtitle => 'Playful bouncing characters';

  @override
  String get dataUsagePeriod => 'فترة استخدام البيانات';

  @override
  String get notificationAccess => 'الوصول إلى الإشعارات';

  @override
  String get granted => 'مُمنوح';

  @override
  String get permissionRequired => 'الإذن مطلوب';

  @override
  String get systemWidePopupAlert => 'تنبيه منبثق على مستوى النظام';

  @override
  String get overlayPermissionRequired => 'إذن التراكب مطلوب';

  @override
  String get enabled => 'مفعّل';

  @override
  String get disabled => 'معطّل';

  @override
  String get showAppNamesBelowIcons => 'إظهار أسماء التطبيقات أسفل الأيقونات';

  @override
  String get dataUsage => 'استخدام البيانات';

  @override
  String get networkIndicator => 'مؤشر الشبكة';

  @override
  String get homeButtonFix => 'إصلاح زر الصفحة الرئيسية (Google TV)';

  @override
  String get startOnBoot => 'التشغيل عند بدء الجهاز (Google TV / Fire TV)';

  @override
  String get appLanguage => 'اللغة';

  @override
  String get systemDefault => 'افتراضي النظام';

  @override
  String get english => 'الإنجليزية';

  @override
  String get spanish => 'الإسبانية';

  @override
  String get ukrainian => 'الأوكرانية';

  @override
  String get chinese => 'الصينية';

  @override
  String get french => 'الفرنسية';

  @override
  String get german => 'الألمانية';

  @override
  String get japanese => 'اليابانية';

  @override
  String get portuguese => 'البرتغالية';

  @override
  String get russian => 'الروسية';

  @override
  String get italian => 'الإيطالية';

  @override
  String get hindi => 'الهندية';

  @override
  String get korean => 'الكورية';

  @override
  String get arabic => 'العربية';

  @override
  String get turkish => 'التركية';

  @override
  String get slovenian => 'السلوفينية';

  @override
  String get hidePersistentNotifications => 'إخفاء الإشعارات الدائمة';

  @override
  String get hidePersistentNotificationsDesc => 'إخفاء إشعارات خدمات الخلفية والنظام';

  @override
  String get blockedNotificationApps => 'التطبيقات المحظورة';

  @override
  String get blockAppNotifications => 'حظر الإشعارات';

  @override
  String get unblockAppNotifications => 'إلغاء حظر الإشعارات';

  @override
  String get noBlockedApps => 'لا توجد تطبيقات محظورة';

  @override
  String get persistentNotification => 'دائم';

  @override
  String get unblockAll => 'إلغاء حظر الكل';

  @override
  String get weather => 'الطقس';

  @override
  String get showWeatherWarnings => 'إظهار تحذيرات الطقس والأمطار';

  @override
  String get temperatureUnit => 'وحدة درجة الحرارة';

  @override
  String get celsius => 'مئوية (°C)';

  @override
  String get fahrenheit => 'فهرنهايت (°F)';

  @override
  String get breezyWeatherSetupHint => 'قم بتثبيت تطبيق Breezy Weather وتفعيل \'مشاركة البيانات المحلية\' في إعداداته لعرض الطقس وتحذيرات الأمطار.';

  @override
  String get displayAndScreensaver => 'الشاشة وشاشة التوقف';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get continueWatchingDescription => 'عرض الأفلام والبرامج التلفزيونية التي تمت مشاهدتها مؤخرًا على الشاشة الرئيسية';

  @override
  String get continueWatchingPermissionDesc => 'يلزم الحصول على إذن خاص لقراءة سجل المشاهدة من تطبيقات التلفزيون:';

  @override
  String get requestPermission => 'طلب الإذن';

  @override
  String get dismiss => 'تجاهل';

  @override
  String get openApp => 'فتح';

  @override
  String get notificationOptions => 'خيارات الإشعار';

  @override
  String get noBlockedAppsDesc => 'يُسمح لجميع التطبيقات حاليًا بإظهار الإشعارات';

  @override
  String get notificationsAllowed => 'الإشعارات مسموحة';

  @override
  String get notificationsBlocked => 'الإشعارات محظورة';

  @override
  String get dpadDismissHint => 'يسار: تجاهل • موافق: خيارات';

  @override
  String get reclaimSettingsTitle => 'Fire TV & Reclaim';

  @override
  String get reclaimSectionSetup => 'Setup';

  @override
  String get reclaimImportProvision => 'Import provision.json';

  @override
  String reclaimProvisionNotFound(String paths) {
    return 'Not found in $paths';
  }

  @override
  String get reclaimStorageAccess => 'Storage access';

  @override
  String get reclaimAllowed => 'Allowed';

  @override
  String get reclaimAllow => 'Allow';

  @override
  String get reclaimSectionHomeScreen => 'Home screen';

  @override
  String get reclaimShortcutsRow => 'System settings row';

  @override
  String get reclaimRowPosition => 'Row position';

  @override
  String get reclaimShortcutsInRow => 'Shortcuts in the row';

  @override
  String get reclaimSectionInputs => 'HDMI inputs';

  @override
  String get reclaimInputsRow => 'Inputs row';

  @override
  String get reclaimHidden => 'Hidden';

  @override
  String get reclaimStandby => 'Standby';

  @override
  String get reclaimNoInputs => 'No HDMI inputs found. Fire TV sticks have none.';

  @override
  String get reclaimSwitchingMethod => 'Switching method';

  @override
  String get reclaimSectionSystemSettings => 'System settings';

  @override
  String get reclaimSectionFireOs => 'Fire OS';

  @override
  String get reclaimHideAmazonApps => 'Hide Amazon system apps';

  @override
  String get reclaimHideAmazonAppsHint => 'Hides them again, including ones you unhid';

  @override
  String reclaimHidAmazonApps(String count) {
    return 'Hid $count Amazon apps';
  }

  @override
  String get reclaimFireOsHomeInfo => 'Fire OS always sends the Home button to Amazon\'s home screen and has no setting for the default launcher. firetv-reclaim\'s HomeRedirect helper (set up over ADB) sends Home here instead, so this launcher acts as the home screen.';

  @override
  String get reclaimCancel => 'Cancel';

  @override
  String get reclaimOk => 'OK';

  @override
  String get reclaimImport => 'Import';

  @override
  String get reclaimImportProvisionQuestion => 'Import provision.json?';

  @override
  String get reclaimImportProvisionWarning => 'Settings, hidden apps and wallpaper from the file replace the current ones. If the file has categories, the home screen layout is replaced too.';

  @override
  String reclaimNoProvision(String paths) {
    return 'No provision.json in $paths';
  }

  @override
  String reclaimCouldNotRead(String path, String reason) {
    return 'Couldn\'t read $path: $reason';
  }

  @override
  String reclaimImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get reclaimStorageDenied => 'Storage access was denied';

  @override
  String get reclaimShowOnHomeScreen => 'Show on the home screen';

  @override
  String get reclaimSwitchNow => 'Switch now';

  @override
  String get reclaimNoMethodCouldSwitch => 'No method could switch';

  @override
  String reclaimStartedWith(String strategy) {
    return 'Started with $strategy';
  }

  @override
  String get reclaimRowTop => 'Top';

  @override
  String get reclaimRowAfter1 => 'After the 1st row';

  @override
  String get reclaimRowAfter2 => 'After the 2nd row';

  @override
  String get reclaimRowAfter3 => 'After the 3rd row';

  @override
  String reclaimRowAfterN(String n) {
    return 'After row $n';
  }

  @override
  String get reclaimRowBottom => 'Bottom';

  @override
  String get reclaimMethodAuto => 'Automatic';

  @override
  String get reclaimMethodAmazonPlayer => 'Fire OS input player';

  @override
  String get reclaimMethodTunenowInputId => 'tunenow, inputId only';

  @override
  String get reclaimMethodTunenowInputIdSnake => 'tunenow, input_id only';

  @override
  String get reclaimMethodPassthrough => 'Standard intent';

  @override
  String get reclaimMethodTvview => 'Built-in player';

  @override
  String get reclaimMethodAmazonPlayerDesc => 'Amazon\'s PassthroughPlayerActivity with the input\'s channel URI';

  @override
  String get reclaimMethodTunenowDesc => 'tvinput://tunenow with both inputId and input_id';

  @override
  String get reclaimMethodPassthroughDesc => 'VIEW of the passthrough channel URI (stock Android TV)';

  @override
  String get reclaimMethodTvviewDesc => 'The input full screen in the launcher\'s own TvView. Back returns home';

  @override
  String get reclaimShortcutNetwork => 'Network';

  @override
  String get reclaimShortcutDisplay => 'Display';

  @override
  String get reclaimShortcutSound => 'Sound';

  @override
  String get reclaimShortcutApps => 'Apps';

  @override
  String get reclaimShortcutBluetooth => 'Bluetooth';

  @override
  String get reclaimShortcutScreensaver => 'Screensaver';

  @override
  String get reclaimShortcutDateTime => 'Date & time';

  @override
  String get reclaimShortcutLanguage => 'Language';

  @override
  String get reclaimShortcutStorage => 'Storage';

  @override
  String get reclaimShortcutDeveloper => 'Developer options';

  @override
  String get reclaimShortcutAbout => 'About';

  @override
  String get reclaimChooseFile => 'Choose a file';

  @override
  String get reclaimChoosePicture => 'Choose a picture';

  @override
  String get reclaimChooseWallpaper => 'Choose a wallpaper';

  @override
  String get reclaimNoMatchingFiles => 'No matching files in this folder.';

  @override
  String get reclaimCantPreview => 'Can\'t preview this file';

  @override
  String get reclaimBackToDevice => 'Back goes to the connected device';

  @override
  String get reclaimBackToDeviceHint => 'In the built-in player. Hold Back to return to the home screen';

  @override
  String get reclaimDiagnostics => 'Diagnostics';

  @override
  String get reclaimDiagnosticsHint => 'Versions, inputs, provision.json and settings, for bug reports';
}
