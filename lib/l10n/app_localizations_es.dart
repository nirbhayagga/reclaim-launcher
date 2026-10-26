import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get aboutFlauncher => 'Acerca de Reclaim Launcher';

  @override
  String get addCategory => 'Agregar categoría';

  @override
  String get addSection => 'Agregar sección';

  @override
  String get alphabetical => 'Alfabético';

  @override
  String get appCardHighlightAnimation => 'Resaltar aplicaciones';

  @override
  String get appInfo => 'Datos de la aplicación';

  @override
  String get appKeyClick => 'Sonido al presionar una tecla';

  @override
  String get applications => 'Aplicaciones';

  @override
  String get autoHideAppBar => 'Ocultar barra de estado automáticamente';

  @override
  String get backButtonAction => 'Acción del botón \'Atrás\'';

  @override
  String get category => 'Categoría';

  @override
  String get categories => 'Categorías';

  @override
  String get columnCount => 'Cantidad de columnas';

  @override
  String get date => 'Fecha';

  @override
  String get dateAndTimeFormat => 'Formato de fecha y hora';

  @override
  String get delete => 'Eliminar';

  @override
  String get dialogOptionBackButtonActionDoNothing => 'Nada';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'Mostrar salvapantallas';

  @override
  String get dialogOptionBackButtonActionShowClock => 'Mostrar reloj';

  @override
  String get dialogTextNoFileExplorer => 'Por favor, instale un gestor de archivos para seleccionar una imagen.';

  @override
  String get dialogTitleBackButtonAction => 'Elegir la acción del botón \'Atrás\'';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (Categoría)';
  }

  @override
  String formattedDate(String dateString) {
    return 'Fecha con formato: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'Hora con formato: $timeString';
  }

  @override
  String get gradient => 'Gradiente';

  @override
  String get favoriteApps => 'Apps Favoritas';

  @override
  String get grid => 'Cuadrícula';

  @override
  String get height => 'Altura';

  @override
  String get hide => 'Ocultar';

  @override
  String get hiddenApplications => 'Aplicaciones ocultas';

  @override
  String get launcherSections => 'Secciones';

  @override
  String get layout => 'Distribución';

  @override
  String get loading => 'Cargando';

  @override
  String get manual => 'Manual';

  @override
  String get modifySection => 'Modificar sección';

  @override
  String get mustNotBeEmpty => 'No debe estar vacío';

  @override
  String get name => 'Nombre';

  @override
  String get newSection => 'Nueva sección';

  @override
  String get noDateFormatSpecified => 'Sin formato de fecha';

  @override
  String get noTimeFormatSpecified => 'Sin formato de hora';

  @override
  String get nonTvApplications => 'Otras aplicaciones';

  @override
  String get open => 'Abrir';

  @override
  String get orSelectFormatSpecifiers => 'O seleccione especificadores de formato';

  @override
  String get picture => 'Imagen';

  @override
  String removeFrom(String name) {
    return 'Eliminar de $name';
  }

  @override
  String get renameCategory => 'Renombrar categoría';

  @override
  String get reorder => 'Reordenar';

  @override
  String get row => 'Fila';

  @override
  String get rowHeight => 'Altura de fila';

  @override
  String get save => 'Guardar';

  @override
  String get spacer => 'Espaciador';

  @override
  String get spacerMaxHeightRequirement => 'Debe ser mayor a cero y menor o igual a 500';

  @override
  String get statusBar => 'Barra de estado';

  @override
  String get settings => 'Ajustes';

  @override
  String get show => 'Mostrar';

  @override
  String get showCategoryTitles => 'Mostrar títulos de categorías';

  @override
  String get showCategoryAppCount => 'Mostrar recuento de aplicaciones en categorías';

  @override
  String get themes => 'Temas';

  @override
  String get hideHighlightOutlineOnHomescreen => 'Ocultar el contorno de resaltado en la pantalla de inicio';

  @override
  String get appSelectorTransitionAnimation => 'Animación de transición del selector de aplicaciones';

  @override
  String get sort => 'Orden';

  @override
  String get systemSettings => 'Ajustes del sistema';

  @override
  String textAboutDialog(String repoUrl) {
    return 'Reclaim Launcher is a fork of LTvLauncher by LeanBitLab, itself based on FLauncher.\n\nSource code available at $repoUrl.';
  }

  @override
  String get textEmptyCategory => 'Esta categoría está vacía.';

  @override
  String get time => 'Hora';

  @override
  String get titleStatusBarSettingsPage => 'Elija la información a mostrar en la barra de estado';

  @override
  String get tvApplications => 'Aplicaciones del televisor';

  @override
  String get type => 'Tipo';

  @override
  String get typeInTheDateFormat => 'Escriba el formato de fecha';

  @override
  String get typeInTheHourFormat => 'Escriba el formato de hora';

  @override
  String get uninstall => 'Desinstalar';

  @override
  String get wallpaper => 'Fondo de pantalla';

  @override
  String get withEllipsisAddTo => 'Añadir a...';

  @override
  String get timeBasedWallpaper => 'Fondo de pantalla según hora';

  @override
  String get pickDayWallpaper => 'Elegir fondo de pantalla diurno';

  @override
  String get pickNightWallpaper => 'Elegir fondo de pantalla nocturno';

  @override
  String get accessibility => 'Accesibilidad';

  @override
  String get defaultLauncherIsDefault => 'Reclaim Launcher es el lanzador predeterminado';

  @override
  String get defaultLauncherNotDefault => 'Reclaim Launcher no es el lanzador predeterminado';

  @override
  String get setAsDefaultLauncher => 'Establecer como lanzador predeterminado';

  @override
  String get defaultLauncherDescription => 'Cuando se establece como lanzador predeterminado, el botón de inicio siempre regresará a Reclaim Launcher. El TV también iniciará directamente en Reclaim Launcher.';

  @override
  String get inputs => 'Entradas';

  @override
  String get inputSources => 'Fuentes de Entrada';

  @override
  String get backupAndRestore => 'Copia de seguridad y restauración';

  @override
  String get exportBackup => 'Exportar copia de seguridad';

  @override
  String get importBackup => 'Importar copia de seguridad';

  @override
  String exportSuccess(String path) {
    return 'Copia de seguridad exportada con éxito a $path';
  }

  @override
  String get importSuccess => 'Copia de seguridad importada con éxito';

  @override
  String get importConfirm => '¿Está seguro de que desea importar la copia de seguridad? Esto sobrescribirá su configuración y diseño actuales.';

  @override
  String importError(String error) {
    return 'Error al importar la copia de seguridad: $error';
  }

  @override
  String exportError(String error) {
    return 'Error al exportar la copia de seguridad: $error';
  }

  @override
  String get shareBackup => 'Compartir copia';

  @override
  String get shareBackupDescription => 'Comparta la copia de seguridad con otros dispositivos en la red local';

  @override
  String get stopSharing => 'Detener uso compartido';

  @override
  String get localNetworkSharingActive => '¡El uso compartido en red local está activo!';

  @override
  String get localNetworkSharingInstructions => 'Conecte otro dispositivo a la misma red Wi-Fi y abra la siguiente URL en un navegador web:';

  @override
  String get localNetworkSharingDetails => 'Aquí puede descargar la configuración/diseño de su TV o subir un archivo de copia de seguridad a esta TV.';

  @override
  String failedToStartServer(String error) {
    return 'Error al iniciar el servidor de uso compartido: $error';
  }

  @override
  String get notificationBell => 'Campana de notificaciones';

  @override
  String get autoHideNotificationBell => 'Ocultar campana de notificaciones automáticamente';

  @override
  String get continueWatching => 'Continuar viendo';

  @override
  String get showContinueWatchingOnHome => 'Mostrar Continuar viendo en Inicio';

  @override
  String get permissionDeniedContinueWatching => 'Se requiere permiso para mostrar Continuar viendo';

  @override
  String get interface => 'Interfaz';

  @override
  String get system => 'Sistema';

  @override
  String get accentColor => 'Color de acento';

  @override
  String get miscellaneous => 'Miscelánea';

  @override
  String get brightnessScheduler => 'Programador de brillo';

  @override
  String get screensaverSettings => 'Ajustes del salvapantallas';

  @override
  String get screensaverClockStyle => 'Estilo de reloj del salvapantallas';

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
  String get dataUsagePeriod => 'Período de uso de datos';

  @override
  String get notificationAccess => 'Acceso a notificaciones';

  @override
  String get granted => 'Concedido';

  @override
  String get permissionRequired => 'Permiso requerido';

  @override
  String get systemWidePopupAlert => 'Alerta emergente del sistema';

  @override
  String get overlayPermissionRequired => 'Permiso de superposición requerido';

  @override
  String get enabled => 'Habilitado';

  @override
  String get disabled => 'Deshabilitado';

  @override
  String get showAppNamesBelowIcons => 'Mostrar nombres debajo de los iconos';

  @override
  String get dataUsage => 'Uso de datos';

  @override
  String get networkIndicator => 'Indicador de red';

  @override
  String get homeButtonFix => 'Corrección del botón Inicio (Google TV)';

  @override
  String get startOnBoot => 'Iniciar al encender (Google TV / Fire TV)';

  @override
  String get appLanguage => 'Idioma';

  @override
  String get systemDefault => 'Predeterminado del sistema';

  @override
  String get english => 'Inglés';

  @override
  String get spanish => 'Español';

  @override
  String get ukrainian => 'Ucraniano';

  @override
  String get chinese => 'Chino';

  @override
  String get french => 'Francés';

  @override
  String get german => 'Alemán';

  @override
  String get japanese => 'Japonés';

  @override
  String get portuguese => 'Portugués';

  @override
  String get russian => 'Ruso';

  @override
  String get italian => 'Italiano';

  @override
  String get hindi => 'Hindi';

  @override
  String get korean => 'Coreano';

  @override
  String get arabic => 'Árabe';

  @override
  String get turkish => 'Turco';

  @override
  String get slovenian => 'Esloveno';

  @override
  String get hidePersistentNotifications => 'Ocultar notificaciones persistentes';

  @override
  String get hidePersistentNotificationsDesc => 'Ocultar notificaciones de servicios en segundo plano y del sistema';

  @override
  String get blockedNotificationApps => 'Aplicaciones bloqueadas';

  @override
  String get blockAppNotifications => 'Bloquear notificaciones';

  @override
  String get unblockAppNotifications => 'Desbloquear notificaciones';

  @override
  String get noBlockedApps => 'No hay aplicaciones bloqueadas';

  @override
  String get persistentNotification => 'Persistente';

  @override
  String get unblockAll => 'Desbloquear todo';

  @override
  String get weather => 'Clima';

  @override
  String get showWeatherWarnings => 'Mostrar alertas de lluvia y clima';

  @override
  String get temperatureUnit => 'Unidad de temperatura';

  @override
  String get celsius => 'Celsius (°C)';

  @override
  String get fahrenheit => 'Fahrenheit (°F)';

  @override
  String get breezyWeatherSetupHint => 'Instala Breezy Weather y activa \'Compartir datos locales\' / \'Gadgetbridge\' en sus ajustes para ver el clima y avisos de lluvia.';

  @override
  String get displayAndScreensaver => 'Pantalla y salvapantallas';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get continueWatchingDescription => 'Mostrar películas y series vistas recientemente en la pantalla de inicio';

  @override
  String get continueWatchingPermissionDesc => 'Se requiere un permiso especial para leer el historial de reproducción de las aplicaciones de TV:';

  @override
  String get requestPermission => 'Solicitar permiso';

  @override
  String get dismiss => 'Descartar';

  @override
  String get openApp => 'Abrir';

  @override
  String get notificationOptions => 'Opciones de notificación';

  @override
  String get noBlockedAppsDesc => 'Todas las aplicaciones tienen permitido mostrar notificaciones';

  @override
  String get notificationsAllowed => 'Notificaciones permitidas';

  @override
  String get notificationsBlocked => 'Notificaciones bloqueadas';

  @override
  String get dpadDismissHint => 'Izquierda: Descartar • OK: Opciones';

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
