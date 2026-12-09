// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Companion';

  @override
  String get navAnimals => 'Animais';

  @override
  String get navLitters => 'Ninhadas';

  @override
  String get navBuyers => 'Compradores';

  @override
  String get navSettings => 'Definições';

  @override
  String get languageName => 'Português';

  @override
  String get homeEmptyTitle => 'Ainda sem animais';

  @override
  String get homeEmptyBody =>
      'Um efetivo começa com um. Dê-lhe um nome, e o registo começa aqui.';

  @override
  String get homeAddAnimal => 'Adicionar animal';

  @override
  String get homeBreedingStock => 'Reprodutores';

  @override
  String get homeAllAnimals => 'Todos os animais';

  @override
  String get homeSearchHint =>
      'Pesquisar por nome, número, chip, nota ou comprador';

  @override
  String homeNoMatches(String query) {
    return 'Nada corresponde a «$query»';
  }

  @override
  String homeAnimalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animais',
      one: '1 animal',
      zero: 'Sem animais',
    );
    return '$_temp0';
  }

  @override
  String get animalName => 'Nome';

  @override
  String get animalSpecies => 'Espécie';

  @override
  String get animalBreed => 'Raça';

  @override
  String get animalSex => 'Sexo';

  @override
  String get animalBirthDate => 'Data de nascimento';

  @override
  String animalBornOn(String day) {
    return 'Nascido a $day';
  }

  @override
  String get animalStatus => 'Estado';

  @override
  String get animalMicrochip => 'Número de microchip';

  @override
  String get animalMicrochipDate => 'Microchip colocado a';

  @override
  String get animalLitter => 'Ninhada';

  @override
  String get animalNone => 'Nenhum';

  @override
  String get animalRegistrationNo => 'Número de registo';

  @override
  String get animalRegistry => 'Registo';

  @override
  String get animalColor => 'Cor';

  @override
  String get animalNotes => 'Notas';

  @override
  String get animalIsBreedingStock => 'Manter como reprodutor';

  @override
  String get animalAddTitle => 'Adicionar animal';

  @override
  String get animalEditTitle => 'Editar animal';

  @override
  String animalDeleteTitle(String name) {
    return 'Eliminar $name?';
  }

  @override
  String animalDeleteLittersNote(int litters, int puppies) {
    return 'Isto elimina também $litters das suas ninhadas, e os $puppies cachorros que registaram ficam nos seus animais mas sem o registo da mãe.';
  }

  @override
  String get animalDeleteBody =>
      'São também eliminadas as vacinas, os testes de saúde, os pesos, as visitas e os sintomas, com qualquer entrega registada, as suas fotografias e os ficheiros que as guardam neste telemóvel, e o contrato anexado a essa entrega. Isto não pode ser anulado.';

  @override
  String get animalNameRequired => 'O nome é obrigatório';

  @override
  String get animalSpeciesRequired => 'Escolha uma espécie';

  @override
  String get sexMale => 'Macho';

  @override
  String get sexFemale => 'Fêmea';

  @override
  String get sexUnknown => 'Desconhecido';

  @override
  String get statusActive => 'Comigo';

  @override
  String get statusSold => 'Entregue';

  @override
  String get statusRetired => 'Retirado';

  @override
  String get statusDeceased => 'Falecido';

  @override
  String get recordsVaccinations => 'Vacinas';

  @override
  String get recordsHealthTests => 'Testes de saúde';

  @override
  String get recordsWeights => 'Pesos';

  @override
  String get recordsVisits => 'Visitas ao veterinário';

  @override
  String get recordsSymptoms => 'Sintomas';

  @override
  String get recordsPhotos => 'Fotos';

  @override
  String get recordsPlacements => 'Entregas';

  @override
  String get recordsEmpty => 'Ainda nada registado.';

  @override
  String get detailStoryLine => 'Cada linha aqui faz parte da sua história.';

  @override
  String get detailDiedLine => 'O registo fica como estava.';

  @override
  String placedFarewell(String name) {
    return '$name foi para um novo lar. O registo fica consigo.';
  }

  @override
  String reminderHeadsUpBody(String what, String dueDay) {
    return 'Aviso: $what vence a $dueDay';
  }

  @override
  String reminderDueBody(String what) {
    return '$what é hoje. Dois minutos chegam';
  }

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionAdd => 'Adicionar';

  @override
  String get actionClose => 'Fechar';

  @override
  String get actionRetry => 'Tentar de novo';

  @override
  String get actionClear => 'Limpar';

  @override
  String get actionReplace => 'Substituir';

  @override
  String get lockTitle => 'O Companion está bloqueado';

  @override
  String get lockEnterPin => 'Introduza o seu PIN';

  @override
  String get lockUnlock => 'Desbloquear';

  @override
  String get lockWrongPin => 'PIN errado';

  @override
  String get lockSetPinTitle => 'Criar um PIN';

  @override
  String get lockSetPinBody =>
      'Quatro dígitos ou mais. Fica neste dispositivo e não pode ser recuperado, por isso escreva-o.';

  @override
  String get lockConfirmPin => 'Repita o PIN';

  @override
  String get lockPinTooShort => 'Quatro dígitos ou mais';

  @override
  String get lockPinMismatch => 'Os dois PIN não coincidem';

  @override
  String get lockEnable => 'Bloquear a aplicação';

  @override
  String get lockDisable => 'Desligar o bloqueio';

  @override
  String get lockCurrentPin => 'PIN atual';

  @override
  String get lockChangeFailed =>
      'O telefone não alterou o bloqueio da aplicação.';

  @override
  String get lockChangePinDone => 'PIN alterado.';

  @override
  String lockTooManyAttempts(int seconds) {
    return 'Demasiados PIN errados. Tente de novo em $seconds s.';
  }

  @override
  String get settingsAppLock => 'Bloqueio da aplicação';

  @override
  String get settingsChangePin => 'Alterar o PIN';

  @override
  String get settingsChangePinBody =>
      'Introduza o PIN atual e escolha um novo.';

  @override
  String get buyersSearchHint => 'Pesquisar por nome, telefone ou e-mail';

  @override
  String get littersSearchHint => 'Pesquisar por ninhada, mãe ou pai';

  @override
  String get listNoMatches => 'Nada corresponde a esta pesquisa.';

  @override
  String get settingsBiometric => 'Impressão digital';

  @override
  String get settingsBiometricBody =>
      'Oferecer a impressão digital deste telemóvel no ecrã de bloqueio';

  @override
  String get settingsBiometricUnavailable =>
      'Nenhuma impressão digital está registada neste telemóvel';

  @override
  String get unlockWithBiometric => 'Desbloquear com impressão digital';

  @override
  String get unlockWithBiometricReason => 'Desbloquear o Companion';

  @override
  String get biometricNotStored =>
      'O telemóvel não conseguiu guardar esta escolha.';

  @override
  String get financeReportButton => 'Relatório financeiro anual';

  @override
  String get financeReportDialogTitle => 'Qual ano?';

  @override
  String get financeReportNoData =>
      'Nenhuma transferência com preço ou despesa veterinária registada ainda.';

  @override
  String financePdfTitle(int year) {
    return 'Finanças $year';
  }

  @override
  String get financeCurrency => 'Moeda';

  @override
  String get financeIncome => 'Receitas';

  @override
  String get financeExpenses => 'Despesas';

  @override
  String get financeNet => 'Líquido';

  @override
  String financeCount(int count) {
    return '$count lançamentos';
  }

  @override
  String get calendarTitle => 'Calendário';

  @override
  String get calendarPreviousMonth => 'Mês anterior';

  @override
  String get calendarNextMonth => 'Mês seguinte';

  @override
  String get calendarNoEvents => 'Nada neste dia.';

  @override
  String get calendarDoseDue => 'Vacina em falta';

  @override
  String get calendarDoseGiven => 'Vacina dada';

  @override
  String get calendarMating => 'Cobrição';

  @override
  String get calendarExpectedWhelping => 'Parto esperado';

  @override
  String get calendarWhelping => 'Parto';

  @override
  String get calendarWeaning => 'Desmame';

  @override
  String get calendarTestExpiry => 'Rastreio a expirar';

  @override
  String get calendarVisit => 'Visita veterinária';

  @override
  String get backupBannerNever => 'Nenhuma cópia saiu ainda deste telemóvel';

  @override
  String backupBannerStale(int days) {
    return '$days dias desde a última cópia';
  }

  @override
  String get visitLocation => 'Localização';

  @override
  String get visitOpenInMaps => 'Abrir no Mapas';

  @override
  String get visitMapsFailed => 'Nenhuma aplicação de mapas respondeu.';

  @override
  String get herdFilterBreeding => 'Só reprodução';

  @override
  String get herdFilterAll => 'Todos';

  @override
  String get herdSpeciesDogs => 'Cães';

  @override
  String get herdSpeciesCats => 'Gatos';

  @override
  String get herdFilterAnyStatus => 'Qualquer estado';

  @override
  String get herdSortTitle => 'Ordenar e estado';

  @override
  String get herdSortLedger => 'Ordem do registo';

  @override
  String get herdSortName => 'Nome';

  @override
  String get herdSortYoungest => 'Mais novos primeiro';

  @override
  String get herdSortOldest => 'Mais velhos primeiro';

  @override
  String get herdSortNewest => 'Adicionados recentemente';

  @override
  String get herdNoFilterMatches =>
      'Nenhum animal corresponde a estes filtros.';

  @override
  String get herdClearFilters => 'Limpar filtros';

  @override
  String get settingsTheme => 'Aparência';

  @override
  String get settingsThemeSystem => 'Predefinição do sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get themeNotStored =>
      'O telemóvel não conseguiu guardar esta aparência.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Idioma do sistema';

  @override
  String get languageNotStored => 'O telefone não guardou este idioma.';

  @override
  String get startupFailedTitle =>
      'O Companion não conseguiu abrir o livro de criação neste telefone.';

  @override
  String get startupFailedBody =>
      'Os seus registos continuam no ficheiro. Feche a aplicação e abra-a de novo.';

  @override
  String get settingsAbout => 'Acerca';

  @override
  String get settingsTrial => 'Período experimental';

  @override
  String settingsTrialRemaining(String days) {
    return 'Faltam $days dias';
  }

  @override
  String get settingsTrialOver => 'O período experimental terminou';

  @override
  String get settingsBuildTag => 'Versão';

  @override
  String get settingsOfflineNote =>
      'Tudo fica neste dispositivo. Sem conta, sem servidor, sem rastreio.';

  @override
  String get settingsExport => 'Exportar registos';

  @override
  String get settingsExportBody =>
      'Um ficheiro ZIP com todos os registos e fotografias deste telefone';

  @override
  String get settingsImport => 'Restaurar de um pacote';

  @override
  String get settingsImportBody => 'Voltar a ler um pacote neste telefone';

  @override
  String settingsLastBackup(String day) {
    return 'Última cópia: $day';
  }

  @override
  String get settingsNeverBackedUp => 'Nenhuma cópia saiu ainda deste telefone';

  @override
  String get settingsCsv => 'Folha de cálculo (CSV)';

  @override
  String get settingsCsvBody =>
      'Para o seu contabilista, um formulário de registo ou um coproprietário. Abre no Excel, Numbers ou Google Sheets.';

  @override
  String get settingsCsvHerd => 'Animais';

  @override
  String get settingsCsvLitters => 'Ninhadas';

  @override
  String get settingsCsvVaccinations => 'Vacinas';

  @override
  String get settingsCsvPlacements => 'Entregas';

  @override
  String csvShared(String file) {
    return '$file está pronto a enviar';
  }

  @override
  String get csvShareFailed => 'A folha não pôde ser escrita neste telefone';

  @override
  String get csvEmpty => 'Ainda não há nada para exportar neste telefone';

  @override
  String get csvColAnimal => 'Animal';

  @override
  String get csvColCountry => 'País';

  @override
  String get csvColPuppies => 'Cachorros';

  @override
  String get csvColBreedingStock => 'Reprodutor';

  @override
  String get csvColYes => 'sim';

  @override
  String get csvColNo => 'não';

  @override
  String packShared(String file) {
    return '$file está pronto a enviar';
  }

  @override
  String get packShareFailed => 'O pacote não pôde ser escrito neste telefone';

  @override
  String get packReadFailed => 'Não foi possível abrir esse ficheiro';

  @override
  String get packNotAPack =>
      'Esse ficheiro não é um pacote Companion, ou está danificado';

  @override
  String get packFromTheFuture =>
      'Esse pacote vem de um Companion mais recente do que este';

  @override
  String packIncomplete(String table) {
    return 'Falta parte do livro nesse pacote: $table';
  }

  @override
  String packUnknownTable(String table) {
    return 'Esse pacote contém uma tabela que este Companion não conhece: $table';
  }

  @override
  String packBadValue(String detail) {
    return 'Esse pacote contém um valor que este Companion não consegue ler: $detail';
  }

  @override
  String get packRestoreTitle => 'Substituir tudo o que está neste telefone?';

  @override
  String packRestoreBody(int animals, int rows, String day) {
    return 'De $day. Animais: $animals. Registos: $rows. A restauração substitui tudo o que está agora neste telefone.';
  }

  @override
  String packRestored(int rows) {
    return 'Registos restaurados: $rows';
  }

  @override
  String get packRestoreFailed =>
      'O pacote não pôde ser restaurado. Nada mudou neste telefone.';

  @override
  String get litterAdd => 'Nova ninhada';

  @override
  String get litterEditTitle => 'Editar ninhada';

  @override
  String get litterAddPuppies => 'Adicionar cachorros';

  @override
  String get litterHowMany => 'Quantos?';

  @override
  String get litterAddTitle => 'Registar uma ninhada';

  @override
  String get litterEmptyTitle => 'Ainda sem ninhadas';

  @override
  String get litterEmptyBody =>
      'Registe um acasalamento para acompanhar a gestação e registar os cachorros num só passo.';

  @override
  String get litterName => 'Nome da ninhada';

  @override
  String get litterNameRequired => 'O nome da ninhada é obrigatório';

  @override
  String get litterDam => 'Mãe';

  @override
  String get litterDamRequired => 'Escolha a mãe';

  @override
  String get litterDamMissing => 'Mãe eliminada';

  @override
  String get litterSire => 'Pai';

  @override
  String get litterSireUnknown => 'Pai desconhecido';

  @override
  String get litterNoDams => 'Marque primeiro uma fêmea como reprodutora';

  @override
  String get litterMatingDate => 'Data do acasalamento';

  @override
  String get litterWhelpingDate => 'Data do parto';

  @override
  String get litterWeaningDate => 'Data do desmame';

  @override
  String get litterWhelpingBeforeMating =>
      'A data do parto é anterior à do acasalamento.';

  @override
  String get litterWeaningBeforeWhelping =>
      'A data do desmame é anterior à do parto.';

  @override
  String litterExpected(String date) {
    return 'Parto previsto: $date';
  }

  @override
  String get statsTitle => 'O criadouro em números';

  @override
  String get settingsStats => 'O criadouro em números';

  @override
  String get statsHerdGroup => 'Quem está cá';

  @override
  String get statsBreedingGroup => 'Ninhadas e cachorros';

  @override
  String get statsMoneyGroup => 'Entregas';

  @override
  String get statsAtHome => 'Animais em casa';

  @override
  String get statsBreedingStock => 'Reprodutores';

  @override
  String get statsFemales => 'Fêmeas em casa';

  @override
  String get statsMales => 'Machos em casa';

  @override
  String get statsEverRecorded => 'Todos os registados';

  @override
  String get statsWhelpings => 'Ninhadas no registo';

  @override
  String get statsPuppies => 'Cachorros das suas ninhadas';

  @override
  String statsPuppiesThisYear(String year) {
    return 'Cachorros nascidos em $year';
  }

  @override
  String get statsPlacements => 'Entregas';

  @override
  String get statsUnnamedCurrency => 'Sem moeda indicada';

  @override
  String statsHandoverCount(String count) {
    return '$count delas pagas';
  }

  @override
  String get statsNoRevenue => 'Nenhum preço registado';

  @override
  String get statsFooter =>
      'Contado a partir do seu próprio registo, neste telemóvel. Nada disto sai dele.';

  @override
  String get birthdayTitle => 'A chegar';

  @override
  String get birthdayToday => 'hoje';

  @override
  String birthdayIn(String days) {
    return 'em $days';
  }

  @override
  String birthdayTurning(String name, String years) {
    return '$name faz $years';
  }

  @override
  String get heatCardTitle => 'Prócio seguinte';

  @override
  String heatCardWindow(String earliest, String latest) {
    return 'Entre $earliest e $latest';
  }

  @override
  String heatCardSteady(String count) {
    return 'Com base em $count ciclos do próprio registo.';
  }

  @override
  String get heatCardThin =>
      'Só há um ciclo registado, por isso a janela é ampla. Registe outro acasalamento e ela estreita.';

  @override
  String heatCardWhelping(String day) {
    return 'Um acasalamento nesta janela daria à luz por volta de $day.';
  }

  @override
  String get bulkVaccineTitle => 'Vacinar em conjunto';

  @override
  String bulkVaccineCount(String count) {
    return '$count animais recebem a mesma dose';
  }

  @override
  String get bulkVaccineAction => 'Vacinar a ninhada';

  @override
  String bulkVaccineDone(String count) {
    return 'Registado para $count animais';
  }

  @override
  String get pedigreeTitle => 'Pedigree';

  @override
  String litterPuppyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cachorros',
      one: '1 cachorro',
      zero: 'Nenhum cachorro registado',
    );
    return '$_temp0';
  }

  @override
  String get litterPuppiesToRegister => 'Cachorros nascidos';

  @override
  String get litterPuppiesHint =>
      'Cada cachorro é adicionado aos seus animais, com o nome da ninhada';

  @override
  String get litterNoPuppies =>
      'Ainda não há cachorros registados para esta ninhada.';

  @override
  String get litterGone => 'Esta ninhada foi eliminada.';

  @override
  String litterDeleteTitle(String name) {
    return 'Eliminar $name?';
  }

  @override
  String get litterDeleteBody =>
      'Os cachorros ficam nos seus animais; só o registo do acasalamento é removido. Isto não pode ser anulado.';

  @override
  String get animalGone => 'Este animal foi eliminado.';

  @override
  String get animalDeathDate => 'Morreu a';

  @override
  String get animalDam => 'Mãe';

  @override
  String get animalSire => 'Pai';

  @override
  String get valueUnknown => 'Não registado';

  @override
  String get recordDeleteTitle => 'Eliminar este registo?';

  @override
  String get recordSaveFailed =>
      'Isto não pôde ser guardado. Nada foi escrito.';

  @override
  String get recordDeleteFailed =>
      'Isto não pôde ser eliminado. O registo continua lá.';

  @override
  String get recordDateBeforeBirth =>
      'Esta data é anterior ao nascimento deste animal.';

  @override
  String get vaccinationAdd => 'Adicionar vacina';

  @override
  String get vaccinationAddTitle => 'Registar uma vacina';

  @override
  String get vaccinationEditTitle => 'Editar vacina';

  @override
  String get vaccinationName => 'Vacina';

  @override
  String get vaccinationNameRequired => 'O nome da vacina é obrigatório';

  @override
  String get vaccinationGiven => 'Administrada a';

  @override
  String get vaccinationNextDue => 'Próxima dose';

  @override
  String get vaccinationNextDueHint =>
      'Uma dose cuja data já passou é marcada como atrasada.';

  @override
  String get doseDueBeforeAdministered =>
      'A próxima dose seria devida antes desta.';

  @override
  String get vaccinationOverdue => 'Atrasada';

  @override
  String get vaccinationManufacturer => 'Fabricante';

  @override
  String get vaccinationBatch => 'Número de lote';

  @override
  String get vaccinationVet => 'Veterinário';

  @override
  String get vaccinationClinic => 'Clínica';

  @override
  String get vaccinationCertificate => 'Número do certificado';

  @override
  String get vaccinationDeleteBody =>
      'A dose é removida do histórico deste animal. Isto não pode ser anulado.';

  @override
  String get weightAdd => 'Adicionar peso';

  @override
  String get weightKg => 'Peso (kg)';

  @override
  String get weightColumn => 'Peso';

  @override
  String get weightRequired => 'Introduza o peso';

  @override
  String get weightInvalid => 'Introduza um peso como 4,2';

  @override
  String get weightMeasuredOn => 'Medido a';

  @override
  String get unitKg => 'kg';

  @override
  String get unitGrams => 'g';

  @override
  String get weightNote => 'Nota';

  @override
  String get weightDeleteBody =>
      'A pesagem é removida. Isto não pode ser anulado.';

  @override
  String get weightAppendOnlyHint =>
      'As pesagens nunca são editadas. Mediu mal? Elimine e pese de novo.';

  @override
  String get animalSpeciesHelper => 'cão · gato';

  @override
  String get healthTestAdd => 'Adicionar teste';

  @override
  String get healthTestAddTitle => 'Registar um teste de saúde';

  @override
  String get healthTestEditTitle => 'Editar teste de saúde';

  @override
  String get healthTestType => 'Rastreio';

  @override
  String get healthTestTypeRequired => 'Dê um nome ao rastreio';

  @override
  String get healthTestResult => 'Resultado';

  @override
  String get healthTestResultRequired => 'Introduza o resultado';

  @override
  String get healthTestResultHelper => 'Clear · Carrier · Affected';

  @override
  String get healthTestDate => 'Testado a';

  @override
  String get healthTestValidUntil => 'Válido até';

  @override
  String get certificateExpiresBeforeTest =>
      'Este certificado expira antes do dia do teste que certifica.';

  @override
  String get healthTestBody => 'Organismo';

  @override
  String get healthTestVerifiedBy => 'Verificado por';

  @override
  String get healthTestExpired => 'Expirado';

  @override
  String get healthTestDeleteBody =>
      'O rastreio é removido do histórico deste animal. Isto não pode ser anulado.';

  @override
  String get visitAdd => 'Adicionar visita';

  @override
  String get visitAddTitle => 'Registar uma visita ao veterinário';

  @override
  String get visitEditTitle => 'Editar visita ao veterinário';

  @override
  String get visitDate => 'Data da visita';

  @override
  String get visitReason => 'Motivo';

  @override
  String get visitNoReason => 'Consulta';

  @override
  String get visitOutcome => 'Resultado';

  @override
  String get visitCost => 'Custo';

  @override
  String get visitCostInvalid => 'Introduza um valor como 250';

  @override
  String get visitCurrency => 'Moeda';

  @override
  String get visitDeleteBody =>
      'A visita é removida do histórico deste animal. Isto não pode ser anulado.';

  @override
  String get symptomAdd => 'Adicionar sintoma';

  @override
  String get symptomAddTitle => 'Registar um sintoma';

  @override
  String get symptomEditTitle => 'Editar sintoma';

  @override
  String get symptomName => 'Sintoma';

  @override
  String get symptomNameRequired => 'Escreva o que viu';

  @override
  String get symptomSeverity => 'Gravidade';

  @override
  String get severityMild => 'Ligeiro';

  @override
  String get severityModerate => 'Moderado';

  @override
  String get severitySevere => 'Grave';

  @override
  String get symptomObservedOn => 'Visto a';

  @override
  String get symptomState => 'Estado';

  @override
  String get symptomOngoing => 'Continua';

  @override
  String get symptomResolved => 'Resolvido';

  @override
  String get symptomDeleteBody =>
      'O sintoma é removido do histórico deste animal. Isto não pode ser anulado.';

  @override
  String get photoAdd => 'Adicionar foto';

  @override
  String get photoFromGallery => 'Escolher da galeria';

  @override
  String get photoFromCamera => 'Tirar uma foto';

  @override
  String get photoDeleteBody =>
      'A fotografia é removida do livro deste animal, e o ficheiro com ela. Isto não pode ser anulado.';

  @override
  String get photoMissing => 'Não está neste telefone';

  @override
  String get photoTooLarge => 'Esta fotografia é demasiado grande para guardar';

  @override
  String get photoNotAnImage => 'Este ficheiro não é uma fotografia';

  @override
  String get placementAdd => 'Adicionar entrega';

  @override
  String get placementAddTitle => 'Registar uma entrega';

  @override
  String get placementEditTitle => 'Editar entrega';

  @override
  String get placementBuyer => 'Comprador';

  @override
  String get placementNoBuyer => 'Comprador não registado';

  @override
  String get placementDate => 'Entregue a';

  @override
  String get placementPrice => 'Preço';

  @override
  String get placementPriceInvalid => 'Introduza um valor como 2500';

  @override
  String get placementCurrency => 'Moeda';

  @override
  String get placementGuarantee => 'Condições de garantia';

  @override
  String get contractAttach => 'Anexar um contrato';

  @override
  String get contractAttached => 'Contrato anexado';

  @override
  String get contractStoredName => 'Um documento anexado antes';

  @override
  String get contractRemove => 'Remover o contrato';

  @override
  String get contractOpen => 'Abrir o contrato';

  @override
  String get contractMissing => 'Esse documento não está neste telemóvel';

  @override
  String get contractOpenFailed => 'Não foi possível abrir o documento';

  @override
  String get contractPickFailed => 'Não foi possível escolher nenhum documento';

  @override
  String get contractTooLarge => 'Esse ficheiro é grande demais para guardar';

  @override
  String get placementDeleteBody =>
      'A entrega é removida do histórico deste animal. O comprador fica nos seus contactos. Isto não pode ser anulado.';

  @override
  String get buyerAdd => 'Novo comprador';

  @override
  String get buyerAddTitle => 'Adicionar um comprador';

  @override
  String get buyerEditTitle => 'Editar comprador';

  @override
  String get buyerPhone => 'Telefone';

  @override
  String get buyerEmail => 'E-mail';

  @override
  String get buyerCountryCode => 'Indicativo do país';

  @override
  String get buyersEmptyTitle => 'Ainda sem compradores';

  @override
  String get buyersEmptyBody =>
      'Um comprador junta-se com uma entrega — ou aqui, antes: quem lhe comprou no ano passado ainda quer o pedigree.';

  @override
  String get buyersNoAnimals => 'Nenhum animal registado para este contacto';

  @override
  String buyerDeleteBody(String name) {
    return '$name é removido dos seus contactos. A entrega fica no histórico do animal, sem comprador indicado. Isto não pode ser anulado.';
  }

  @override
  String get pdfAction => 'Dossiê PDF';

  @override
  String get pdfFailed => 'Não foi possível criar o PDF';

  @override
  String get pdfTitle => 'Registo de saúde e linhagem';

  @override
  String get pdfLitterTitle => 'Registo de ninhada';

  @override
  String pdfGenerated(String day) {
    return 'Gerado a $day';
  }

  @override
  String get pdfPedigree => 'Pedigree';

  @override
  String get pdfLitters => 'Ninhadas deste animal';

  @override
  String get pdfPuppies => 'Cachorros';

  @override
  String get pdfPlacement => 'Entrega';

  @override
  String get pdfBuyer => 'Comprador';

  @override
  String get pdfPhone => 'Telefone';

  @override
  String get pdfEmail => 'E-mail';

  @override
  String get pdfPlacedOn => 'Entregue a';

  @override
  String get pdfPrice => 'Preço';

  @override
  String get pdfGuarantee => 'Condições de garantia';

  @override
  String get pdfChartAxes =>
      'Peso em quilogramas em função da idade em meses. A tabela acima escreve o peso de um cachorro pequeno em gramas.';

  @override
  String get pdfDisclaimer =>
      'Produzido offline pelo Companion a partir dos registos do próprio criador. Não é um certificado veterinário.';

  @override
  String get triageTitle => 'O que fazer a seguir';

  @override
  String get triageActNow => 'Agir agora';

  @override
  String get triageWatch => 'Continuar a vigiar';

  @override
  String get triageRoutineVet => 'Visita veterinária de rotina';

  @override
  String get triageNothing => 'Nada neste registo pede um passo seguinte';

  @override
  String get triageNotDiagnosis =>
      'O Companion lê apenas o que escreveu aqui. Isto não é um diagnóstico veterinário.';

  @override
  String triageNoDoseYoung(String days) {
    return 'Sem vacina registada, aos $days';
  }

  @override
  String triageDoseOverdue(String name, String days) {
    return '$name era devido há $days';
  }

  @override
  String triageDoseDueSoon(String name, String days) {
    return '$name é devido dentro de $days';
  }

  @override
  String triageDoseToday(String what) {
    return '$what vence hoje';
  }

  @override
  String triageWeightLossPuppy(String percent) {
    return 'Um animal jovem perdeu $percent% do seu peso desde a última pesagem';
  }

  @override
  String triageWeightLoss(String percent) {
    return 'O peso caiu $percent% desde a última pesagem';
  }

  @override
  String triageNoGainPuppy(String days) {
    return 'Quase nenhum ganho de peso em $days';
  }

  @override
  String triageTestFlagged(String name) {
    return '$name não voltou limpo';
  }

  @override
  String triageTestExpired(String name, String days) {
    return 'O certificado $name expirou há $days';
  }

  @override
  String triageWhelpingOverdue(String name, String days) {
    return '$name: o parto está $days além da data prevista';
  }

  @override
  String triageSevereSymptom(String name) {
    return '$name foi registado como grave e continua';
  }

  @override
  String triageSymptomUnresolved(String name, String days) {
    return '$name foi visto há $days e continua';
  }

  @override
  String get agendaTitle => 'Vacinas a marcar';

  @override
  String daysSingle(String n) {
    return '$n dia';
  }

  @override
  String daysDual(String n) {
    return '$n dias';
  }

  @override
  String get onboardingSlide1Title => 'Um registo por animal';

  @override
  String get onboardingSlide1Body =>
      'Um cão ou um gato, a raça, a data de nascimento e de onde veio. O primeiro leva menos de um minuto.';

  @override
  String get onboardingSlide2Title => 'A saúde, por ordem';

  @override
  String get onboardingSlide2Body =>
      'Vacinas com a próxima data, pesagens, testes e visitas. O Companion agenda o lembrete por si.';

  @override
  String get onboardingSlide3Title => 'A história viaja com ele';

  @override
  String get onboardingSlide3Body =>
      'Um PDF ou uma folha de cálculo para o comprador, e um único ZIP que leva cada registo e cada fotografia para um telefone novo.';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get onboardingNext => 'Seguinte';

  @override
  String get onboardingStart => 'Adicionar o primeiro animal';

  @override
  String get settingsOnboarding => 'Ver a introdução outra vez';

  @override
  String get settingsHelp => 'Ajuda';

  @override
  String get settingsRate => 'Avaliar o Companion';

  @override
  String get settingsRateBody => 'Abre o cartão de avaliação da loja.';

  @override
  String get settingsWhatsNew => 'Novidades';

  @override
  String get settingsPrivacy => 'Privacidade';

  @override
  String get settingsTerms => 'Termos de utilização';

  @override
  String get settingsLicenses => 'Licenças de código aberto';

  @override
  String get settingsShare => 'Partilhar Companion';

  @override
  String get settingsShareBody => 'Uma ligação e um código QR para a aplicação';

  @override
  String get shareTitle => 'Partilhar Companion';

  @override
  String get shareLinkLabel => 'Ligação da loja';

  @override
  String get shareCopy => 'Copiar ligação';

  @override
  String get shareCopied => 'Ligação copiada.';

  @override
  String get shareCopyFailed =>
      'Este telemóvel não conseguiu copiar a ligação.';

  @override
  String get shareQrLabel => 'Código QR';

  @override
  String get shareQrBody =>
      'Aponte a câmara de outro telemóvel para este código.';

  @override
  String get rateUnavailable =>
      'Este telefone não consegue mostrar o cartão de avaliação agora.';

  @override
  String get aboutTitle => 'Acerca do Companion';

  @override
  String get aboutBody =>
      'Um registo offline para uma criação pequena. Sem conta, sem servidor, sem rastreio — os registos vivem neste telefone e só saem pelas suas mãos.';

  @override
  String aboutVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get privacyTitle => 'Privacidade';

  @override
  String get privacyIntro =>
      'O Companion guarda uma só coisa: o que escreveu sobre os seus animais. Esta página diz onde está e o que o pode tirar deste telefone.';

  @override
  String get privacyStoredHeading => 'O que é guardado';

  @override
  String get privacyStoredBody =>
      'Cada animal, vacina, pesagem, teste, visita, sintoma, entrega e contacto de comprador — e as fotografias anexadas — numa base de dados e numa pasta de imagens dentro do armazenamento privado da aplicação. O Android mantém essa pasta fora do alcance de outras aplicações, e os ficheiros não são cifrados além disso.';

  @override
  String get privacyBackupHeading => 'O que sai deste telefone';

  @override
  String get privacyBackupBody =>
      'Apenas o que exporta: um ZIP com todos os registos e imagens, um CSV de uma tabela, ou um PDF de um animal. Cada um vai para onde o enviar, por isso uma cópia leva nomes e telefones dos seus compradores — trate o ficheiro como o papel que substitui. Ligue o bloqueio se o telefone viajar.';

  @override
  String get privacyCollectHeading => 'O que é recolhido sobre si';

  @override
  String get privacyCollectBody =>
      'Nada. Não há analítica, nem relatórios de falhas, nem identificador publicitário, nem qualquer chamada de rede nesta aplicação.';

  @override
  String get privacyRemoveHeading => 'Como apagar';

  @override
  String get privacyRemoveBody =>
      'Desinstalar remove a base de dados e a pasta de imagens. Não há cópia em lado nenhum, por isso exporte um pacote primeiro se os registos importam — e o PIN do bloqueio também não é recuperável.';

  @override
  String get termsTitle => 'Termos de utilização';

  @override
  String get termsUseHeading => 'Para que serve esta aplicação';

  @override
  String get termsUseBody =>
      'Manter os seus próprios registos sobre os animais à sua guarda. Uma licença por pessoa; instale-a nos telefones que usa.';

  @override
  String get termsDataHeading => 'Os seus dados são seus';

  @override
  String get termsDataBody =>
      'Não guardamos cópia e não podemos restaurar nada. As cópias são da sua responsabilidade, e o botão de exportar nas Definições é todo o mecanismo.';

  @override
  String get termsAdviceHeading => 'Não é conselho veterinário';

  @override
  String get termsAdviceBody =>
      'O Companion repete o que escreveu e faz aritmética com datas e pesos. Não diagnostica, e um lembrete é uma entrada de calendário, não uma opinião clínica. Ligue a um veterinário.';

  @override
  String get termsWarrantyHeading => 'Sem garantia';

  @override
  String get termsWarrantyBody =>
      'A aplicação é fornecida tal como está. Na medida em que a lei o permite, não se aceita responsabilidade por um registo perdido, um lembrete falhado ou uma decisão tomada com base no que aqui está escrito.';

  @override
  String get helpTitle => 'Ajuda';

  @override
  String get helpQ1 => 'Como faço uma cópia?';

  @override
  String get helpA1 =>
      'Definições, depois Exportar registos. O ZIP leva cada linha e cada fotografia; envie-o para si e guarde-o. Restaurar relê o mesmo ficheiro em qualquer telefone.';

  @override
  String get helpQ2 => 'Esqueci-me do PIN';

  @override
  String get helpA2 =>
      'Não é recuperável, porque só se guarda um hash. Desinstalar apaga o bloqueio e com ele o registo, por isso se tiver um pacote recente restaure-o depois.';

  @override
  String get helpQ3 => 'Perdi o telefone';

  @override
  String get helpA3 =>
      'Nada está num servidor, por isso nada pode voltar. Um pacote exportado antes restaura o registo num telefone novo; um que nunca exportou está perdido.';

  @override
  String get helpQ4 => 'De onde vêm os lembretes?';

  @override
  String get helpA4 =>
      'Das próximas datas que escreveu. O Companion marca um alarme um mês antes e outro na própria manhã; se as notificações estiverem desligadas, as datas continuam na agenda do efetivo.';

  @override
  String get helpQ5 => 'Porque diz uma fotografia que não está neste telefone?';

  @override
  String get helpA5 =>
      'A linha sobreviveu e o ficheiro não — normalmente depois de restaurar um pacote sem fotografias. Adicionar a fotografia outra vez resolve.';

  @override
  String get helpQ6 => 'Posso entregar o registo do animal?';

  @override
  String get helpA6 =>
      'Sim. Abra o animal e exporte o PDF: um documento fixo que o comprador guarda sem esta aplicação. A entrega em si fica registada na mesma página.';

  @override
  String get helpQ7 => 'Que línguas existem?';

  @override
  String get helpA7 =>
      'Inglês, árabe, francês, alemão, espanhol, italiano, português e neerlandês. Definições, depois Idioma — a mudança aplica-se de imediato.';

  @override
  String get helpQ8 => 'Algo está errado na aplicação';

  @override
  String get helpA8 =>
      'Escreva-nos e diga o que estava a fazer quando aconteceu. A versão está na página Acerca.';

  @override
  String get helpContactHeading => 'Escreva-nos';

  @override
  String get whatsNewTitle => 'Novidades';

  @override
  String get whatsNew1 =>
      'Fotografias nos cartões do efetivo, e um desenho mais quente e amplo em todo o lado.';

  @override
  String get whatsNew2 => 'Um lembrete tocado abre o animal a que se refere.';

  @override
  String get whatsNew3 =>
      'A exportação da folha de cálculo fala a língua que está a ler.';

  @override
  String get whatsNew4 =>
      'Mais cinco línguas: alemão, espanhol, italiano, português e neerlandês.';

  @override
  String get whatsNew5 =>
      'Páginas de privacidade, termos e ajuda, e uma linha de avaliação nas Definições.';

  @override
  String get whatsNew6 =>
      'Uma só lista por animal: cada vacina, pesagem, visita e entrega por data.';

  @override
  String get timelineTitle => 'O que aconteceu';

  @override
  String get timelineEmpty => 'Ainda nada com data.';

  @override
  String timelineShowAll(String count) {
    return 'Mostrar tudo ($count)';
  }

  @override
  String get timelineShowLess => 'Mostrar menos';

  @override
  String get timelineKindBorn => 'Nascimento';

  @override
  String get timelineKindDied => 'Falecimento';

  @override
  String get timelineKindWhelped => 'Ninhada';

  @override
  String get timelineKindVaccination => 'Vacina';

  @override
  String get timelineKindHealthTest => 'Teste de saúde';

  @override
  String get timelineKindVisit => 'Visita ao veterinário';

  @override
  String get timelineKindSymptom => 'Sintoma';

  @override
  String get timelineKindWeight => 'Pesagem';

  @override
  String get timelineKindPhoto => 'Foto';

  @override
  String get timelineKindPlacement => 'Entrega';

  @override
  String daysPlural(String n) {
    return '$n dias';
  }

  @override
  String get onboardingLittersTitle =>
      'Cada ninhada, do acasalamento ao desmame';

  @override
  String get onboardingLittersBody =>
      'Registe o acasalamento e o Companion dá-lhe uma janela de parto, não um palpite. Depois cada cachorro, sexo, cor e peso à nascença.';

  @override
  String get onboardingPedigreeTitle => 'O pedigree numa página';

  @override
  String get onboardingPedigreeBody =>
      'Pai, mãe e avós desenhados em árvore, impressos ao lado do historial de saúde. Chega para um comprador, sem pagar a um registo.';

  @override
  String get onboardingBuyersTitle => 'Quem espera, quem já pagou';

  @override
  String get onboardingBuyersBody =>
      'Sinais, o cachorro que cada comprador escolheu, o dia em que foi para casa e o contrato assinado arquivado com ele.';

  @override
  String get onboardingYoursTitle => 'O servidor de mais ninguém';

  @override
  String get onboardingYoursBody =>
      'Sem conta, sem publicidade, sem rastreio. Funciona num barracão sem rede, e os seus dados só saem do telefone quando exporta.';

  @override
  String get onboardingSupportTitle => 'Feito por uma pessoa';

  @override
  String get onboardingSupportBody =>
      'O Companion é construído por um único programador, não por uma empresa. Sem publicidade e sem investidores. Se conquistar o seu lugar no seu canil, comprá-lo é o que mantém as atualizações.';

  @override
  String get upgradeTitle => 'Companion Pro';

  @override
  String get upgradeIntro =>
      'O registo fica gratuito para sempre. O Pro é a parte que mostras aos outros: fotos sem limite, a árvore genealógica, o contrato de venda, o PDF com o teu cabeçalho e cópias sem contagem.';

  @override
  String get upgradeProTitle => 'Pro';

  @override
  String get upgradeProBody => 'Um canil.';

  @override
  String get upgradeStudioTitle => 'Studio';

  @override
  String get upgradeStudioBody => 'Mais de um canil, as mesmas funções.';

  @override
  String get upgradeMonthly => 'Mensal';

  @override
  String get upgradeYearly => 'Anual';

  @override
  String get upgradeYearlyNote => 'Dois meses grátis';

  @override
  String get upgradePriceLoading => 'A pedir o preço à loja...';

  @override
  String get upgradeSubscribe => 'Subscrever';

  @override
  String get upgradeRestore => 'Restaurar uma compra';

  @override
  String get upgradeRestored => 'A tua compra voltou.';

  @override
  String get upgradeNothingToRestore =>
      'Nenhuma compra encontrada nesta conta.';

  @override
  String get upgradeStoreUnreachable =>
      'Não foi possível contactar a loja. Tenta novamente quando tiveres rede.';

  @override
  String get upgradeThankYou => 'Obrigado. Está tudo desbloqueado.';

  @override
  String get upgradeFailed => 'A loja não concluiu. Nada foi cobrado.';

  @override
  String get upgradeLater => 'Agora não';

  @override
  String upgradeTrialDays(int days) {
    return 'Restam $days dias de tudo';
  }

  @override
  String get upgradeTrialOver => 'O período de teste terminou';

  @override
  String get settingsProTitle => 'Companion Pro';

  @override
  String get settingsProOwned => 'Ativo neste telefone';

  @override
  String get settingsProFree => 'Ver o que o Pro acrescenta';

  @override
  String proGateTitle(String feature) {
    return '$feature faz parte do Pro';
  }

  @override
  String get proGateBody =>
      'Os teus animais, ninhadas, registos de saúde, pedigree e cópias continuam grátis. O Pro acrescenta o que o comprador vê.';

  @override
  String get proGateSee => 'Ver os planos';

  @override
  String get featurePhotos => 'Fotos sem limite';

  @override
  String get featureReports => 'Relatórios com cabeçalho';

  @override
  String get featureContracts => 'Contratos de venda';

  @override
  String get featureStats => 'As estatísticas do canil';
}
