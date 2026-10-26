import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get aboutFlauncher => 'Sobre o Reclaim Launcher';

  @override
  String get addCategory => 'Adicionar categoria';

  @override
  String get addSection => 'Adicionar seção';

  @override
  String get alphabetical => 'Alfabético';

  @override
  String get appCardHighlightAnimation => 'Animação de destaque do cartão do app';

  @override
  String get appInfo => 'Informações do app';

  @override
  String get appKeyClick => 'Som de clique ao pressionar tecla';

  @override
  String get applications => 'Aplicativos';

  @override
  String get autoHideAppBar => 'Ocultar barra de status automaticamente';

  @override
  String get backButtonAction => 'Ação do botão voltar';

  @override
  String get category => 'Categoria';

  @override
  String get categories => 'Categorias';

  @override
  String get columnCount => 'Contagem de colunas';

  @override
  String get date => 'Data';

  @override
  String get dateAndTimeFormat => 'Formato de data e hora';

  @override
  String get delete => 'Excluir';

  @override
  String get dialogOptionBackButtonActionDoNothing => 'Não fazer nada';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'Mostrar protetor de tela';

  @override
  String get dialogOptionBackButtonActionShowClock => 'Mostrar relógio';

  @override
  String get dialogTextNoFileExplorer => 'Por favor, instale um explorador de arquivos para escolher uma imagem.';

  @override
  String get dialogTitleBackButtonAction => 'Escolha a ação do botão voltar';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (Categoria)';
  }

  @override
  String formattedDate(String dateString) {
    return 'Data formatada: $dateString';
  }

  @override
  String formattedTime(String timeString) {
    return 'Hora formatada: $timeString';
  }

  @override
  String get gradient => 'Gradiente';

  @override
  String get favoriteApps => 'Apps favoritos';

  @override
  String get grid => 'Grade';

  @override
  String get height => 'Altura';

  @override
  String get hide => 'Ocultar';

  @override
  String get hiddenApplications => 'Apps ocultos';

  @override
  String get launcherSections => 'Seções';

  @override
  String get layout => 'Layout';

  @override
  String get loading => 'Carregando';

  @override
  String get manual => 'Manual';

  @override
  String get modifySection => 'Modificar seção';

  @override
  String get mustNotBeEmpty => 'Não pode estar vazio';

  @override
  String get name => 'Nome';

  @override
  String get newSection => 'Nova seção';

  @override
  String get noDateFormatSpecified => 'Nenhum formato de data especificado';

  @override
  String get noTimeFormatSpecified => 'Nenhum formato de hora especificado';

  @override
  String get nonTvApplications => 'Apps não-TV';

  @override
  String get open => 'Abrir';

  @override
  String get orSelectFormatSpecifiers => 'Ou selecione especificadores de formato';

  @override
  String get picture => 'Imagem';

  @override
  String removeFrom(String name) {
    return 'Remover de $name';
  }

  @override
  String get renameCategory => 'Renomear categoria';

  @override
  String get reorder => 'Reordenar';

  @override
  String get row => 'Linha';

  @override
  String get rowHeight => 'Altura da linha';

  @override
  String get save => 'Salvar';

  @override
  String get spacer => 'Espaçador';

  @override
  String get spacerMaxHeightRequirement => 'Deve ser maior que 0 e menor ou igual a 500';

  @override
  String get statusBar => 'Barra de status';

  @override
  String get settings => 'Configurações';

  @override
  String get show => 'Mostrar';

  @override
  String get showCategoryTitles => 'Mostrar títulos das categorias';

  @override
  String get showCategoryAppCount => 'Mostrar contagem de apps nas categorias';

  @override
  String get themes => 'Temas';

  @override
  String get hideHighlightOutlineOnHomescreen => 'Ocultar contorno de destaque na tela inicial';

  @override
  String get appSelectorTransitionAnimation => 'Animação de transição do seletor de apps';

  @override
  String get sort => 'Ordenar';

  @override
  String get systemSettings => 'Configurações do sistema';

  @override
  String textAboutDialog(String repoUrl) {
    return 'Reclaim Launcher is a fork of LTvLauncher by LeanBitLab, itself based on FLauncher.\n\nSource code available at $repoUrl.';
  }

  @override
  String get textEmptyCategory => 'Esta categoria está vazia.';

  @override
  String get time => 'Hora';

  @override
  String get titleStatusBarSettingsPage => 'Escolha o que exibir na barra de status';

  @override
  String get tvApplications => 'Apps de TV';

  @override
  String get type => 'Tipo';

  @override
  String get typeInTheDateFormat => 'Digite o formato de data';

  @override
  String get typeInTheHourFormat => 'Digite o formato de hora';

  @override
  String get uninstall => 'Desinstalar';

  @override
  String get wallpaper => 'Papel de parede';

  @override
  String get withEllipsisAddTo => 'Adicionar a...';

  @override
  String get timeBasedWallpaper => 'Papel de parede baseado no tempo';

  @override
  String get pickDayWallpaper => 'Escolher papel de parede diurno';

  @override
  String get pickNightWallpaper => 'Escolher papel de parede noturno';

  @override
  String get accessibility => 'Acessibilidade';

  @override
  String get defaultLauncherIsDefault => 'Reclaim Launcher é o launcher padrão';

  @override
  String get defaultLauncherNotDefault => 'Reclaim Launcher não é o launcher padrão';

  @override
  String get setAsDefaultLauncher => 'Definir como launcher padrão';

  @override
  String get defaultLauncherDescription => 'Quando definido como launcher padrão, o botão Home sempre retornará ao Reclaim Launcher. A TV também iniciará diretamente no Reclaim Launcher.';

  @override
  String get inputs => 'Entradas';

  @override
  String get inputSources => 'Fontes de entrada';

  @override
  String get backupAndRestore => 'Backup e Restauração';

  @override
  String get exportBackup => 'Exportar Backup';

  @override
  String get importBackup => 'Importar Backup';

  @override
  String exportSuccess(String path) {
    return 'Backup exportado com sucesso para $path';
  }

  @override
  String get importSuccess => 'Backup importado com sucesso';

  @override
  String get importConfirm => 'Tem certeza de que deseja importar o backup? Isso substituirá suas configurações e layout atuais.';

  @override
  String importError(String error) {
    return 'Falha ao importar backup: $error';
  }

  @override
  String exportError(String error) {
    return 'Falha ao exportar backup: $error';
  }

  @override
  String get shareBackup => 'Compartilhar Backup';

  @override
  String get shareBackupDescription => 'Compartilhar backup com outros dispositivos na rede local';

  @override
  String get stopSharing => 'Parar Compartilhamento';

  @override
  String get localNetworkSharingActive => 'O compartilhamento na rede local está ativo!';

  @override
  String get localNetworkSharingInstructions => 'Conecte outro dispositivo à mesma rede Wi-Fi e abra a seguinte URL em um navegador da web:';

  @override
  String get localNetworkSharingDetails => 'Aqui você pode baixar as configurações/layout da sua TV ou enviar um arquivo de backup de volta para esta TV.';

  @override
  String failedToStartServer(String error) {
    return 'Falha ao iniciar o servidor de compartilhamento: $error';
  }

  @override
  String get notificationBell => 'Sino de Notificação';

  @override
  String get autoHideNotificationBell => 'Ocultar Sino de Notificação automaticamente';

  @override
  String get continueWatching => 'Continuar assistindo';

  @override
  String get showContinueWatchingOnHome => 'Mostrar Continuar assistindo na tela inicial';

  @override
  String get permissionDeniedContinueWatching => 'Permissão necessária para mostrar Continuar assistindo';

  @override
  String get interface => 'Interface';

  @override
  String get system => 'Sistema';

  @override
  String get accentColor => 'Cor de destaque';

  @override
  String get miscellaneous => 'Diversos';

  @override
  String get brightnessScheduler => 'Agendador de brilho';

  @override
  String get screensaverSettings => 'Configurações do protetor de tela';

  @override
  String get screensaverClockStyle => 'Estilo de relógio do protetor de tela';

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
  String get dataUsagePeriod => 'Período de uso de dados';

  @override
  String get notificationAccess => 'Acesso a notificações';

  @override
  String get granted => 'Concedido';

  @override
  String get permissionRequired => 'Permissão Necessária';

  @override
  String get systemWidePopupAlert => 'Alerta pop-up de todo o sistema';

  @override
  String get overlayPermissionRequired => 'Permissão de sobreposição necessária';

  @override
  String get enabled => 'Ativado';

  @override
  String get disabled => 'Desativado';

  @override
  String get showAppNamesBelowIcons => 'Mostrar nomes dos apps abaixo dos ícones';

  @override
  String get dataUsage => 'Uso de dados';

  @override
  String get networkIndicator => 'Indicador de rede';

  @override
  String get homeButtonFix => 'Correção do botão Home (Google TV)';

  @override
  String get startOnBoot => 'Iniciar ao ligar (Google TV / Fire TV)';

  @override
  String get appLanguage => 'Idioma';

  @override
  String get systemDefault => 'Padrão do sistema';

  @override
  String get english => 'Inglês';

  @override
  String get spanish => 'Espanhol';

  @override
  String get ukrainian => 'Ucraniano';

  @override
  String get chinese => 'Chinês';

  @override
  String get french => 'Francês';

  @override
  String get german => 'Alemão';

  @override
  String get japanese => 'Japonês';

  @override
  String get portuguese => 'Português';

  @override
  String get russian => 'Russo';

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
  String get hidePersistentNotifications => 'Ocultar notificações persistentes';

  @override
  String get hidePersistentNotificationsDesc => 'Ocultar notificações de serviços em segundo plano e do sistema';

  @override
  String get blockedNotificationApps => 'Aplicativos bloqueados';

  @override
  String get blockAppNotifications => 'Bloquear notificações';

  @override
  String get unblockAppNotifications => 'Desbloquear notificações';

  @override
  String get noBlockedApps => 'Nenhum aplicativo bloqueado';

  @override
  String get persistentNotification => 'Persistente';

  @override
  String get unblockAll => 'Desbloquear tudo';

  @override
  String get weather => 'Clima';

  @override
  String get showWeatherWarnings => 'Mostrar alertas de chuva e clima';

  @override
  String get temperatureUnit => 'Unidade de temperatura';

  @override
  String get celsius => 'Celsius (°C)';

  @override
  String get fahrenheit => 'Fahrenheit (°F)';

  @override
  String get breezyWeatherSetupHint => 'Instale o Breezy Weather e ative o \'Compartilhamento local de dados\' / \'Gadgetbridge\' nas configurações para ver o clima e alertas de chuva.';

  @override
  String get displayAndScreensaver => 'Tela e protetor de tela';

  @override
  String get notifications => 'Notificações';

  @override
  String get continueWatchingDescription => 'Mostrar filmes e programas assistidos recentemente na tela inicial';

  @override
  String get continueWatchingPermissionDesc => 'É necessária uma permissão especial para ler o histórico de reprodução:';

  @override
  String get requestPermission => 'Solicitar permissão';

  @override
  String get dismiss => 'Descartar';

  @override
  String get openApp => 'Abrir';

  @override
  String get notificationOptions => 'Opções de notificação';

  @override
  String get noBlockedAppsDesc => 'Todos os aplicativos estão atualmente autorizados a exibir notificações';

  @override
  String get notificationsAllowed => 'Notificações permitidas';

  @override
  String get notificationsBlocked => 'Notificações bloqueadas';

  @override
  String get dpadDismissHint => 'Esquerda: Descartar • OK: Opções';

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
