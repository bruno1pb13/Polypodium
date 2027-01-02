// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get navMyPlants => 'Minhas Plantas';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navSpecies => 'Espécies';

  @override
  String get navLocations => 'Localizações';

  @override
  String get navSoils => 'Solos';

  @override
  String get navDefensivos => 'Defensivos';

  @override
  String get navSettings => 'Configurações';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Deletar';

  @override
  String get deleteAction => 'Excluir';

  @override
  String get save => 'Salvar';

  @override
  String get saveChanges => 'Salvar alterações';

  @override
  String get create => 'Criar';

  @override
  String get next => 'Próximo';

  @override
  String get back => 'Voltar';

  @override
  String get notNow => 'Agora não';

  @override
  String get all => 'Todos';

  @override
  String get optional => 'Opcional';

  @override
  String get requiredField => 'Campo obrigatório';

  @override
  String get requiredShort => 'Obrigatório';

  @override
  String get unknown => 'Desconhecido';

  @override
  String get none => 'Nenhuma';

  @override
  String get defaultValue => 'Padrão';

  @override
  String get notInformed => 'Não informado';

  @override
  String get notAllowed => 'Não permitido.';

  @override
  String get connected => 'Conectado';

  @override
  String get disconnected => 'Desconectado';

  @override
  String get share => 'Compartilhar';

  @override
  String get camera => 'Câmera';

  @override
  String get gallery => 'Galeria';

  @override
  String get rename => 'Renomear';

  @override
  String get reconnect => 'Reconectar';

  @override
  String get disconnect => 'Desconectar';

  @override
  String get migrate => 'Migrar';

  @override
  String get signIn => 'Entrar';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get positiveNumberRequired => 'Informe um número positivo';

  @override
  String get invalidNumber => 'Número inválido';

  @override
  String get nameRequired => 'Informe um nome';

  @override
  String get nameLabel => 'Nome';

  @override
  String get descriptionLabel => 'Descrição';

  @override
  String get introSkip => 'Pular';

  @override
  String get introGetStarted => 'Começar';

  @override
  String get introWelcomeTitle => 'Bem-vindo ao Polypodium';

  @override
  String get introWelcomeBody =>
      'Um diário de cuidados para a sua coleção de plantas: do que cada uma precisa, tudo o que você já fez por ela e a hora de regar, num só lugar. Começar leva menos de um minuto.';

  @override
  String get introRemindersTitle => 'Lembretes de rega';

  @override
  String get introRemindersBody =>
      'Receba uma notificação quando for hora de regar, seguindo a frequência de cada planta, no horário que você escolher.';

  @override
  String get introRemindersTimeLabel => 'Lembrar às';

  @override
  String get introRemindersEnable => 'Ativar lembretes';

  @override
  String get introRemindersEnabled => 'Lembretes ativados!';

  @override
  String get introRemindersLaterNote =>
      'Você pode mudar isso quando quiser nas Configurações.';

  @override
  String get dateFormatPattern => 'dd/MM/yyyy';

  @override
  String daysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return '$_temp0';
  }

  @override
  String errorGeneric(String error) {
    return 'Erro: $error';
  }

  @override
  String syncDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novidades sincronizadas',
      one: '1 novidade sincronizada',
    );
    return '$_temp0';
  }

  @override
  String get syncOffline => 'Sem conexão com o servidor — usando dados locais';

  @override
  String get syncEssentialsTitle => 'Baixando seu jardim';

  @override
  String get syncEssentialsBody =>
      'Primeiro as plantas, espécies e locais. O histórico continua chegando em segundo plano depois.';

  @override
  String get syncInBackground =>
      'Sincronizando em segundo plano — os dados podem estar incompletos';

  @override
  String syncProgressCount(int done, int total) {
    return '$done de $total';
  }

  @override
  String get pendingSync => 'Pendente de sincronização';

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get syncing => 'Sincronizando...';

  @override
  String get allSynced => 'Tudo sincronizado';

  @override
  String pendingEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos pendentes',
      one: '$count evento pendente',
    );
    return '$_temp0';
  }

  @override
  String get autoSync => 'Sincronização automática';

  @override
  String get autoSyncOnSubtitle =>
      'A cada 5 minutos (30 em economia de bateria no Android)';

  @override
  String get autoSyncOffSubtitle => 'Desativada — sincronize manualmente';

  @override
  String get localWorkspaceNoSync =>
      'Jardim só deste aparelho, sem sincronização';

  @override
  String get manageWorkspaces => 'Gerenciar jardins';

  @override
  String get errorSessionExpired => 'Sessão expirada. Faça login novamente.';

  @override
  String get errorSyncReceive => 'Erro ao receber dados do servidor';

  @override
  String get errorSyncSend => 'Erro ao enviar dados para o servidor';

  @override
  String get errorNotAuthenticated => 'Não autenticado';

  @override
  String get errorServerUnavailable =>
      'Servidor não disponível ou URL inválida';

  @override
  String get errorAdminForbidden => 'Você não tem permissão de administrador.';

  @override
  String get errorLoginFailed => 'Falha ao autenticar';

  @override
  String get errorRegisterFailed => 'Falha ao criar conta';

  @override
  String get errorServerCommunication => 'Erro ao comunicar com o servidor';

  @override
  String get errorSpeciesInUse =>
      'Não é possível excluir uma espécie com plantas vinculadas.';

  @override
  String get errorSoilInUse =>
      'Não é possível excluir um solo com plantas vinculadas.';

  @override
  String get locationUnsupportedPlatform =>
      'Geolocalização não é suportada no desktop Linux.';

  @override
  String get locationServiceDisabled =>
      'O GPS está desativado. Ative-o e tente novamente.';

  @override
  String get locationPermissionDenied => 'Permissão de localização negada.';

  @override
  String get locationPermissionDeniedForever =>
      'Permissão de localização negada permanentemente. Habilite nas configurações do dispositivo.';

  @override
  String locationFetchError(String error) {
    return 'Não foi possível obter a localização: $error';
  }

  @override
  String get galleryPermissionDenied =>
      'Permissão negada para acessar a galeria';

  @override
  String get imageSavedToGallery => 'Imagem salva na galeria';

  @override
  String imageSaveError(String error) {
    return 'Erro ao salvar imagem: $error';
  }

  @override
  String shareError(String error) {
    return 'Erro ao compartilhar: $error';
  }

  @override
  String get saveToGallery => 'Salvar na galeria';

  @override
  String get irrigationChannelName => 'Rega';

  @override
  String get irrigationChannelDescription =>
      'Lembretes de rega das suas plantas';

  @override
  String get irrigationNotificationTitle => 'Hora de regar! 🌿';

  @override
  String irrigationNotificationBody(String nickname) {
    return '$nickname precisa ser regada hoje.';
  }

  @override
  String irrigationNotificationBodyMany(int count, String names) {
    return '$count plantas precisam ser regadas hoje: $names.';
  }

  @override
  String irrigationNotificationBodyCount(int count) {
    return '$count plantas precisam de água hoje.';
  }

  @override
  String get pesticideChannelName => 'Defensivos';

  @override
  String get pesticideChannelDescription =>
      'Lembretes de reaplicação de defensivos';

  @override
  String get pesticideNotificationTitle => 'Hora de reaplicar! 🧪';

  @override
  String pesticideNotificationBody(String nickname) {
    return '$nickname precisa de reaplicação de defensivo hoje.';
  }

  @override
  String pesticideNotificationBodyMany(int count, String names) {
    return '$count plantas precisam de reaplicação hoje: $names.';
  }

  @override
  String pesticideNotificationBodyCount(int count) {
    return '$count plantas precisam de reaplicação hoje.';
  }

  @override
  String get notificationActionWatered => 'Reguei';

  @override
  String get notificationActionSnooze => 'Lembrar em 3 h';

  @override
  String get careChannelName => 'Outros lembretes';

  @override
  String get careChannelDescription =>
      'Lembretes recorrentes de adubação, poda e outros cuidados';

  @override
  String careNotificationTitle(String type, String emoji) {
    return 'Lembrete: $type $emoji';
  }

  @override
  String careNotificationBody(String nickname) {
    return 'Prevista para hoje: $nickname.';
  }

  @override
  String careNotificationBodyMany(int count, String names) {
    return 'Prevista para hoje em $count plantas: $names.';
  }

  @override
  String careNotificationBodyCount(int count) {
    return 'Prevista para hoje em $count plantas.';
  }

  @override
  String get remindersSectionTitle => 'Lembretes';

  @override
  String get remindersEmpty =>
      'Nenhum lembrete recorrente. Adicione um aqui ou preencha \"Repetir a cada\" ao registrar adubação, poda, replantio ou defensivo.';

  @override
  String get addReminder => 'Adicionar lembrete';

  @override
  String get editReminder => 'Editar lembrete';

  @override
  String get reminderTypeLabel => 'Cuidado';

  @override
  String get reminderIntervalLabel => 'A cada quantos dias';

  @override
  String get reminderIntervalInvalid =>
      'Informe um número de dias entre 1 e 365';

  @override
  String get reminderEnabledLabel => 'Ativo';

  @override
  String get reminderPaused => 'Pausado';

  @override
  String reminderEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'A cada $days dias',
      one: 'Todo dia',
    );
    return '$_temp0';
  }

  @override
  String reminderNextDate(String date) {
    return 'Próxima: $date';
  }

  @override
  String reminderOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Atrasado há $days dias',
      one: 'Atrasado há $days dia',
    );
    return '$_temp0';
  }

  @override
  String reminderLastDone(String date) {
    return 'Última: $date';
  }

  @override
  String get reminderNeverDone => 'Sem registro ainda';

  @override
  String get agendaOverdue => 'Atrasados';

  @override
  String get agendaToday => 'Hoje';

  @override
  String agendaNextDays(int days) {
    return 'Próximos $days dias';
  }

  @override
  String get agendaTomorrow => 'Amanhã';

  @override
  String get agendaRecord => 'Registrar';

  @override
  String get agendaPesticideTask => 'Reaplicação de defensivo';

  @override
  String get agendaAllCaughtUp => 'Tudo em dia! 🌿';

  @override
  String agendaAllCaughtUpHint(int days) {
    return 'Nenhum cuidado previsto para os próximos $days dias.';
  }

  @override
  String homeWidgetDueCount(int count) {
    return '$count para hoje';
  }

  @override
  String homeWidgetOverdue(int days) {
    return 'atrasado $days d';
  }

  @override
  String get homeWidgetToday => 'hoje';

  @override
  String homeWidgetMore(int count) {
    return '+$count mais';
  }

  @override
  String get deleteReminderTitle => 'Excluir lembrete?';

  @override
  String get deleteReminderBody =>
      'As entradas do diário são mantidas; só o lembrete é removido.';

  @override
  String get historyPlantAdded => 'Planta adicionada ao sistema:';

  @override
  String get historyFieldNickname => 'Apelido';

  @override
  String get historyFieldSpecies => 'Espécie';

  @override
  String get historyFieldSoil => 'Solo';

  @override
  String get historyFieldLocation => 'Localização';

  @override
  String get historyFieldAcquisitionDate => 'Data de aquisição';

  @override
  String get historyFieldWateringFrequency => 'Frequência de rega';

  @override
  String get historyAcquiredOn => 'Adquirida em';

  @override
  String historyCustomWatering(String days) {
    return 'Rega personalizada: $days';
  }

  @override
  String get historyUpdatedHeader => 'Informações atualizadas:';

  @override
  String get searchPlantsHint => 'Buscar plantas...';

  @override
  String get searchSpeciesHint => 'Buscar espécies...';

  @override
  String get searchSoilsHint => 'Buscar solos...';

  @override
  String get searchLocationsHint => 'Buscar localizações...';

  @override
  String get sortWateringNeeds => 'Necessidade de rega';

  @override
  String get sortNameAZ => 'Nome (A-Z)';

  @override
  String get sortNameZA => 'Nome (Z-A)';

  @override
  String get sortLastWatered => 'Última rega';

  @override
  String get sortDateAdded => 'Data de adição';

  @override
  String get sortPopularNameAZ => 'Nome Popular (A-Z)';

  @override
  String get sortPopularNameZA => 'Nome Popular (Z-A)';

  @override
  String get sortScientificNameAZ => 'Nome Científico (A-Z)';

  @override
  String get sortScientificNameZA => 'Nome Científico (Z-A)';

  @override
  String get sortNewestFirst => 'Mais recentes primeiro';

  @override
  String get sortOldestFirst => 'Mais antigos primeiro';

  @override
  String get sortByType => 'Por tipo';

  @override
  String get sortTooltip => 'Ordenar';

  @override
  String errorLoadingPlants(String error) {
    return 'Erro ao carregar plantas: $error';
  }

  @override
  String get noPlantsFound => 'Nenhuma planta encontrada';

  @override
  String get noPlantsRegistered => 'Nenhuma planta cadastrada';

  @override
  String get allPlantsArchived => 'Todas as plantas estão arquivadas';

  @override
  String get allPlantsArchivedHint =>
      'Ative \"Mostrar arquivadas\" no menu para vê-las, ou toque em + para adicionar uma nova planta.';

  @override
  String deletePlantsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deletar $count plantas?',
      one: 'Deletar $count planta?',
    );
    return '$_temp0';
  }

  @override
  String get deletePlantsBody =>
      'Todos os registros dessas plantas serão removidos.';

  @override
  String get deletePlantTitle => 'Deletar planta?';

  @override
  String get deletePlantBody =>
      'Todos os registros desta planta serão removidos.';

  @override
  String get deletePlantArchiveHint =>
      'Para manter o diário, considere arquivá-la.';

  @override
  String get deletePlantsArchiveHint =>
      'Para manter os diários, considere arquivá-las.';

  @override
  String get plantStatusActive => 'Ativa';

  @override
  String get plantStatusDead => 'Morta';

  @override
  String get plantStatusDonated => 'Doada';

  @override
  String get plantStatusArchived => 'Arquivada';

  @override
  String get plantStatusMarkDead => 'Marcar como morta';

  @override
  String get plantStatusMarkDonated => 'Marcar como doada';

  @override
  String get plantStatusArchive => 'Arquivar';

  @override
  String get plantStatusReactivate => 'Reativar';

  @override
  String get plantStatusChange => 'Alterar status';

  @override
  String plantStatusSince(String status, String date) {
    return '$status desde $date';
  }

  @override
  String get plantInactiveHint =>
      'Sem lembretes enquanto inativa. O diário é mantido.';

  @override
  String get showArchivedPlants => 'Mostrar arquivadas';

  @override
  String get historyFieldStatus => 'Status';

  @override
  String get historyFieldParent => 'Muda de';

  @override
  String speciesSurvivalRate(int total, int percent, int alive) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Sobrevivência: $percent% ($alive de $total plantas)',
      one: 'Sobrevivência: $percent% ($alive de $total planta)',
    );
    return '$_temp0';
  }

  @override
  String get cancelSelection => 'Cancelar seleção';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selecionadas',
      one: '$count selecionada',
    );
    return '$_temp0';
  }

  @override
  String get deleteSelected => 'Excluir selecionadas';

  @override
  String get bulkEntryButton => 'Registro em massa';

  @override
  String get waterSelected => 'Regar selecionadas';

  @override
  String get bulkEntrySelected => 'Registrar nas selecionadas';

  @override
  String get waterAll => 'Regar todas';

  @override
  String irrigationRecordedForPlants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rega registrada em $count plantas',
      one: 'Rega registrada em $count planta',
    );
    return '$_temp0';
  }

  @override
  String get noPlantsAtLocation => 'Nenhuma planta nesta localização';

  @override
  String get plantsAtLocationHint =>
      'Defina esta localização em uma planta para vê-la aqui.';

  @override
  String get noPlantsOfSpecies => 'Nenhuma planta desta espécie';

  @override
  String get plantsOfSpeciesHint =>
      'Adicione uma planta desta espécie para vê-la aqui.';

  @override
  String get editPlant => 'Editar planta';

  @override
  String get newPlant => 'Nova planta';

  @override
  String get addPlant => 'Adicionar planta';

  @override
  String get sectionIdentification => 'Identificação';

  @override
  String get sectionCare => 'Cuidados';

  @override
  String get sectionDetails => 'Detalhes';

  @override
  String get sectionInformation => 'Informações';

  @override
  String get sectionCoordinates => 'Coordenadas';

  @override
  String get nicknameLabel => 'Apelido';

  @override
  String get nicknameHint => 'Ex: Samambaia da sala';

  @override
  String get nicknameRequired => 'Informe um apelido';

  @override
  String get speciesRequired => 'Selecione uma espécie';

  @override
  String get selectSpeciesFromList => 'Selecione uma espécie da lista';

  @override
  String get newSoilType => 'Novo tipo de solo';

  @override
  String get newLocation => 'Nova localização';

  @override
  String get irrigationFrequencyLabel => 'Frequência de rega (dias)';

  @override
  String get irrigationFrequencyShort => 'Frequência de rega';

  @override
  String get irrigationFrequencyHelper =>
      'Se preenchido, o app enviará lembretes de rega.';

  @override
  String get recommendedSuffix => '(recomendado)';

  @override
  String get locationLabel => 'Localização';

  @override
  String get acquisitionDateLabel => 'Data de aquisição';

  @override
  String get acquiredOnLabel => 'Adquirida em';

  @override
  String get plantNotFound => 'Planta não encontrada';

  @override
  String get soilLabel => 'Solo';

  @override
  String get needsWater => 'Precisa de água!';

  @override
  String get lastWateringNotRecorded => 'Última rega não registrada';

  @override
  String daysOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias em atraso',
      one: '$days dia em atraso',
    );
    return '$_temp0';
  }

  @override
  String get wateredNow => 'Reguei agora';

  @override
  String get irrigationRecorded => 'Rega registrada!';

  @override
  String get entriesTitle => 'Registros';

  @override
  String get entryTypesTitle => 'Tipos de registro';

  @override
  String get filterTypes => 'Filtrar tipos';

  @override
  String get noEntriesFound => 'Nenhum registro encontrado';

  @override
  String get deleteEntryTitle => 'Deletar registro?';

  @override
  String get severityMild => 'Leve';

  @override
  String get severityModerate => 'Moderada';

  @override
  String get severitySevere => 'Severa';

  @override
  String get severityActive => 'Ativa';

  @override
  String get pestBadge => 'Praga';

  @override
  String get pesticideActiveControlBadge => 'Em controle';

  @override
  String get pesticideReapplyBadge => 'Reaplicar';

  @override
  String get waterBadge => 'Regar';

  @override
  String get dueToday => 'Para hoje';

  @override
  String nextPesticideApplication(String date) {
    return 'Próxima aplicação: $date';
  }

  @override
  String get needsPesticideApplication => 'Aplicar defensivo!';

  @override
  String get pesticideApproachingTitle => 'Defensivo em breve';

  @override
  String nextPesticideInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Próxima aplicação em $days dias',
      one: 'Próxima aplicação em $days dia',
    );
    return '$_temp0';
  }

  @override
  String get entryTypeIrrigation => 'Rega';

  @override
  String get entryTypeFertilizer => 'Fertilização';

  @override
  String get entryTypePruning => 'Poda';

  @override
  String get entryTypeObservation => 'Observação';

  @override
  String get entryTypeHeight => 'Altura';

  @override
  String get entryTypeChlorosis => 'Clorose';

  @override
  String get entryTypePest => 'Pragas';

  @override
  String get entryTypePesticide => 'Defensivos';

  @override
  String get entryTypeOther => 'Outro';

  @override
  String get entryTypeHistory => 'Histórico';

  @override
  String get entryTypeRepotting => 'Replantio';

  @override
  String get newEntryTitle => 'Novo Registro';

  @override
  String newBulkEntryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Novo registro ($count plantas)',
      one: 'Novo registro ($count planta)',
    );
    return '$_temp0';
  }

  @override
  String get entryTypeCardTitle => 'Tipo de registro';

  @override
  String get notesTitle => 'Notas';

  @override
  String get noteHintIrrigation => 'Tinha algo na água? Alguma observação?';

  @override
  String get noteHintFertilizer => 'Frequência, método de aplicação...';

  @override
  String get noteHintPruning => 'Como a planta estava antes da poda?';

  @override
  String get noteHintObservation => 'Como a planta está hoje?';

  @override
  String get noteHintHeight => 'Alguma observação sobre o crescimento?';

  @override
  String get noteHintChlorosis => 'Quais folhas estão afetadas?';

  @override
  String get noteHintPest => 'Onde foi identificado? Algum tratamento?';

  @override
  String get noteHintPesticide => 'Onde foi aplicado? Alguma reação da planta?';

  @override
  String get noteHintRepotting =>
      'Como estavam as raízes? Houve divisão da planta?';

  @override
  String get noteHintDefault => 'Notas opcionais...';

  @override
  String get photoTitle => 'Foto';

  @override
  String get saveEntry => 'Salvar registro';

  @override
  String saveEntryForPlants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salvar para $count plantas',
      one: 'Salvar para $count planta',
    );
    return '$_temp0';
  }

  @override
  String get pruningFormation => 'Formação';

  @override
  String get pruningCleaning => 'Limpeza';

  @override
  String get pruningRejuvenation => 'Rejuvenescimento';

  @override
  String get pruningHarvest => 'Colheita';

  @override
  String get pruningReasonHint => 'Motivo (opcional)';

  @override
  String get irrigationScarce => 'Escassa';

  @override
  String get irrigationScarceDesc => 'Solo levemente úmido';

  @override
  String get irrigationModerate => 'Moderada';

  @override
  String get irrigationModerateDesc => 'Rega normal, solo bem úmido';

  @override
  String get irrigationIntense => 'Intensa';

  @override
  String get irrigationIntenseDesc => 'Solo encharcado / longa duração';

  @override
  String get irrigationIntensityHint => 'Intensidade da rega (opcional)';

  @override
  String get fertilizerProductsHint => 'Produto(s) utilizado(s) — opcional';

  @override
  String get productLabel => 'Produto';

  @override
  String get productHint => 'Ex: Forth Crescimento';

  @override
  String get doseLabel => 'Dose';

  @override
  String get addProduct => 'Adicionar produto';

  @override
  String get pesticideProductsHint => 'Defensivo(s) aplicado(s)';

  @override
  String get pesticideDoseLabel => 'Dose/Quantidade';

  @override
  String get pesticideDoseHint => 'Ex: 2ml/L';

  @override
  String get addDefensivo => 'Adicionar defensivo';

  @override
  String get defensivoRequired => 'Selecione um defensivo';

  @override
  String get pesticideRecurrenceLabel => 'Repetir aplicação em (opcional)';

  @override
  String get pesticideRecurrenceHint =>
      'Deixe em branco para não criar lembrete de reaplicação.';

  @override
  String get entryReminderLabel => 'Repetir a cada (opcional)';

  @override
  String get entryReminderHint =>
      'Cria ou atualiza o lembrete deste cuidado, que aparece em Lembretes e na agenda. Deixe em branco para não alterar.';

  @override
  String get pesticideReminderInfoTitle => 'Reaplicação de defensivo';

  @override
  String get pesticideReminderInfoBody =>
      'Este lembrete vem do último registro de defensivo. Para mudá-lo, registre uma nova aplicação com outro intervalo, ou sem intervalo para encerrá-lo.';

  @override
  String get pesticideReminderRecord => 'Registrar aplicação';

  @override
  String get daysSuffix => 'dias';

  @override
  String get healthScoreHint => 'Nota de saúde da planta (opcional)';

  @override
  String get healthCritical => 'Crítica';

  @override
  String get healthBad => 'Ruim';

  @override
  String get healthRegular => 'Regular';

  @override
  String get healthGood => 'Boa';

  @override
  String get healthExcellent => 'Ótima';

  @override
  String healthSummary(int score) {
    return 'Saúde $score/5';
  }

  @override
  String get heightSectionTitle => 'Altura da planta';

  @override
  String get heightCmLabel => 'Altura em cm';

  @override
  String get heightHint => 'Ex: 32,5';

  @override
  String get heightInvalid => 'Informe uma altura em cm válida';

  @override
  String get heightMeasureHint =>
      'Meça do nível do solo até a folha mais alta.';

  @override
  String get severitySelectHint => 'Selecione a gravidade *';

  @override
  String get chlorosisCured => 'Curada';

  @override
  String get chlorosisCuredDesc => 'Planta sem clorose ativa';

  @override
  String get chlorosisMildDesc => 'Poucas folhas amareladas';

  @override
  String get chlorosisModerateDesc => 'Várias folhas afetadas';

  @override
  String get chlorosisSevereDesc => 'Maioria das folhas afetadas';

  @override
  String get pestTypeLabel => 'Tipo de praga';

  @override
  String get pestTypeHint => 'Ex: Cochonilha, Pulgão, Ácaro...';

  @override
  String get pestTypeRequired => 'Informe o tipo de praga';

  @override
  String get pestSeverityHint => 'Gravidade da infestação *';

  @override
  String get pestEradicated => 'Erradicada';

  @override
  String get pestEradicatedDesc => 'Planta livre de pragas';

  @override
  String get pestMildDesc => 'Poucos indivíduos / área pequena';

  @override
  String get pestModerateDesc => 'Várias áreas afetadas';

  @override
  String get pestSevereDesc => 'Infestação generalizada';

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produtos',
      one: '$count produto',
    );
    return '$_temp0';
  }

  @override
  String get viewDiary => 'Diário';

  @override
  String get viewCharts => 'Gráficos';

  @override
  String get viewPhotos => 'Fotos';

  @override
  String get chartGrowthTitle => 'Crescimento';

  @override
  String get chartHealthTitle => 'Saúde geral';

  @override
  String get chartWateringTitle => 'Regularidade de rega';

  @override
  String get chartNeedTwoHeights =>
      'Registre a altura pelo menos duas vezes para ver a curva de crescimento.';

  @override
  String get chartNeedTwoHealth =>
      'Registre observações com nota de saúde para ver a tendência.';

  @override
  String get chartNeedTwoWaterings =>
      'Registre pelo menos duas regas para ver os intervalos.';

  @override
  String get chartsEmpty =>
      'Ainda não há dados para gráficos. Registre alturas, notas de saúde e regas no diário.';

  @override
  String get photosEmpty =>
      'Nenhuma foto nos registros ainda. Adicione fotos aos registros para montar a linha do tempo visual.';

  @override
  String chartWateringSummary(String avg, int ideal) {
    return 'Média: a cada $avg dias · Ideal: a cada $ideal dias';
  }

  @override
  String chartWateringAvgOnly(String avg) {
    return 'Média: a cada $avg dias';
  }

  @override
  String get chartIdealLabel => 'Ideal';

  @override
  String get editSpecies => 'Editar espécie';

  @override
  String get newSpecies => 'Nova espécie';

  @override
  String get addSpecies => 'Adicionar espécie';

  @override
  String get popularNameLabel => 'Nome popular';

  @override
  String get scientificNameLabel => 'Nome científico';

  @override
  String get scientificNameHint => 'Ex: Nephrolepis exaltata';

  @override
  String get defaultIrrigationFrequencyLabel =>
      'Frequência de rega padrão (dias)';

  @override
  String get recommendedSoils => 'Solos recomendados';

  @override
  String get speciesFieldLabel => 'Espécie';

  @override
  String get speciesSearchFieldHint => 'Busque na base oficial ou local...';

  @override
  String get noSpeciesFound => 'Nenhuma espécie encontrada';

  @override
  String get noSpeciesRegistered => 'Nenhuma espécie cadastrada';

  @override
  String get deleteSpeciesTitle => 'Deletar espécie?';

  @override
  String get floraBrasilBanner =>
      'Usando dados oficiais da Flora e Funga do Brasil (JBRJ).';

  @override
  String totalSpeciesAvailable(String count) {
    return 'Total de espécies disponíveis: $count';
  }

  @override
  String lastUpdate(String date) {
    return 'Última atualização: $date';
  }

  @override
  String get downloadUpdatedDataset => 'Baixar versão atualizada (JBRJ)';

  @override
  String get datasetDownloadStarted =>
      'Iniciando download do dataset oficial...';

  @override
  String get datasetUpdated => 'Dataset atualizado com sucesso!';

  @override
  String datasetUpdateError(String error) {
    return 'Erro ao atualizar: $error';
  }

  @override
  String get speciesCareTitle => 'Cuidados da espécie';

  @override
  String get lightLabel => 'Luz';

  @override
  String get lightFullSun => 'Sol pleno';

  @override
  String get lightPartialShade => 'Meia-sombra';

  @override
  String get lightIndirectBright => 'Luz indireta';

  @override
  String get lightShade => 'Sombra';

  @override
  String get humidityLabel => 'Umidade';

  @override
  String get humidityLow => 'Baixa';

  @override
  String get humidityMedium => 'Média';

  @override
  String get humidityHigh => 'Alta';

  @override
  String get petToxicityLabel => 'Toxicidade para pets';

  @override
  String get petToxicityUnknown => 'Não informada';

  @override
  String get petToxicityNonToxic => 'Não tóxica';

  @override
  String get petToxicityToxic => 'Tóxica';

  @override
  String get toxicToPetsBadge => 'Tóxica para pets';

  @override
  String get floweringLabel => 'Meses de floração';

  @override
  String floweringIn(String months) {
    return 'Floresce em: $months';
  }

  @override
  String get careNotesLabel => 'Observações de cuidado';

  @override
  String get soilSandy => 'Arenoso';

  @override
  String get soilClay => 'Argiloso';

  @override
  String get soilLoamy => 'Franco';

  @override
  String get soilPeaty => 'Turfoso';

  @override
  String get soilChalky => 'Calcário';

  @override
  String get soilSilty => 'Siltoso';

  @override
  String get soilLatosol => 'Latossolo';

  @override
  String get soilArgisol => 'Argissolo';

  @override
  String get soilTerraRoxa => 'Terra Roxa';

  @override
  String get soilMassape => 'Massapê';

  @override
  String get soilAlluvial => 'Aluvial/Várzea';

  @override
  String get soilTerraVegetal => 'Terra Vegetal';

  @override
  String get soilPottingMix => 'Substrato Pronto';

  @override
  String get soilWormCastings => 'Húmus de Minhoca';

  @override
  String get soilSucculentMix => 'Substrato p/ Suculentas';

  @override
  String get soilCoconutFiber => 'Fibra de Coco';

  @override
  String get soilManure => 'Esterco Curtido';

  @override
  String get soilSandyDesc => 'Alta drenagem, baixa retenção de nutrientes.';

  @override
  String get soilClayDesc => 'Alta retenção de água, tende a compactar.';

  @override
  String get soilLoamyDesc => 'Equilibrado entre areia, silte e argila.';

  @override
  String get soilPeatyDesc => 'Rico em matéria orgânica, retém muita umidade.';

  @override
  String get soilChalkyDesc => 'Pedregoso e alcalino, boa drenagem.';

  @override
  String get soilSiltyDesc => 'Retém bem a umidade, fértil e macio.';

  @override
  String get soilLatosolDesc =>
      'Rico em ferro e alumínio. Muito poroso e bem drenado.';

  @override
  String get soilArgisolDesc =>
      'Acúmulo de argila em profundidade. Risco de erosão.';

  @override
  String get soilTerraRoxaDesc =>
      'Origem vulcânica. Extrema fertilidade e cor avermelhada.';

  @override
  String get soilMassapeDesc =>
      'Escuro, muito argiloso e fértil. Típico do NE.';

  @override
  String get soilAlluvialDesc =>
      'Sedimentos de rios. Naturalmente fértil e jovem.';

  @override
  String get soilTerraVegetalDesc =>
      'Terra mineral misturada com restos vegetais decompostos.';

  @override
  String get soilPottingMixDesc =>
      'Mix balanceado de turfa, casca de pinus e perlita.';

  @override
  String get soilWormCastingsDesc =>
      'Rico em NPK e microrganismos. Ótimo fertilizante.';

  @override
  String get soilSucculentMixDesc =>
      'Alta drenagem. 50% orgânico e 50% areia ou perlita.';

  @override
  String get soilCoconutFiberDesc =>
      'Melhora a aeração e mantém umidade controlada.';

  @override
  String get soilManureDesc =>
      'Adubo orgânico rico. Deve ser usado sempre decomposto.';

  @override
  String get editSoil => 'Editar solo';

  @override
  String get newSoil => 'Novo Solo';

  @override
  String get createSoil => 'Criar solo';

  @override
  String get selectSoilTitle => 'Selecionar Solo';

  @override
  String get soilTypeLabel => 'Tipo de solo';

  @override
  String get soilNameLabel => 'Nome do Solo';

  @override
  String get soilNameHint => 'Ex: Solo Orgânico Premium';

  @override
  String get compositionLabel => 'Composição (opcional)';

  @override
  String get compositionHint => 'Ex: 40% húmus, 30% perlita, 30% fibra de coco';

  @override
  String get compositionHelper => 'Uma linha descrevendo a mistura.';

  @override
  String get imageSourceLabel => 'Fonte da Imagem (opcional)';

  @override
  String get imageSourceHint => 'Ex: https://exemplo.com/foto';

  @override
  String imageSource(String source) {
    return 'Fonte: $source';
  }

  @override
  String get tapToChangeImage => 'Toque para alterar a imagem';

  @override
  String get noSoilsFound => 'Nenhum solo encontrado';

  @override
  String get noSoilsRegistered => 'Nenhum tipo de solo cadastrado';

  @override
  String get deleteSoilTitle => 'Deletar solo?';

  @override
  String get editDefensivo => 'Editar defensivo';

  @override
  String get newDefensivo => 'Novo Defensivo';

  @override
  String get createDefensivo => 'Criar defensivo';

  @override
  String get selectDefensivoTitle => 'Selecionar Defensivo';

  @override
  String get defensivoFieldLabel => 'Defensivo';

  @override
  String get defensivoNameLabel => 'Nome do Defensivo';

  @override
  String get defensivoNameHint => 'Ex: Calda bordalesa';

  @override
  String get defensivoCategoryLabel => 'Categoria';

  @override
  String get defensivoCategoryInsecticide => 'Inseticida';

  @override
  String get defensivoCategoryFungicide => 'Fungicida';

  @override
  String get defensivoCategoryHerbicide => 'Herbicida';

  @override
  String get defensivoCategoryAcaricide => 'Acaricida';

  @override
  String get defensivoCategoryBactericide => 'Bactericida';

  @override
  String get defensivoCategoryNematicide => 'Nematicida';

  @override
  String get defensivoCategoryCustom => 'Outro';

  @override
  String get defensivoCustomCategoryLabel => 'Categoria personalizada';

  @override
  String get defensivoCustomCategoryHint => 'Ex: Biológico';

  @override
  String get defensivoCompositionLabel =>
      'Composição e instruções de aplicação (opcional)';

  @override
  String get defensivoCompositionHint =>
      'Ex: Ingrediente ativo, dose recomendada, modo de aplicação';

  @override
  String get defensivoCarenciaLabel => 'Carência / reentrada (opcional)';

  @override
  String get defensivoCarenciaHint => 'Dias';

  @override
  String get searchDefensivosHint => 'Buscar defensivos...';

  @override
  String get noDefensivosFound => 'Nenhum defensivo encontrado';

  @override
  String get noDefensivosRegistered => 'Nenhum defensivo cadastrado';

  @override
  String get deleteDefensivoTitle => 'Deletar defensivo?';

  @override
  String get deleteDefensivoBody =>
      'Registros que já usaram este defensivo não serão afetados.';

  @override
  String get editLocation => 'Editar localização';

  @override
  String get addLocation => 'Adicionar localização';

  @override
  String get locationNameHint => 'Ex: Sala de estar, Varanda, Quarto';

  @override
  String get latitudeLabel => 'Latitude';

  @override
  String get longitudeLabel => 'Longitude';

  @override
  String outOfRange(String min, String max) {
    return 'Fora do intervalo [$min, $max]';
  }

  @override
  String get gettingLocation => 'Obtendo localização...';

  @override
  String get useCurrentLocation => 'Usar localização atual';

  @override
  String get noLocationsFound => 'Nenhuma localização encontrada';

  @override
  String get noLocationsRegistered => 'Nenhuma localização cadastrada';

  @override
  String get deleteLocationTitle => 'Deletar localização?';

  @override
  String get deleteLocationBody =>
      'Plantas vinculadas a esta localização não serão deletadas, mas ficarão sem localização.';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsSync => 'Sincronização';

  @override
  String get settingsData => 'Dados';

  @override
  String get wateringNotifications => 'Notificações de Rega';

  @override
  String get wateringNotificationsSubtitle =>
      'Habilitar ou desabilitar lembretes';

  @override
  String get notificationTime => 'Horário dos lembretes';

  @override
  String get notificationTimeSubtitle =>
      'Quando os lembretes de rega são exibidos';

  @override
  String get transparencyAndBlur => 'Transparência e Blur';

  @override
  String get transparencyAndBlurSubtitle =>
      'Efeitos visuais em cartões e menus';

  @override
  String get darkMode => 'Modo Noturno';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get noRemoteWorkspaces =>
      'Nenhum jardim em servidor ainda. Para usar o mesmo jardim em vários aparelhos, conecte-se ao endereço de um servidor Polypodium. Ainda não tem servidor? A documentação mostra como criar o seu.';

  @override
  String get addRemoteWorkspace => 'Conectar a um servidor';

  @override
  String reconnectWorkspace(String name) {
    return 'Reconectar \"$name\"';
  }

  @override
  String get disconnectBody =>
      'Você sai da conta neste aparelho. Os dados já baixados continuam aqui, mas param de sincronizar até você entrar de novo. Nada é apagado no servidor.';

  @override
  String deleteWorkspaceTitle(String name) {
    return 'Remover \"$name\" deste aparelho?';
  }

  @override
  String get deleteWorkspaceBody =>
      'Isso apaga deste aparelho as plantas, registros e fotos deste jardim. Sua conta e os dados no servidor não são afetados: conecte-se de novo para baixá-los.\n\nAlterações que ainda não foram sincronizadas serão perdidas.';

  @override
  String get adminPermissionLost =>
      'Você não tem mais permissão de administrador.';

  @override
  String get renameWorkspace => 'Renomear jardim';

  @override
  String get localChip => 'Local';

  @override
  String get localNoSync => 'Local — não sincroniza';

  @override
  String get dataOnlyOnDevice => 'Dados só neste dispositivo';

  @override
  String diskUsage(String total, String photos) {
    return 'Neste aparelho: $total (fotos $photos)';
  }

  @override
  String diskUsageTotal(String total) {
    return 'Todos os jardins neste aparelho: $total';
  }

  @override
  String get serverAdministration => 'Administração do servidor';

  @override
  String get serverAddressTitle => 'Endereço do servidor';

  @override
  String get createFirstAccountTitle => 'Criar primeira conta do servidor';

  @override
  String get migrateLocalDataTitle => 'Migrar dados locais?';

  @override
  String get migrateLocalDataBody =>
      'Este aparelho tem um jardim salvo só nele. Quer copiá-lo agora para este servidor? Suas plantas, espécies, locais, registros e fotos são enviados, e o jardim deste aparelho continua como está.';

  @override
  String get serverUrlLabel => 'URL do servidor';

  @override
  String get firstAccountInfo =>
      'Este servidor ainda não tem nenhuma conta. A conta criada agora vira a administradora do servidor: é com ela que você entra aqui e cria as contas das outras pessoas.';

  @override
  String get workspaceNameLabel => 'Nome do jardim';

  @override
  String get workspaceNameHint => 'Ex: Estufa de casa';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get confirmPasswordLabel => 'Confirmar senha';

  @override
  String get passwordMinChars => 'Mínimo de 8 caracteres';

  @override
  String get passwordsDontMatch => 'As senhas não coincidem';

  @override
  String get unexpectedConnectError => 'Erro inesperado ao conectar.';

  @override
  String get unexpectedLoginError => 'Erro inesperado ao entrar.';

  @override
  String get unexpectedRegisterError => 'Erro inesperado ao criar conta.';

  @override
  String get unexpectedMigrateError => 'Erro inesperado ao migrar os dados.';

  @override
  String get promoteToAdminTitle => 'Promover a admin?';

  @override
  String get demoteToMemberTitle => 'Rebaixar para membro?';

  @override
  String promoteToAdminBody(String email) {
    return '$email passará a ter acesso total de administração do servidor.';
  }

  @override
  String demoteToMemberBody(String email) {
    return '$email perderá o acesso de administração do servidor.';
  }

  @override
  String get promote => 'Promover';

  @override
  String get demote => 'Rebaixar';

  @override
  String get promoteToAdmin => 'Promover a admin';

  @override
  String get demoteToMember => 'Rebaixar para membro';

  @override
  String get disableAccountTitle => 'Desativar conta?';

  @override
  String get enableAccountTitle => 'Reativar conta?';

  @override
  String disableAccountBody(String email) {
    return '$email não conseguirá mais entrar. Os dados são mantidos.';
  }

  @override
  String enableAccountBody(String email) {
    return '$email poderá entrar novamente.';
  }

  @override
  String get disable => 'Desativar';

  @override
  String get enable => 'Reativar';

  @override
  String get disableAccount => 'Desativar conta';

  @override
  String get enableAccount => 'Reativar conta';

  @override
  String get addUser => 'Adicionar usuário';

  @override
  String errorLoadingUsers(String error) {
    return 'Erro ao carregar usuários: $error';
  }

  @override
  String errorLoadingStatus(String error) {
    return 'Erro ao carregar status: $error';
  }

  @override
  String errorLoadingPermissions(String error) {
    return 'Erro ao carregar permissões: $error';
  }

  @override
  String get serverCardTitle => 'Servidor';

  @override
  String serverUptime(String uptime) {
    return 'Uptime: $uptime';
  }

  @override
  String serverVersion(String version) {
    return 'Versão: $version';
  }

  @override
  String serverUsers(String count) {
    return 'Usuários: $count';
  }

  @override
  String get memberPermissions => 'Permissões de membros';

  @override
  String get memberExportSubtitle => 'Membros podem exportar os próprios dados';

  @override
  String get memberImportSubtitle =>
      'Membros podem importar dados de um backup';

  @override
  String get youChip => 'Você';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleMember => 'Membro';

  @override
  String get accountDisabled => 'Desativado';

  @override
  String get exportData => 'Exportar dados';

  @override
  String get importData => 'Importar dados';

  @override
  String get exportDataSubtitle => 'Gera um arquivo .zip com os dados e fotos';

  @override
  String get importDataSubtitle =>
      'Mescla um backup exportado com os dados atuais';

  @override
  String get checkingPermission => 'Verificando permissão...';

  @override
  String get permissionCheckFailed =>
      'Não foi possível verificar a permissão com o servidor.';

  @override
  String get connectToTransfer =>
      'Conecte-se ao servidor para exportar ou importar.';

  @override
  String get disabledByAdmin => 'Desativado pelo administrador do servidor.';

  @override
  String dataExportedTo(String path) {
    return 'Dados exportados para $path';
  }

  @override
  String exportError(String error) {
    return 'Erro ao exportar: $error';
  }

  @override
  String get importDataTitle => 'Importar dados?';

  @override
  String importDataBody(String fileName) {
    return 'Os dados de \"$fileName\" serão mesclados aos dados deste jardim. Itens editados mais recentemente no aplicativo são mantidos.';
  }

  @override
  String get importAction => 'Importar';

  @override
  String importDone(int applied) {
    String _temp0 = intl.Intl.pluralLogic(
      applied,
      locale: localeName,
      other: 'Importação concluída: $applied itens aplicados.',
      one: 'Importação concluída: $applied item aplicado.',
    );
    return '$_temp0';
  }

  @override
  String importDoneWithSkipped(int applied, int skipped) {
    return 'Importação concluída: $applied item(ns) aplicados, $skipped ignorados por serem mais antigos.';
  }

  @override
  String get backupCorrupt => 'Arquivo de backup inválido.';

  @override
  String get backupUnrecognized =>
      'Arquivo não reconhecido: esperado um .zip ou .json de backup.';

  @override
  String get backupNotPolypodium =>
      'Este arquivo não é um backup do Polypodium.';

  @override
  String get backupNewerVersion =>
      'Backup gerado por uma versão mais nova do aplicativo. Atualize o Polypodium para importá-lo.';

  @override
  String entryPhotoLabel(String date) {
    return 'Foto de $date';
  }

  @override
  String plantPhotoLabel(String name) {
    return 'Foto de $name';
  }

  @override
  String get removeAction => 'Remover';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String selectPlant(String name) {
    return 'Selecionar $name';
  }

  @override
  String get addSoil => 'Adicionar solo';

  @override
  String get deletePlant => 'Deletar planta';

  @override
  String get changeImage => 'Alterar imagem';

  @override
  String get showPassword => 'Mostrar senha';

  @override
  String get hidePassword => 'Ocultar senha';

  @override
  String chartGrowthSemantics(int count, String first, String last) {
    return 'Gráfico de crescimento: $count registros de altura, de $first cm a $last cm';
  }

  @override
  String chartHealthSemantics(int count, int score) {
    return 'Gráfico de saúde: $count notas, a mais recente $score/5';
  }

  @override
  String chartWateringSemantics(int count, String summary) {
    return 'Gráfico de regas: $count intervalos entre regas. $summary';
  }

  @override
  String get repottingHint => 'O novo vaso e, se mudou, o solo.';

  @override
  String get potDiameterLabel => 'Diâmetro do vaso';

  @override
  String get potMaterialLabel => 'Material do vaso';

  @override
  String get potMaterialPlastic => 'Plástico';

  @override
  String get potMaterialClay => 'Barro';

  @override
  String get potMaterialCeramic => 'Cerâmica';

  @override
  String get potMaterialFabric => 'Tecido';

  @override
  String get potMaterialOther => 'Outro';

  @override
  String get newSoilLabel => 'Novo solo';

  @override
  String get newSoilHint => 'Também altera o solo da planta.';

  @override
  String get keepCurrentSoil => 'Manter o solo atual';

  @override
  String potDiameterSummary(String diameter) {
    return 'Vaso de $diameter cm';
  }

  @override
  String get parentPlantLabel => 'Muda de';

  @override
  String get parentPlantHelper => 'A planta de onde esta foi propagada.';

  @override
  String get cuttingsLabel => 'Mudas';

  @override
  String get createCutting => 'Criar muda';

  @override
  String cuttingNicknameSuggestion(String name) {
    return '$name (muda)';
  }

  @override
  String get parentPlantRemoved => 'Planta removida';

  @override
  String carenciaUntil(String date) {
    return 'Em carência até $date';
  }

  @override
  String carenciaBadge(String date) {
    return 'Carência até $date';
  }

  @override
  String carenciaDoNotHarvest(String date) {
    return 'Não colher até $date';
  }

  @override
  String carenciaDoNotHarvestProducts(String products) {
    return 'Não colher — $products';
  }

  @override
  String get entryTypeHarvest => 'Colheita';

  @override
  String get noteHintHarvest => 'Ponto de maturação, qualidade, destino...';

  @override
  String get harvestHint => 'Quanto foi colhido.';

  @override
  String get harvestQuantityLabel => 'Quantidade';

  @override
  String get harvestUnitLabel => 'Unidade';

  @override
  String get harvestUnitG => 'g';

  @override
  String get harvestUnitKg => 'kg';

  @override
  String get harvestUnitUnits => 'unidades';

  @override
  String get harvestUnitBunches => 'maços';

  @override
  String harvestAmountG(String quantity) {
    return '$quantity g';
  }

  @override
  String harvestAmountKg(String quantity) {
    return '$quantity kg';
  }

  @override
  String harvestAmountUnits(num count, String quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$quantity unidades',
      one: '$quantity unidade',
    );
    return '$_temp0';
  }

  @override
  String harvestAmountBunches(num count, String quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$quantity maços',
      one: '$quantity maço',
    );
    return '$_temp0';
  }

  @override
  String get harvestDuringCarencia => 'Colheita durante a carência';

  @override
  String get harvestCarenciaDialogTitle => 'Colheita durante a carência';

  @override
  String harvestCarenciaDialogBody(String date) {
    return 'Esta planta está em carência até $date. Colher agora pode deixar resíduos de defensivo.';
  }

  @override
  String harvestCarenciaDialogBulkBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count plantas estão em carência. Colher agora pode deixar resíduos de defensivo:',
      one:
          '1 planta está em carência. Colher agora pode deixar resíduos de defensivo:',
    );
    return '$_temp0';
  }

  @override
  String harvestCarenciaPlantLine(String plant, String date) {
    return '$plant: até $date';
  }

  @override
  String carenciaProductsLine(String products) {
    return 'Produtos: $products';
  }

  @override
  String get harvestCarenciaQuestion =>
      'Registrar a colheita mesmo assim? Ela ficará marcada como feita durante a carência.';

  @override
  String get harvestCarenciaConfirm => 'Registrar mesmo assim';

  @override
  String get harvestTotalsTitle => 'Colheitas';

  @override
  String harvestTotalsSummary(String amounts) {
    return 'Total colhido: $amounts';
  }

  @override
  String get setAsCover => 'Definir como capa';

  @override
  String get useLatestAsCover => 'Usar a foto mais recente como capa';

  @override
  String get coverBadge => 'Capa';

  @override
  String coverPhotoLabel(String date) {
    return 'Foto de capa de $date';
  }

  @override
  String get photoOptionsHint => 'mostrar opções da foto';

  @override
  String get coverPhotoUpdated => 'Capa atualizada';

  @override
  String get editEntry => 'Editar registro';

  @override
  String get photosTitle => 'Fotos';

  @override
  String photosCounter(int count, int max) {
    return '$count de $max';
  }

  @override
  String photoNumberLabel(int index, int total) {
    return 'Foto $index de $total';
  }

  @override
  String removePhotoNumber(int index) {
    return 'Remover foto $index';
  }

  @override
  String entryPhotoNumberLabel(int index, int total, String date) {
    return 'Foto $index de $total de $date';
  }

  @override
  String photoPosition(int index, int total) {
    return '$index de $total';
  }

  @override
  String get compareWithFirst => 'Comparar com a primeira foto';

  @override
  String get compareWithOther => 'Comparar com outra foto';

  @override
  String get pickPhotoToCompare => 'Escolha outra foto para comparar';

  @override
  String get comparisonTitle => 'Antes e depois';

  @override
  String comparisonBefore(String date) {
    return 'Antes · $date';
  }

  @override
  String comparisonAfter(String date) {
    return 'Depois · $date';
  }

  @override
  String get comparisonSideBySide => 'Lado a lado';

  @override
  String get comparisonSlider => 'Deslizante';

  @override
  String get comparisonDivider => 'Divisória entre as fotos';

  @override
  String get labelsGenerate => 'Gerar etiquetas';

  @override
  String labelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etiquetas',
      one: '1 etiqueta',
    );
    return '$_temp0';
  }

  @override
  String labelsPages(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'Cabe em $pages folhas A4',
      one: 'Cabe em 1 folha A4',
    );
    return '$_temp0';
  }

  @override
  String get labelsSheetLayout => 'Formato da folha';

  @override
  String get labelsPresetA4x24 => '24 por folha · 70 × 37 mm';

  @override
  String get labelsPresetA4x10 => '10 por folha · 99 × 57 mm';

  @override
  String get labelsShowLocation => 'Mostrar localização';

  @override
  String get labelsShowAcquisitionDate => 'Mostrar data de aquisição';

  @override
  String labelsAcquiredOn(String date) {
    return 'Desde $date';
  }

  @override
  String get labelsPrint => 'Imprimir';

  @override
  String get labelsSharePdf => 'Compartilhar PDF';

  @override
  String get labelsSavePdf => 'Salvar PDF';

  @override
  String labelsSavedTo(String path) {
    return 'Etiquetas salvas em $path';
  }

  @override
  String labelsError(String error) {
    return 'Não foi possível gerar as etiquetas: $error';
  }

  @override
  String get labelsPreview => 'Prévia da etiqueta';

  @override
  String get labelScan => 'Escanear etiqueta';

  @override
  String get labelScanHint =>
      'Aponte a câmera para a etiqueta de uma planta ou de um vaso';

  @override
  String get labelScanCameraError => 'Não foi possível abrir a câmera';

  @override
  String get labelScanInvalid => 'Este código não é uma etiqueta do Polypodium';

  @override
  String get labelPlantNotFound => 'Planta não encontrada neste espaço';

  @override
  String plantShortCode(String code) {
    return 'Código $code';
  }

  @override
  String get plantShortCodeHint =>
      'Impresso na etiqueta. Digite na busca de plantas para encontrá-la sem o QR code';

  @override
  String get gardenMembers => 'Membros do jardim';

  @override
  String get gardenPersonal => 'Jardim pessoal';

  @override
  String gardenOf(String email) {
    return 'Jardim de $email';
  }

  @override
  String get gardenRoleOwner => 'Dono';

  @override
  String get gardenRoleMember => 'Membro';

  @override
  String gardenYou(String email) {
    return '$email (você)';
  }

  @override
  String get gardenYouAreOwner => 'Você é o dono deste jardim';

  @override
  String get gardenYouAreMember => 'Você é membro deste jardim';

  @override
  String get gardenAddMember => 'Adicionar membro';

  @override
  String get gardenAddMemberHint =>
      'O membro precisa ter uma conta neste servidor, criada pelo administrador.';

  @override
  String gardenMemberAdded(String email) {
    return '$email adicionado(a).';
  }

  @override
  String gardenRemoveMemberTooltip(String email) {
    return 'Remover $email';
  }

  @override
  String get gardenRemoveMemberTitle => 'Remover membro?';

  @override
  String gardenRemoveMemberBody(String email) {
    return '$email deixará de sincronizar este jardim. O que já registrou continua nele.';
  }

  @override
  String get gardenRemove => 'Remover';

  @override
  String get gardenLeave => 'Sair do jardim';

  @override
  String get gardenLeaveBody =>
      'Você deixa de participar deste jardim, e este aparelho para de sincronizar com ele. Os dados já baixados continuam aqui.';

  @override
  String get gardenLeft => 'Você saiu do jardim.';

  @override
  String get newSharedGarden => 'Novo jardim compartilhado';

  @override
  String get newSharedGardenBody =>
      'Cria um jardim vazio neste servidor e o abre aqui. Depois, convide pessoas em \"Membros do jardim\" para compartilhá-lo.';

  @override
  String get gardenNameLabel => 'Nome do jardim';

  @override
  String get openGarden => 'Abrir outro jardim';

  @override
  String get pickGardenTitle => 'Qual jardim?';

  @override
  String get pickGardenBody =>
      'Esta conta participa de jardins compartilhados neste servidor. Escolha qual abrir; os outros podem ser abertos depois.';

  @override
  String get errorGardenAccessDenied => 'Você não é mais membro deste jardim.';

  @override
  String get errorGardensUnsupported =>
      'Este servidor ainda não suporta jardins compartilhados. Atualize-o para usá-los.';

  @override
  String get errorGardenAccountNotFound =>
      'Nenhuma conta com esse e-mail neste servidor.';

  @override
  String get errorGardenAlreadyMember => 'Essa conta já é membro.';

  @override
  String get gardenRetry => 'Tentar novamente';

  @override
  String get mcpAccess => 'Acesso por IA (MCP)';

  @override
  String get mcpIntro =>
      'Conecte assistentes de IA, como Claude ou Cursor, a este jardim pelo MCP. Cada token acessa só este jardim, com as permissões da sua conta.';

  @override
  String get mcpEndpoint => 'Endereço do servidor MCP';

  @override
  String get mcpCopy => 'Copiar';

  @override
  String get mcpCopied => 'Copiado.';

  @override
  String get mcpNoTokens => 'Nenhum token ainda.';

  @override
  String get mcpNewToken => 'Novo token';

  @override
  String get mcpTokenNameLabel => 'Nome (ex.: Claude no notebook)';

  @override
  String get mcpAllowWrite => 'Permitir alterações';

  @override
  String get mcpAllowWriteHint =>
      'O assistente poderá registrar regas e criar ou editar plantas. Sem isso, ele só lê.';

  @override
  String get mcpCreate => 'Criar';

  @override
  String get mcpReadWrite => 'Leitura e escrita';

  @override
  String get mcpReadOnly => 'Somente leitura';

  @override
  String get mcpNeverUsed => 'Nunca usado';

  @override
  String mcpLastUsed(String date) {
    return 'Último uso em $date';
  }

  @override
  String get mcpTokenCreatedTitle => 'Token criado';

  @override
  String get mcpTokenCreatedBody =>
      'Copie agora: ele não será mostrado de novo. Quem tiver este token acessa o jardim.';

  @override
  String get mcpClaudeCodeCommand => 'Comando para o Claude Code';

  @override
  String get mcpDone => 'Pronto';

  @override
  String get mcpRevoke => 'Revogar';

  @override
  String mcpRevokeTooltip(String name) {
    return 'Revogar $name';
  }

  @override
  String get mcpRevokeTitle => 'Revogar token?';

  @override
  String mcpRevokeBody(String name) {
    return 'Os assistentes que usam \"$name\" perdem o acesso na hora.';
  }

  @override
  String get mcpAllowOnServer => 'Permitir assistentes de IA (MCP)';

  @override
  String get mcpAllowOnServerSubtitle =>
      'Membros podem criar tokens para que assistentes como o Claude leiam e, se permitido, alterem os jardins deles. Desligar bloqueia todos os tokens na hora.';

  @override
  String get mcpDisabledOnServer =>
      'O acesso por MCP está desligado neste servidor.';

  @override
  String get mcpDisabledOnServerHint =>
      'Um administrador do servidor pode ligá-lo em Administração do servidor. Os tokens existentes voltam a funcionar quando ele for ligado.';

  @override
  String get errorMcpUnsupported =>
      'Este servidor ainda não oferece acesso por MCP. Atualize-o para usar.';

  @override
  String get navHome => 'Início';

  @override
  String get dashboardGoodMorning => 'Bom dia';

  @override
  String get dashboardGoodAfternoon => 'Boa tarde';

  @override
  String get dashboardGoodEvening => 'Boa noite';

  @override
  String dashboardSummaryDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cuidados para hoje',
      one: '1 cuidado para hoje',
    );
    return '$_temp0';
  }

  @override
  String get dashboardSummaryClear => 'Tudo em dia por aqui 🌿';

  @override
  String get dashboardTodayTitle => 'Cuidados de hoje';

  @override
  String get dashboardSeeAgenda => 'Ver agenda';

  @override
  String dashboardMoreTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count tarefas',
      one: '+1 tarefa',
    );
    return '$_temp0';
  }

  @override
  String get dashboardNothingDue => 'Nada pendente para hoje.';

  @override
  String dashboardUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas nos próximos dias',
      one: '1 tarefa nos próximos dias',
    );
    return '$_temp0';
  }

  @override
  String get dashboardHealthTitle => 'Saúde do jardim';

  @override
  String get dashboardHealthy => 'saudáveis';

  @override
  String dashboardHealthyLabel(int percent) {
    return '$percent% das plantas estão saudáveis';
  }

  @override
  String get dashboardAllHealthy => 'Todas as plantas estão bem.';

  @override
  String get dashboardNeedWater => 'Precisam de água';

  @override
  String get dashboardWithPests => 'Com pragas';

  @override
  String get dashboardWithChlorosis => 'Com clorose';

  @override
  String get dashboardPesticideDue => 'Reaplicar defensivo';

  @override
  String get navActivity => 'Atividade';

  @override
  String activityStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias seguidos',
      one: '1 dia seguido',
    );
    return '$_temp0';
  }

  @override
  String get dashboardYourGarden => 'Seu jardim';

  @override
  String get dashboardSeeAll => 'Ver todas';

  @override
  String get activityYesterday => 'Ontem';

  @override
  String get dashboardEmptyTitle => 'Boas-vindas ao seu jardim';

  @override
  String get dashboardEmptyBody =>
      'Cadastre sua primeira planta para acompanhar cuidados, saúde e atividade aqui.';

  @override
  String get activityRangeMonth => '30 dias';

  @override
  String get activityRangeQuarter => '3 meses';

  @override
  String get activityRangeYear => '1 ano';

  @override
  String get activityRangeEmpty => 'Nenhum registro nesse período.';

  @override
  String activityHeatmapTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros no último ano',
      one: '1 registro no último ano',
      zero: 'Nenhum registro no último ano',
    );
    return '$_temp0';
  }

  @override
  String activityHeatmapLabel(int count, int days, int range) {
    return '$count registros em $days dos últimos $range dias';
  }

  @override
  String activityDayTooltip(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
      zero: 'Nenhum registro',
    );
    return '$_temp0 · $date';
  }

  @override
  String get activityLess => 'Menos';

  @override
  String get activityMore => 'Mais';

  @override
  String get weatherForecastTitle => 'Previsão do tempo';

  @override
  String get weatherFetchForLocations => 'Buscar previsão para os locais';

  @override
  String get weatherFetchSubtitle =>
      'Locais com coordenadas recebem a previsão diária. Locais próximos compartilham uma única consulta.';

  @override
  String weatherRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regiões',
      one: '1 região',
      zero: 'Nenhuma região ainda',
    );
    return '$_temp0';
  }

  @override
  String get weatherNeverFetched => 'Ainda não buscada';

  @override
  String weatherLastFetched(String date) {
    return 'Última atualização: $date';
  }

  @override
  String weatherFailingRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regiões falharam na última busca',
      one: '1 região falhou na última busca',
    );
    return '$_temp0';
  }

  @override
  String get weatherRefreshNow => 'Atualizar agora';

  @override
  String get weatherSetupTitle => 'Previsão do tempo';

  @override
  String get weatherSetupBody =>
      'Este servidor pode buscar todos os dias a previsão do tempo para os locais que tiverem coordenadas. Quer ligar? Você pode mudar isso depois na administração do servidor.';

  @override
  String get weatherSetupPrivacy =>
      'As coordenadas aproximadas dos seus locais são enviadas ao serviço Open-Meteo.';

  @override
  String get weatherSetupEnable => 'Ligar';

  @override
  String get localWeatherTitle => 'Previsão do tempo';

  @override
  String get weatherToday => 'Hoje';

  @override
  String get weatherClear => 'Céu limpo';

  @override
  String get weatherPartlyCloudy => 'Parcialmente nublado';

  @override
  String get weatherCloudy => 'Nublado';

  @override
  String get weatherFog => 'Neblina';

  @override
  String get weatherDrizzle => 'Garoa';

  @override
  String get weatherRain => 'Chuva';

  @override
  String get weatherSnow => 'Neve';

  @override
  String get weatherShowers => 'Pancadas de chuva';

  @override
  String get weatherThunderstorm => 'Tempestade';

  @override
  String get seasonSpring => 'Primavera';

  @override
  String get seasonSummer => 'Verão';

  @override
  String get seasonAutumn => 'Outono';

  @override
  String get seasonWinter => 'Inverno';

  @override
  String seasonNextIn(String season, String next, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
      zero: 'menos de um dia',
    );
    return '$season · $next em $_temp0';
  }

  @override
  String get navPots => 'Vasos';

  @override
  String get potKindPot => 'Vaso';

  @override
  String get potKindPlanter => 'Jardineira';

  @override
  String get potKindBed => 'Canteiro';

  @override
  String get potKindOther => 'Outro';

  @override
  String get potKindLabel => 'Tipo';

  @override
  String get addPot => 'Adicionar vaso';

  @override
  String get editPot => 'Editar vaso';

  @override
  String get newPotTitle => 'Novo vaso';

  @override
  String get potNameHint => 'Ex.: Vaso azul grande';

  @override
  String get potNameRequired => 'Informe um nome';

  @override
  String get potDiameterField => 'Diâmetro';

  @override
  String get potNotesLabel => 'Observações';

  @override
  String get potLocationCascadeHint =>
      'Mudar a localização também move as plantas deste vaso.';

  @override
  String get searchPotsHint => 'Buscar vasos...';

  @override
  String get sortMostPlants => 'Mais plantas';

  @override
  String get noPotsFound => 'Nenhum vaso encontrado';

  @override
  String get noPotsRegistered => 'Nenhum vaso cadastrado';

  @override
  String potPlantCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plantas',
      one: '1 planta',
      zero: 'Vazio',
    );
    return '$_temp0';
  }

  @override
  String get deletePotTitle => 'Excluir vaso?';

  @override
  String deletePotBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'As $count plantas deste vaso não serão excluídas; elas ficarão sem vaso.',
      one: 'A planta deste vaso não será excluída; ela ficará sem vaso.',
      zero: 'O vaso está vazio.',
    );
    return '$_temp0';
  }

  @override
  String get potPlantsTitle => 'Plantas neste vaso';

  @override
  String get potEmptyHint => 'Nenhuma planta neste vaso ainda';

  @override
  String get addPlantsToPot => 'Adicionar planta';

  @override
  String addPlantsToPotTitle(String pot) {
    return 'Adicionar plantas a $pot';
  }

  @override
  String moveHereCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mover para cá ($count)',
      zero: 'Mover para cá',
    );
    return '$_temp0';
  }

  @override
  String get movePlantToOtherPot => 'Mover para outro vaso';

  @override
  String get removePlantFromPot => 'Tirar do vaso';

  @override
  String get moveAllPlantsTo => 'Mover todas para…';

  @override
  String get movePotToLocation => 'Mover vaso para…';

  @override
  String get chooseLocationTitle => 'Escolher localização';

  @override
  String get potLabel => 'Vaso';

  @override
  String get noPot => 'Sem vaso';

  @override
  String get newPotEllipsis => 'Novo vaso…';

  @override
  String get changePot => 'Mudar de vaso';

  @override
  String get choosePotTitle => 'Escolher vaso';

  @override
  String sharesPotWith(String names) {
    return 'Divide o vaso com: $names';
  }

  @override
  String repottingMovedToPot(String pot) {
    return 'Movida para o vaso $pot';
  }

  @override
  String get repottingRemovedFromPot => 'Tirada do vaso';

  @override
  String get repottingPotHint =>
      'Escolher um vaso move a planta para ele ao salvar. Um vaso novo usa o diâmetro e o material acima.';

  @override
  String get historyFieldPot => 'Vaso';

  @override
  String plantsMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plantas movidas',
      one: '1 planta movida',
      zero: 'Nenhuma planta movida',
    );
    return '$_temp0';
  }

  @override
  String get potEntryAction => 'Novo registro no vaso';

  @override
  String potEntryTitle(String pot, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Registro no vaso $pot — $count plantas',
      one: 'Registro no vaso $pot — 1 planta',
    );
    return '$_temp0';
  }

  @override
  String get potEntryEmptyHint =>
      'Adicione plantas ao vaso para registrar algo nele';

  @override
  String get waterPot => 'Regar o vaso';

  @override
  String potPlantPickerOtherPot(String pot) {
    return 'Em outro vaso: $pot';
  }

  @override
  String get keepCurrentPot => 'Manter o vaso atual';

  @override
  String updateAvailable(String version) {
    return 'A versão $version está disponível';
  }

  @override
  String get updateAvailableNoVersion => 'Uma nova versão está disponível';

  @override
  String get updateInstall => 'Atualizar';

  @override
  String get updateDismiss => 'Ignorar esta versão';

  @override
  String get updateCheck => 'Verificar atualizações';

  @override
  String updateCurrentVersion(String version) {
    return 'Versão atual: $version';
  }

  @override
  String get updateUpToDate => 'Você está na versão mais recente';

  @override
  String get updateCheckFailed => 'Não foi possível verificar atualizações';

  @override
  String get updateFound => 'Uma nova versão está disponível';

  @override
  String serverUpdateAvailable(String version) {
    return 'A versão $version do servidor está disponível';
  }

  @override
  String serverOutdatedBanner(String current, String latest) {
    return 'Servidor desatualizado: $current → $latest';
  }

  @override
  String get serverOutdatedDismiss => 'Ocultar este aviso';

  @override
  String wateringPostponedRain(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return 'Rega adiada $_temp0 pela chuva';
  }

  @override
  String wateringPostponedCool(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return 'Rega adiada $_temp0 pelo tempo fresco';
  }

  @override
  String wateringAdvancedHeat(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return 'Rega adiantada $_temp0 pelo calor';
  }

  @override
  String wateringRainDetail(String mm) {
    return '$mm mm de chuva desde a última rega ou na previsão';
  }

  @override
  String get wateringCoolDetail =>
      'Dias mais frescos que o normal: a planta gasta menos água';

  @override
  String get wateringHeatDetail =>
      'Dias mais quentes e secos que o normal: a planta gasta mais água';

  @override
  String nextWateringOn(String date) {
    return 'Próxima rega: $date';
  }

  @override
  String get locationExposedToRain => 'Exposto à chuva';

  @override
  String get locationExposedToRainHint =>
      'As plantas aqui recebem chuva (ao ar livre, sem cobertura). Com a previsão do tempo ligada, a chuva pode adiar a rega delas e o painel avisa de frio e calor fortes.';

  @override
  String get wateringRulesTitle => 'Rega pelo clima';

  @override
  String get wateringRulesEnable => 'Ajustar a rega pelo clima';

  @override
  String get wateringRulesEnableSubtitle =>
      'Adia a rega quando chove nas plantas de locais expostos à chuva e adianta em dias quentes.';

  @override
  String get wateringRuleMinRain => 'Chuva mínima';

  @override
  String get wateringRuleMinRainHint => 'Chuva diária abaixo disso é ignorada';

  @override
  String get wateringRuleRainEfficiency => 'Chuva aproveitada';

  @override
  String get wateringRuleRainEfficiencyHint =>
      'Parte da chuva que chega às raízes. Com 0% a chuva nunca adia';

  @override
  String get wateringRuleMaxPostpone => 'Adiar no máximo';

  @override
  String get wateringRuleMaxPostponeHint =>
      'Nem mais que a frequência da planta. 0 desliga o adiamento';

  @override
  String get wateringRuleMaxAdvance => 'Adiantar no máximo';

  @override
  String get wateringRuleMaxAdvanceHint =>
      'Nem mais que metade da frequência da planta. 0 desliga o adiantamento';

  @override
  String get wateringRuleMinDemand => 'Gasto mínimo num dia ameno';

  @override
  String get wateringRuleMinDemandHint =>
      'Em relação a um dia típico. Com 100% dias amenos nunca adiam';

  @override
  String get wateringRuleMaxDemand => 'Gasto máximo num dia quente';

  @override
  String get wateringRuleMaxDemandHint =>
      'Em relação a um dia típico. Com 100% o calor nunca adianta a rega';

  @override
  String get wateringRulesReset => 'Restaurar padrões';

  @override
  String wateringRuleDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
      zero: 'desligado',
    );
    return '$_temp0';
  }

  @override
  String wateringRuleMm(String mm) {
    return '$mm mm';
  }

  @override
  String wateringRuleDefault(String value) {
    return 'Padrão: $value';
  }

  @override
  String linkOpenFailed(String url) {
    return 'Não foi possível abrir $url';
  }

  @override
  String get viewDocumentation => 'Ver documentação';

  @override
  String get workspacesHelp => 'Ajuda';

  @override
  String get workspacesIntro =>
      'Um jardim é um conjunto separado de plantas e registros. Ele pode ficar só neste aparelho ou em um servidor Polypodium, seu ou de alguém que te convidou, para usar em vários aparelhos, ter backup e compartilhar com outras pessoas.';

  @override
  String get serverStepBody =>
      'Informe o endereço do servidor Polypodium com que você quer sincronizar. Pode ser um servidor seu ou um cujo administrador criou uma conta para você.';

  @override
  String get serverUrlHelper =>
      'Por exemplo, meu-servidor.com ou http://192.168.0.10:8080';

  @override
  String get noServerYet => 'Ainda não tem servidor? Veja como criar o seu';

  @override
  String get loginStepBody =>
      'Entre com a sua conta neste servidor. Se ainda não tem uma, peça ao administrador do servidor: é ele quem cria as contas, pelo app.';

  @override
  String disconnectWorkspaceTitle(String name) {
    return 'Desconectar \"$name\"?';
  }

  @override
  String get renameWorkspaceHelper => 'O nome muda só neste aparelho.';

  @override
  String get otherPlatformAndroidTitle => 'Polypodium no celular';

  @override
  String get otherPlatformAndroidBody =>
      'Leve seu jardim com você: no Android você registra os cuidados ao lado da planta, lê as etiquetas com a câmera e vê as regas do dia num widget na tela inicial. Leia o código com o celular ou abra a Google Play.';

  @override
  String get otherPlatformAndroidAction => 'Abrir na Google Play';

  @override
  String get otherPlatformDesktopTitle => 'Polypodium no computador';

  @override
  String get otherPlatformDesktopBody =>
      'Também há versões para Windows e Linux: uma tela grande para organizar o jardim, imprimir etiquetas e percorrer o histórico.';

  @override
  String get otherPlatformDesktopAction => 'Ver downloads';

  @override
  String get otherPlatformSyncNote =>
      'Para ver as mesmas plantas nos dois, conecte ambos ao mesmo servidor.';

  @override
  String get dontShowAgain => 'Não mostrar novamente';

  @override
  String get settingsReminders => 'Lembretes';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String settingsRemindersOn(String time) {
    return 'Ativados, às $time';
  }

  @override
  String get settingsRemindersOff => 'Desativados';

  @override
  String settingsAppearanceSummary(String theme) {
    return 'Tema: $theme';
  }

  @override
  String get settingsDataSummary => 'Exportar e importar backups';

  @override
  String settingsAboutSummary(String version) {
    return 'Versão $version';
  }

  @override
  String get settingsAboutSummaryNoVersion => 'Versão, atualizações e links';

  @override
  String get appWebsite => 'Site do Polypodium';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get openSourceLicenses => 'Licenças de código aberto';

  @override
  String get settingsWeatherOn => 'Ligada, pelo Open-Meteo';

  @override
  String get settingsWeatherOff => 'Desligada';

  @override
  String get settingsWeatherServer => 'Pelo servidor do jardim';

  @override
  String get weatherAnalysisTitle => 'Analisar a previsão do tempo';

  @override
  String get weatherAnalysisSubtitle =>
      'Adia a rega quando chove nos locais expostos à chuva, adianta em dias quentes e mostra a previsão em cada local.';

  @override
  String get weatherThirdPartyTitle => 'Envia dados a um serviço de terceiros';

  @override
  String get weatherThirdPartyBody =>
      'Ligada, a análise consulta o Open-Meteo (open-meteo.com), um serviço de terceiros, cerca de uma vez por dia. Ele recebe o endereço IP deste aparelho e as coordenadas aproximadas (arredondadas a cerca de 1 km) dos locais que têm coordenadas. Nomes, plantas, fotos e registros nunca são enviados.';

  @override
  String get weatherThirdPartyOff => 'Desligada, nada é enviado.';

  @override
  String get weatherEnableDialogTitle => 'Ligar a análise do clima?';

  @override
  String get weatherEnableDialogFooter =>
      'Você pode desligar quando quiser; ao desligar, as previsões guardadas no aparelho são apagadas.';

  @override
  String get weatherEnableConfirm => 'Ligar e enviar';

  @override
  String weatherStatusUpdated(String date) {
    return 'Previsão atualizada em $date';
  }

  @override
  String get weatherStatusPending => 'Buscando a primeira previsão…';

  @override
  String get weatherStatusFailed =>
      'A última busca falhou. O app tenta de novo em 1 hora.';

  @override
  String get weatherStatusNoCoordinates =>
      'Nenhum local tem coordenadas ainda. Informe-as na tela de cada local para que ele receba a previsão.';

  @override
  String get weatherRulesSection => 'Parâmetros da análise';

  @override
  String get weatherRulesSectionHint =>
      'Valem para o jardim que fica só neste aparelho. Mudá-los recalcula as datas de rega na hora, sem nova busca.';

  @override
  String get weatherRemoteTitle => 'Calculada pelo servidor';

  @override
  String get weatherRemoteBody =>
      'Neste jardim a previsão e o ajuste da rega vêm do servidor, e este aparelho não envia nada ao Open-Meteo. O administrador do servidor liga e ajusta a análise em Administração do servidor.';

  @override
  String get weatherRemoteOn =>
      'O servidor está com a previsão do tempo ligada.';

  @override
  String get weatherRemoteOff =>
      'O servidor está com a previsão do tempo desligada, ou não pôde ser consultado.';

  @override
  String get remindersBlockedTitle => 'As notificações estão bloqueadas';

  @override
  String get remindersBlockedBody =>
      'O sistema não deixa o Polypodium mostrar avisos. Permita as notificações para receber os lembretes.';

  @override
  String get remindersAllow => 'Permitir';

  @override
  String get settingsRemindersBlocked => 'Bloqueados pelo sistema';

  @override
  String get remindersInexactTitle =>
      'Os lembretes podem atrasar alguns minutos';

  @override
  String get remindersInexactBody =>
      'Para recebê-los na hora certa, permita alarmes exatos nas configurações do sistema.';

  @override
  String get remindersWhileOpenSubtitle =>
      'Neste computador funciona só com o Polypodium aberto: no horário escolhido, ou ao abrir o app depois dele, um aviso mostra os cuidados do dia.';

  @override
  String get dueCareTitle => 'Cuidados de hoje';

  @override
  String dueCareNames(String names) {
    return 'Precisando de cuidado: $names.';
  }

  @override
  String dueCareCount(int count) {
    return '$count plantas precisam de cuidado hoje.';
  }

  @override
  String get dueCareOpen => 'Ver agenda';

  @override
  String get dueCareDismiss => 'Dispensar por hoje';

  @override
  String sessionExpiredBanner(String workspace) {
    return 'Sua sessão em \"$workspace\" expirou. Nada é sincronizado até você entrar de novo.';
  }

  @override
  String get sessionSignInAgain => 'Entrar de novo';

  @override
  String gardenAccessBanner(String workspace) {
    return 'Esta conta não tem mais acesso ao jardim \"$workspace\". Os dados deste aparelho continuam aqui, mas não são sincronizados.';
  }

  @override
  String get gardenAccessOpenWorkspaces => 'Ver jardins';

  @override
  String get startupFailedTitle => 'O Polypodium não conseguiu abrir';

  @override
  String get startupFailedBody =>
      'As configurações do app não puderam ser lidas. Suas plantas e fotos não foram apagadas.';

  @override
  String get startupRetry => 'Tentar de novo';

  @override
  String get exportDiagnostics => 'Exportar diagnóstico';

  @override
  String get exportDiagnosticsSubtitle =>
      'Um arquivo com as versões e as falhas recentes do app, para pedir ajuda. Sem senhas, tokens nem anotações.';

  @override
  String diagnosticsSavedTo(String path) {
    return 'Diagnóstico salvo em $path';
  }

  @override
  String get diagnosticsFailed => 'Não foi possível exportar o diagnóstico.';

  @override
  String get errorNoConnection =>
      'Não foi possível falar com o servidor. Confira a internet e o endereço.';

  @override
  String get errorTimeout =>
      'O servidor demorou demais para responder. Tente de novo.';

  @override
  String get errorInsecureConnection =>
      'A conexão segura com o servidor falhou. O certificado dele pode estar vencido ou ser inválido.';

  @override
  String get errorUnexpectedResponse =>
      'A resposta não é a de um servidor Polypodium. Confira o endereço, ou o proxy que fica na frente do servidor.';

  @override
  String get errorConnectionInterrupted =>
      'A conexão com o servidor foi interrompida. Tente de novo.';

  @override
  String get errorRegistrationTokenRequired =>
      'Este servidor pede um token de registro para criar a primeira conta. É o valor de REGISTRATION_TOKEN na configuração dele.';

  @override
  String get errorRegistrationTokenWrong => 'Token de registro incorreto.';

  @override
  String get registrationTokenLabel => 'Token de registro';

  @override
  String get serverUrlInvalid => 'Endereço inválido';

  @override
  String get insecurePasswordTitle => 'Enviar a senha sem criptografia?';

  @override
  String insecurePasswordBody(String host) {
    return 'O endereço $host usa http://, sem criptografia. Quem estiver na mesma rede, ou no caminho até o servidor, pode ler sua senha. Se puder, use https://.';
  }

  @override
  String get insecurePasswordConfirm => 'Enviar assim mesmo';

  @override
  String get copyLocalToExistingBody =>
      'Este aparelho tem um jardim salvo só nele. Quer copiá-lo para o jardim em que você entrou? Quem compartilha esse jardim também vai ver os dados. O que já está lá não muda, e o jardim deste aparelho continua como está.';

  @override
  String get copyLocalAction => 'Copiar';

  @override
  String get discardChangesTitle => 'Descartar alterações?';

  @override
  String get discardChangesBody => 'O que você preencheu ainda não foi salvo.';

  @override
  String get discardChangesConfirm => 'Descartar';

  @override
  String get discardChangesKeep => 'Continuar editando';

  @override
  String saveFailed(String reason) {
    return 'Não foi possível salvar. $reason';
  }

  @override
  String speciesUseTyped(String name) {
    return 'Usar \"$name\"';
  }

  @override
  String get speciesUseTypedHint => 'Cria uma espécie com esse nome';

  @override
  String get speciesFromGarden => 'Já cadastrada';

  @override
  String get speciesFromCommonPlants =>
      'Planta comum, com sugestões de cuidado';

  @override
  String get speciesFromFlora => 'Flora do Brasil';

  @override
  String speciesSuggestionsFilled(String name) {
    return 'Preenchemos sugestões gerais para $name. Confira e ajuste ao seu ambiente.';
  }

  @override
  String get speciesFieldHelper => 'Não achou? Digite o nome e toque em Usar.';

  @override
  String get scientificNameHelper => 'Opcional';

  @override
  String speciesSuggestionsOnPlant(String name) {
    return 'A espécie $name será criada com sugestões gerais de rega, luz e umidade. Você pode ajustar tudo depois.';
  }

  @override
  String get dontKnow => 'Não sei';

  @override
  String get frequencyMissingNote =>
      'Sem um intervalo, você não recebe lembretes para regar esta planta. Comece por uma sugestão e ajuste depois:';

  @override
  String frequencyFromSpeciesNote(String days) {
    return 'Em branco, vale o intervalo da espécie: $days.';
  }

  @override
  String get plantTypeSucculent => 'Suculenta ou cacto';

  @override
  String get plantTypeFoliage => 'Folhagem';

  @override
  String get plantTypeFlower => 'Flor';

  @override
  String get plantTypeVegetable => 'Horta';

  @override
  String frequencyQuickPick(String type, String days) {
    return '$type: $days';
  }

  @override
  String get lastWateringLabel => 'Última rega';

  @override
  String get dayToday => 'Hoje';

  @override
  String get dayYesterday => 'Ontem';

  @override
  String get otherDay => 'Outro dia';

  @override
  String daysAgoCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Há $days dias',
      one: 'Há $days dia',
    );
    return '$_temp0';
  }

  @override
  String get plantPhotoOptional => 'Foto (opcional)';

  @override
  String get plantPhotoHint => 'Vira a primeira foto do diário.';

  @override
  String get photoPickFailed =>
      'Não foi possível abrir as fotos. Tente de novo.';

  @override
  String linkedPlantsTitle(String name) {
    return '\"$name\" está em uso';
  }

  @override
  String speciesInUseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count plantas são desta espécie, então ela não pode ser deletada. Mude a espécie das plantas ou delete-as antes:',
      one:
          'Uma planta é desta espécie, então ela não pode ser deletada. Mude a espécie da planta ou delete-a antes:',
    );
    return '$_temp0';
  }

  @override
  String soilInUseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count plantas usam este solo, então ele não pode ser deletado. Mude o solo das plantas ou delete-as antes:',
      one:
          'Uma planta usa este solo, então ele não pode ser deletado. Mude o solo da planta ou delete-a antes:',
    );
    return '$_temp0';
  }

  @override
  String get deleteUnusedSpeciesBody =>
      'Nenhuma planta é desta espécie. A ficha de cuidados dela será deletada.';

  @override
  String get deleteUnusedSoilBody =>
      'Nenhuma planta usa este solo. As espécies que o recomendam ficam sem essa recomendação.';

  @override
  String get introDataTitle => 'Seus dados ficam com você';

  @override
  String get introDataBody =>
      'Tudo funciona offline e sem conta. Plantas, fotos e diário ficam neste aparelho.';

  @override
  String get introDataBackup =>
      'Faça um backup quando quiser, em Configurações.';

  @override
  String get introDataServer =>
      'Quer usar em mais de um aparelho ou compartilhar o jardim? Conecte depois um servidor Polypodium, em Gerenciar jardins.';

  @override
  String get introRemindersDenied =>
      'A permissão de notificações não foi concedida, então os lembretes estão desligados. Você pode permitir nas configurações do sistema e ligá-los em Configurações.';

  @override
  String get introRemindersUnsupported =>
      'No computador, os lembretes aparecem enquanto o app está aberto. Veja na Agenda o que precisa de cuidado a cada dia.';

  @override
  String get introCareTitle => 'Saiba quando cuidar';

  @override
  String get locationWeatherHintTitle => 'Ajustar a rega pelo clima';

  @override
  String get locationWeatherHintBody =>
      'Com as coordenadas, o app pode adiar a rega quando chove e adiantar em dias quentes. Dá para mudar depois em Configurações.';

  @override
  String get undo => 'Desfazer';

  @override
  String get wateringUndone => 'Rega desfeita';

  @override
  String get undoFailed =>
      'Não foi possível desfazer. Exclua o registro no diário da planta.';

  @override
  String get irrigationRecordFailed =>
      'Não foi possível registrar a rega. Tente de novo.';

  @override
  String get waterMenuTooltip => 'Regar plantas';

  @override
  String waterDueCount(int count) {
    return 'Regar só as que precisam ($count)';
  }

  @override
  String get waterDueNone => 'Nenhuma planta precisa de água agora';

  @override
  String waterAllCount(int count) {
    return 'Regar todas ($count)';
  }

  @override
  String get entrySaveFailed =>
      'Não foi possível salvar o registro. Seus dados continuam aqui: tente de novo.';

  @override
  String get productRequired => 'Informe o produto desta dose';

  @override
  String get numberInvalid => 'Número inválido';

  @override
  String get photoAccessDenied =>
      'O Polypodium não tem acesso à câmera ou às fotos. Libere nas configurações do aparelho.';

  @override
  String get entryDateTitle => 'Quando';

  @override
  String get entryDateNow => 'Agora';

  @override
  String get entryDatePick => 'Escolher data';

  @override
  String get entryDateChange => 'Alterar data e hora';

  @override
  String get entryDateFuture =>
      'Esse horário ainda não chegou. Escolha um que já passou.';

  @override
  String get repottingMovesLocked =>
      'O solo e o vaso não mudam aqui: a planta já foi movida quando o registro foi criado. Para movê-la de novo, faça um novo replantio.';

  @override
  String plantMenuTooltip(String name) {
    return 'Opções de $name';
  }

  @override
  String get plantMenuWater => 'Regar';

  @override
  String get plantMenuAddEntry => 'Novo registro';

  @override
  String get plantMenuSelect => 'Selecionar';

  @override
  String get selectAllPlants => 'Selecionar todas';

  @override
  String get clearSearch => 'Limpar busca';

  @override
  String get clearSearchAndFilters => 'Limpar busca e filtros';

  @override
  String get noPlantsMatchFilters => 'Nenhuma planta com esses filtros';

  @override
  String get plantFilters => 'Filtros';

  @override
  String plantFiltersCount(int count) {
    return 'Filtros ($count)';
  }

  @override
  String plantFilterRemove(String name) {
    return 'Remover filtro: $name';
  }

  @override
  String get plantFilterGone => 'Não existe mais';

  @override
  String get plantFilterCondition => 'Situação';

  @override
  String get plantFilterNeedsWater => 'Precisa de água';

  @override
  String get plantFilterPest => 'Com pragas';

  @override
  String get plantFilterChlorosis => 'Com clorose';

  @override
  String get plantFilterLocation => 'Localização';

  @override
  String get plantFilterNoLocation => 'Sem localização';

  @override
  String get plantFilterPot => 'Vaso';

  @override
  String get plantFilterNoPot => 'Sem vaso';

  @override
  String get plantFilterClear => 'Limpar filtros';

  @override
  String get plantFilterDone => 'Pronto';

  @override
  String plantFilterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count plantas',
      one: 'Ver $count planta',
      zero: 'Nenhuma planta',
    );
    return '$_temp0';
  }

  @override
  String get agendaGroupByLocation => 'Agrupar por local';

  @override
  String get agendaGroupByDay => 'Agrupar por dia';

  @override
  String agendaPostponeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Adiar $days dias',
      one: 'Adiar 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get agendaSkip => 'Pular desta vez';

  @override
  String get agendaRestore => 'Voltar à data original';

  @override
  String agendaPostponed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cuidados adiados',
      one: 'Cuidado adiado',
    );
    return '$_temp0';
  }

  @override
  String agendaSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cuidados pulados desta vez',
      one: 'Cuidado pulado desta vez',
    );
    return '$_temp0';
  }

  @override
  String get agendaPostponedTag => 'Adiado';

  @override
  String agendaTaskOptions(String task, String plant) {
    return 'Opções: $task, $plant';
  }

  @override
  String get agendaPostponeSelected => 'Adiar selecionados';

  @override
  String get agendaMarkSelectedDone => 'Marcar como feitos';

  @override
  String agendaDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cuidados registrados',
      one: 'Cuidado registrado',
    );
    return '$_temp0';
  }

  @override
  String get agendaDoneUndone => 'Registros desfeitos';

  @override
  String get agendaPesticideNeedsForm =>
      'Registre a aplicação de defensivo uma a uma, para informar o produto.';

  @override
  String get entryTypeBloom => 'Floração';

  @override
  String get noteHintBloom => 'Cor, quantidade, perfume, há quanto tempo...';

  @override
  String get bloomHint => 'Em que fase estão as flores? (opcional)';

  @override
  String get bloomStageBuds => 'Botões';

  @override
  String get bloomStageOpen => 'Flores abertas';

  @override
  String get bloomStageFading => 'Murchando';

  @override
  String bloomSeenIn(String months) {
    return 'Floresceu em: $months.';
  }

  @override
  String bloomSpeciesIn(String months) {
    return 'A espécie costuma florescer em: $months.';
  }

  @override
  String get bloomOutOfSeason => 'Por aqui, a época foi outra.';

  @override
  String get temperatureAlertTitle => 'Frio e calor nas próximas 48 horas';

  @override
  String temperatureAlertCold(String day, int degrees) {
    return '$day: mínima de $degrees °C';
  }

  @override
  String temperatureAlertHeat(String day, int degrees) {
    return '$day: máxima de $degrees °C';
  }

  @override
  String get temperatureAlertScope =>
      'Considera só os locais marcados como expostos à chuva.';

  @override
  String get temperatureAlertSettingTitle => 'Avisar de frio e calor no painel';

  @override
  String get temperatureAlertSettingSubtitle =>
      'Mostra um aviso quando a previsão das próximas 48 horas passa dos limites em locais ao ar livre, que são os marcados como expostos à chuva e com coordenadas.';

  @override
  String get temperatureAlertColdAt => 'Frio: mínima igual ou abaixo de';

  @override
  String get temperatureAlertHeatAt => 'Calor: máxima igual ou acima de';

  @override
  String temperatureDegrees(int degrees) {
    return '$degrees °C';
  }

  @override
  String get navPlants => 'Plantas';

  @override
  String get navMore => 'Mais';

  @override
  String get navRegisters => 'Cadastros';

  @override
  String get navRegistersSubtitle =>
      'O que as plantas têm em comum: a espécie, o lugar, o vaso, o solo e os produtos que você usa.';

  @override
  String get dashboardAdd => 'Registrar cuidado ou nova planta';

  @override
  String get dashboardRecordCare => 'Registrar cuidado';

  @override
  String get dashboardRecordCareSubtitle =>
      'Rega, adubação, poda e outros, em uma ou mais plantas';

  @override
  String get dashboardNewPlantSubtitle => 'Cadastrar mais uma planta no jardim';

  @override
  String get dashboardPickPlants => 'Em quais plantas?';

  @override
  String dashboardContinueWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continuar com $count plantas',
      one: 'Continuar com 1 planta',
      zero: 'Escolha as plantas',
    );
    return '$_temp0';
  }

  @override
  String get errorAccountUnsupported =>
      'Este servidor ainda não permite isso pelo app. Atualize o servidor e tente de novo.';

  @override
  String get errorWrongPassword => 'A senha atual não confere.';

  @override
  String get errorTooManyAttempts =>
      'Muitas tentativas. Espere alguns minutos e tente de novo.';

  @override
  String get passwordTooLong =>
      'Senha longa demais: o limite são 72 caracteres, e letras com acento e emojis contam mais.';

  @override
  String get myGarden => 'Meu jardim';

  @override
  String get gardenOpenThis => 'Abrir este jardim';

  @override
  String get gardenOpenNow => 'É o jardim aberto agora';

  @override
  String get gardenDetails => 'Ver detalhes';

  @override
  String get gardenLastSync => 'Última sincronização';

  @override
  String get gardenNeverSynced => 'Ainda não sincronizado neste aparelho';

  @override
  String get gardenStatus => 'Situação';

  @override
  String get gardenStatusConnected => 'Conectado ao servidor';

  @override
  String get gardenStatusDisconnected =>
      'Desconectado: nada é sincronizado até você entrar de novo';

  @override
  String get gardenServerAddress => 'Servidor';

  @override
  String get gardenSpaceUsed => 'Espaço neste aparelho';

  @override
  String get gardenSectionGarden => 'Jardim';

  @override
  String get gardenSectionAccount => 'Conta';

  @override
  String get gardenSectionServer => 'Servidor';

  @override
  String get gardenRenameSubtitle => 'O nome muda só neste aparelho';

  @override
  String get gardenMembersSubtitle => 'Quem vê e cuida deste jardim';

  @override
  String get gardenMcpSubtitle => 'Conecte assistentes de IA a este jardim';

  @override
  String get gardenOpenOtherSubtitle => 'Jardins desta conta no mesmo servidor';

  @override
  String get gardenNewSubtitle => 'Cria um jardim vazio para compartilhar';

  @override
  String get gardenAdminSubtitle => 'Contas, permissões, clima e acesso por IA';

  @override
  String get gardenDisconnectSubtitle =>
      'Sai da conta só neste aparelho; os dados ficam aqui';

  @override
  String get gardenRemoveFromDevice => 'Remover deste aparelho';

  @override
  String get gardenRemoveSubtitle =>
      'Apaga daqui plantas, registros e fotos; o servidor não muda';

  @override
  String get changePassword => 'Trocar senha';

  @override
  String get changePasswordSubtitle =>
      'Os outros aparelhos vão precisar entrar de novo';

  @override
  String get currentPasswordLabel => 'Senha atual';

  @override
  String get newPasswordLabel => 'Nova senha';

  @override
  String get confirmNewPasswordLabel => 'Repita a nova senha';

  @override
  String get passwordChanged =>
      'Senha trocada. Entre com a nova nos outros aparelhos.';

  @override
  String get logoutEverywhere => 'Sair de todos os aparelhos';

  @override
  String get logoutEverywhereSubtitle =>
      'Encerra todas as sessões da sua conta';

  @override
  String get logoutEverywhereTitle => 'Sair de todos os aparelhos?';

  @override
  String logoutEverywhereBody(String email) {
    return 'Todos os aparelhos com a conta $email deixam de sincronizar, inclusive este, até você entrar de novo com a senha. Nada é apagado. Os acessos por IA (MCP) continuam valendo e são revogados à parte.';
  }

  @override
  String get logoutEverywhereDone => 'Todas as sessões foram encerradas.';

  @override
  String get resetPassword => 'Redefinir senha';

  @override
  String resetPasswordTitle(String email) {
    return 'Nova senha para $email';
  }

  @override
  String get resetPasswordBody =>
      'As sessões dessa conta são encerradas em todos os aparelhos. Informe a nova senha à pessoa, que pode trocá-la depois.';

  @override
  String resetPasswordDone(String email) {
    return 'Senha de $email redefinida.';
  }

  @override
  String entryAuthorBy(String name) {
    return 'Por $name';
  }

  @override
  String entryAuthorEditedBy(String name) {
    return 'editado por $name';
  }

  @override
  String get entryAuthorYou => 'você';

  @override
  String get entryAuthorGone => 'alguém que saiu do jardim';

  @override
  String get gardensTitle => 'Jardins';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get loadFailedTitle => 'Não foi possível carregar';

  @override
  String get emptyPlantsMessage =>
      'Cadastre suas plantas para ser lembrado das regas e guardar a história de cada uma.';

  @override
  String get emptyPotsMessage =>
      'Reúna as plantas que dividem um vaso para regar e replantar todas de uma vez.';

  @override
  String get emptySpeciesMessage =>
      'A espécie guarda a frequência de rega e os cuidados que valem para todas as plantas dela.';

  @override
  String get emptySoilsMessage =>
      'Guarde as misturas que você usa para saber em que solo cada planta está.';

  @override
  String get emptyLocationsMessage =>
      'Separe as plantas por cômodo ou canto do jardim para cuidar de um lugar por vez.';

  @override
  String get emptyDefensivosMessage =>
      'Guarde os produtos que você aplica, com a carência, para ser avisado antes de colher.';

  @override
  String get emptyActivityTitle => 'Nenhum registro ainda';

  @override
  String get emptyActivityMessage =>
      'Regas, podas e observações aparecem aqui, dia a dia, conforme você registra.';

  @override
  String get emptyActivityAction => 'Ver minhas plantas';

  @override
  String get emptyAgendaTitle => 'Sua agenda começa com uma planta';

  @override
  String get emptyAgendaMessage =>
      'Cadastre uma planta e os cuidados dela aparecem aqui no dia certo.';

  @override
  String get agendaNoRemindersTitle => 'Nenhum lembrete de rega ainda';

  @override
  String agendaNoSchedule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plantas estão sem lembrete de rega',
      one: '$count planta está sem lembrete de rega',
    );
    return '$_temp0';
  }

  @override
  String get agendaNoScheduleHint =>
      'Defina de quantos em quantos dias regar, na planta ou na espécie.';

  @override
  String get agendaNoScheduleAction => 'Ver plantas sem lembrete';

  @override
  String get plantFilterNoSchedule => 'Sem lembrete de rega';

  @override
  String get floraBrasilMenu => 'Base de espécies (Flora do Brasil)';

  @override
  String get moreOptions => 'Mais opções';

  @override
  String get labelPotNotFound => 'Vaso não encontrado neste espaço';

  @override
  String backupLastDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Último backup há $days dias',
      one: 'Último backup há $days dia',
      zero: 'Último backup: hoje',
    );
    return '$_temp0';
  }

  @override
  String get backupNever => 'Nenhum backup feito neste aparelho';

  @override
  String get backupReminderTitle => 'Faça um backup das suas plantas';

  @override
  String get backupReminderBody =>
      'Seus dados estão só neste aparelho. Guarde um arquivo de backup em outro lugar para não perder nada se ele quebrar ou sumir.';

  @override
  String get backupReminderAction => 'Fazer backup';

  @override
  String get backupReminderLater => 'Lembrar depois';

  @override
  String get diaryExport => 'Exportar diário';

  @override
  String get diaryExportPdf => 'Diário em PDF';

  @override
  String get diaryExportCsv => 'Planilha (CSV)';

  @override
  String diarySavedTo(String path) {
    return 'Diário salvo em $path';
  }

  @override
  String get diaryFilePrefix => 'diario';

  @override
  String get diaryColumnDate => 'Data';

  @override
  String get diaryColumnType => 'Tipo';

  @override
  String get diaryColumnDetails => 'Detalhes';

  @override
  String get diaryColumnNote => 'Nota';

  @override
  String get diaryColumnPhotos => 'Fotos';
}
