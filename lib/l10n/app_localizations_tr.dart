import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get aboutFlauncher => 'Reclaim Launcher Hakkında';

  @override
  String get addCategory => 'Kategori ekle';

  @override
  String get addSection => 'Bölüm ekle';

  @override
  String get alphabetical => 'Alfabetik';

  @override
  String get appCardHighlightAnimation => 'Uygulama kartı vurgulama animasyonu';

  @override
  String get appInfo => 'Uygulama bilgisi';

  @override
  String get appKeyClick => 'Tuşa basıldığında tıklama sesi';

  @override
  String get applications => 'Uygulamalar';

  @override
  String get autoHideAppBar => 'Durum çubuğunu otomatik gizle';

  @override
  String get backButtonAction => 'Geri düğmesi eylemi';

  @override
  String get category => 'Kategori';

  @override
  String get categories => 'Kategoriler';

  @override
  String get columnCount => 'Sütun sayısı';

  @override
  String get date => 'Tarih';

  @override
  String get dateAndTimeFormat => 'Tarih ve saat biçimi';

  @override
  String get delete => 'Sil';

  @override
  String get dialogOptionBackButtonActionDoNothing => 'Hiçbir şey yapma';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'Ekran koruyucuyu göster';

  @override
  String get dialogOptionBackButtonActionShowClock => 'Saati göster';

  @override
  String get dialogTextNoFileExplorer => 'Resim seçmek için lütfen bir dosya gezgini yükleyin.';

  @override
  String get dialogTitleBackButtonAction => 'Geri düğmesi eylemini seçin';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (Kategori)';
  }

  @override
  String formattedDate(String dateString) {
    return 'Biçimlendirilmiş tarih: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'Biçimlendirilmiş saat: $timeString';
  }

  @override
  String get gradient => 'Gradyan';

  @override
  String get favoriteApps => 'Favori Uygulamalar';

  @override
  String get grid => 'Izgara';

  @override
  String get height => 'Yükseklik';

  @override
  String get hide => 'Gizle';

  @override
  String get hiddenApplications => 'Gizli Uygulamalar';

  @override
  String get launcherSections => 'Bölümler';

  @override
  String get layout => 'Düzen';

  @override
  String get loading => 'Yükleniyor';

  @override
  String get manual => 'Manuel';

  @override
  String get modifySection => 'Bölümü değiştir';

  @override
  String get mustNotBeEmpty => 'Boş bırakılamaz';

  @override
  String get name => 'Ad';

  @override
  String get newSection => 'Yeni bölüm';

  @override
  String get noDateFormatSpecified => 'Tarih biçimi belirtilmedi';

  @override
  String get noTimeFormatSpecified => 'Saat biçimi belirtilmedi';

  @override
  String get nonTvApplications => 'TV Dışı Uygulamalar';

  @override
  String get open => 'Aç';

  @override
  String get orSelectFormatSpecifiers => 'Veya biçim belirteçlerini seçin';

  @override
  String get picture => 'Resim';

  @override
  String removeFrom(String name) {
    return '$name öğesinden kaldır';
  }

  @override
  String get renameCategory => 'Kategoriyi yeniden adlandır';

  @override
  String get reorder => 'Yeniden sırala';

  @override
  String get row => 'Satır';

  @override
  String get rowHeight => 'Satır yüksekliği';

  @override
  String get save => 'Kaydet';

  @override
  String get spacer => 'Ayırıcı';

  @override
  String get spacerMaxHeightRequirement => '0\'dan büyük ve 500\'den küçük veya eşit olmalıdır';

  @override
  String get statusBar => 'Durum çubuğu';

  @override
  String get settings => 'Ayarlar';

  @override
  String get show => 'Göster';

  @override
  String get showCategoryTitles => 'Kategori başlıklarını göster';

  @override
  String get showCategoryAppCount => 'Kategorilerde uygulama sayısını göster';

  @override
  String get themes => 'Temalar';

  @override
  String get hideHighlightOutlineOnHomescreen => 'Ana ekranda vurgu anahattını gizle';

  @override
  String get appSelectorTransitionAnimation => 'Uygulama seçici geçiş animasyonu';

  @override
  String get sort => 'Sırala';

  @override
  String get systemSettings => 'Sistem ayarları';

  @override
  String textAboutDialog(String repoUrl) {
    return 'Reclaim Launcher is a fork of LTvLauncher by LeanBitLab, itself based on FLauncher.\n\nSource code available at $repoUrl.';
  }

  @override
  String get textEmptyCategory => 'Bu kategori boş.';

  @override
  String get time => 'Saat';

  @override
  String get titleStatusBarSettingsPage => 'Durum çubuğunda neyin görüntüleneceğini seçin';

  @override
  String get tvApplications => 'TV Uygulamaları';

  @override
  String get type => 'Tür';

  @override
  String get typeInTheDateFormat => 'Tarih biçimini yazın';

  @override
  String get typeInTheHourFormat => 'Saat biçimini yazın';

  @override
  String get uninstall => 'Kaldır';

  @override
  String get wallpaper => 'Duvar kağıdı';

  @override
  String get withEllipsisAddTo => 'Şuraya ekle...';

  @override
  String get timeBasedWallpaper => 'Zamana dayalı duvar kağıdı';

  @override
  String get pickDayWallpaper => 'Gündüz duvar kağıdını seç';

  @override
  String get pickNightWallpaper => 'Gece duvar kağıdını seç';

  @override
  String get accessibility => 'Erişilebilirlik';

  @override
  String get defaultLauncherIsDefault => 'Reclaim Launcher varsayılan başlatıcıdır';

  @override
  String get defaultLauncherNotDefault => 'Reclaim Launcher varsayılan başlatıcı değildir';

  @override
  String get setAsDefaultLauncher => 'Varsayılan başlatıcı olarak ayarla';

  @override
  String get defaultLauncherDescription => 'Varsayılan başlatıcı olarak ayarlandığında, Ana Sayfa düğmesi her zaman Reclaim Launcher\'a döner. TV de doğrudan Reclaim Launcher\'da başlar.';

  @override
  String get inputs => 'Girişler';

  @override
  String get inputSources => 'Giriş Kaynakları';

  @override
  String get backupAndRestore => 'Yedekleme ve Geri Yükleme';

  @override
  String get exportBackup => 'Yedeği Dışa Aktar';

  @override
  String get importBackup => 'Yedeği İçe Aktar';

  @override
  String exportSuccess(String path) {
    return 'Yedek başarıyla $path konumuna dışa aktarıldı';
  }

  @override
  String get importSuccess => 'Yedek başarıyla içe aktarıldı';

  @override
  String get importConfirm => 'Yedeği içe aktarmak istediğinizden emin misiniz? Bu işlem mevcut ayarlarınızın ve düzeninizin üzerine yazacaktır.';

  @override
  String importError(String error) {
    return 'Yedek içe aktarılamadı: $error';
  }

  @override
  String exportError(String error) {
    return 'Yedek dışa aktarılamadı: $error';
  }

  @override
  String get shareBackup => 'Yedeği Paylaş';

  @override
  String get shareBackupDescription => 'Yedeği yerel ağdaki diğer cihazlarla paylaş';

  @override
  String get stopSharing => 'Paylaşımı Durdur';

  @override
  String get localNetworkSharingActive => 'Yerel ağ paylaşımı etkin!';

  @override
  String get localNetworkSharingInstructions => 'Başka bir cihazı aynı Wi-Fi ağına bağlayın ve bir web tarayıcısında aşağıdaki URL\'yi açın:';

  @override
  String get localNetworkSharingDetails => 'Buradan TV ayarlarınızı/düzeninizi indirebilir veya bir yedek dosyasını bu TV\'ye geri yükleyebilirsiniz.';

  @override
  String failedToStartServer(String error) {
    return 'Paylaşım sunucusu başlatılamadı: $error';
  }

  @override
  String get notificationBell => 'Bildirim Zili';

  @override
  String get autoHideNotificationBell => 'Bildirim Zilini otomatik gizle';

  @override
  String get continueWatching => 'İzlemeye Devam Et';

  @override
  String get showContinueWatchingOnHome => 'Ana Ekranda İzlemeye Devam Et\'i göster';

  @override
  String get permissionDeniedContinueWatching => 'İzlemeye Devam Et\'i göstermek için izin gerekli';

  @override
  String get interface => 'Arayüz';

  @override
  String get system => 'Sistem';

  @override
  String get accentColor => 'Vurgu Rengi';

  @override
  String get miscellaneous => 'Çeşitli';

  @override
  String get brightnessScheduler => 'Parlaklık Zamanlayıcısı';

  @override
  String get screensaverSettings => 'Ekran Koruyucu Ayarları';

  @override
  String get screensaverClockStyle => 'Ekran Koruyucu Saat Stili';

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
  String get dataUsagePeriod => 'Veri Kullanım Dönemi';

  @override
  String get notificationAccess => 'Bildirim Erişimi';

  @override
  String get granted => 'Verildi';

  @override
  String get permissionRequired => 'İzin Gerekli';

  @override
  String get systemWidePopupAlert => 'Sistem Geneli Açılır Pencere Uyarısı';

  @override
  String get overlayPermissionRequired => 'Kaplama İzni Gerekli';

  @override
  String get enabled => 'Etkin';

  @override
  String get disabled => 'Devre Dışı';

  @override
  String get showAppNamesBelowIcons => 'Uygulama adlarını simgelerin altında göster';

  @override
  String get dataUsage => 'Veri Kullanımı';

  @override
  String get networkIndicator => 'Ağ Göstergesi';

  @override
  String get homeButtonFix => 'Ana Sayfa Düğmesi Düzeltmesi (Google TV)';

  @override
  String get startOnBoot => 'Açılışta başlat (Google TV / Fire TV)';

  @override
  String get appLanguage => 'Dil';

  @override
  String get systemDefault => 'Sistem Varsayılanı';

  @override
  String get english => 'İngilizce';

  @override
  String get spanish => 'İspanyolca';

  @override
  String get ukrainian => 'Ukraynaca';

  @override
  String get chinese => 'Çince';

  @override
  String get french => 'Fransızca';

  @override
  String get german => 'Almanca';

  @override
  String get japanese => 'Japonca';

  @override
  String get portuguese => 'Portekizce';

  @override
  String get russian => 'Rusça';

  @override
  String get italian => 'İtalyanca';

  @override
  String get hindi => 'Hintçe';

  @override
  String get korean => 'Korece';

  @override
  String get arabic => 'Arapça';

  @override
  String get turkish => 'Türkçe';

  @override
  String get slovenian => 'Slovence';

  @override
  String get hidePersistentNotifications => 'Kalıcı Bildirimleri Gizle';

  @override
  String get hidePersistentNotificationsDesc => 'Arka plan servisi ve sistem bildirimlerini gizle';

  @override
  String get blockedNotificationApps => 'Engellenen Uygulamalar';

  @override
  String get blockAppNotifications => 'Bildirimleri Engelle';

  @override
  String get unblockAppNotifications => 'Bildirim Engelini Kaldır';

  @override
  String get noBlockedApps => 'Engellenen uygulama yok';

  @override
  String get persistentNotification => 'Kalıcı';

  @override
  String get unblockAll => 'Tümünün Engelini Kaldır';

  @override
  String get weather => 'Hava Durumu';

  @override
  String get showWeatherWarnings => 'Hava Durumu ve Yağmur Uyarılarını Göster';

  @override
  String get temperatureUnit => 'Sıcaklık Birimi';

  @override
  String get celsius => 'Celsius (°C)';

  @override
  String get fahrenheit => 'Fahrenheit (°F)';

  @override
  String get breezyWeatherSetupHint => 'Hava durumu ve yağmur uyarılarını görmek için Breezy Weather\'ı yükleyin ve ayarlarından \'Yerel veri paylaşımı\' / \'Gadgetbridge\' özelliğini etkinleştirin.';

  @override
  String get displayAndScreensaver => 'Ekran ve Ekran Koruyucu';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get continueWatchingDescription => 'Son izlenen filmleri ve dizileri ana ekranda göster';

  @override
  String get continueWatchingPermissionDesc => 'TV uygulamalarından izleme geçmişini okumak için özel izin gereklidir:';

  @override
  String get requestPermission => 'İzin İste';

  @override
  String get dismiss => 'Kapat';

  @override
  String get openApp => 'Aç';

  @override
  String get notificationOptions => 'Bildirim Seçenekleri';

  @override
  String get noBlockedAppsDesc => 'Şu anda tüm uygulamaların bildirim göstermesine izin veriliyor';

  @override
  String get notificationsAllowed => 'Bildirimlere İzin Verildi';

  @override
  String get notificationsBlocked => 'Bildirimler Engellendi';

  @override
  String get dpadDismissHint => 'Sol: Kapat • Tamam: Seçenekler';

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
