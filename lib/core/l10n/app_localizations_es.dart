// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Companion';

  @override
  String get navAnimals => 'Animales';

  @override
  String get navLitters => 'Camadas';

  @override
  String get navBuyers => 'Compradores';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get languageName => 'Español';

  @override
  String get homeEmptyTitle => 'Aún no hay animales';

  @override
  String get homeEmptyBody =>
      'Una manada empieza por uno. Ponle nombre, y su registro empieza aquí.';

  @override
  String get homeAddAnimal => 'Añadir animal';

  @override
  String get homeBreedingStock => 'Reproductores';

  @override
  String get homeAllAnimals => 'Todos los animales';

  @override
  String get homeSearchHint =>
      'Buscar por nombre, número, chip, nota o comprador';

  @override
  String homeNoMatches(String query) {
    return 'Nada coincide con «$query»';
  }

  @override
  String homeAnimalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animales',
      one: '1 animal',
      zero: 'Ningún animal',
    );
    return '$_temp0';
  }

  @override
  String get animalName => 'Nombre';

  @override
  String get animalSpecies => 'Especie';

  @override
  String get animalBreed => 'Raza';

  @override
  String get animalSex => 'Sexo';

  @override
  String get animalBirthDate => 'Fecha de nacimiento';

  @override
  String animalBornOn(String day) {
    return 'Nacido el $day';
  }

  @override
  String get animalStatus => 'Estado';

  @override
  String get animalMicrochip => 'Número de microchip';

  @override
  String get animalMicrochipDate => 'Microchip implantado';

  @override
  String get animalLitter => 'Camada';

  @override
  String get animalNone => 'Ninguno';

  @override
  String get animalRegistrationNo => 'Número de registro';

  @override
  String get animalRegistry => 'Registro';

  @override
  String get animalColor => 'Color';

  @override
  String get animalNotes => 'Notas';

  @override
  String get animalIsBreedingStock => 'Mantener como reproductor';

  @override
  String get animalAddTitle => 'Añadir animal';

  @override
  String get animalEditTitle => 'Editar animal';

  @override
  String animalDeleteTitle(String name) {
    return '¿Eliminar a $name?';
  }

  @override
  String animalDeleteLittersNote(int litters, int puppies) {
    return 'También se eliminarán $litters de sus camadas, y los $puppies cachorros que registraron siguen en sus animales pero sin el registro de su madre.';
  }

  @override
  String get animalDeleteBody =>
      'También se eliminan sus vacunas, pruebas de salud, pesos, visitas y síntomas, junto con cualquier entrega registrada, sus fotografías y los archivos que las guardan en este teléfono, y el contrato adjunto a esa entrega. Esto no se puede deshacer.';

  @override
  String get animalNameRequired => 'El nombre es obligatorio';

  @override
  String get animalSpeciesRequired => 'Elija una especie';

  @override
  String get sexMale => 'Macho';

  @override
  String get sexFemale => 'Hembra';

  @override
  String get sexUnknown => 'Desconocido';

  @override
  String get statusActive => 'Conmigo';

  @override
  String get statusSold => 'Entregado';

  @override
  String get statusRetired => 'Retirado';

  @override
  String get statusDeceased => 'Fallecido';

  @override
  String get recordsVaccinations => 'Vacunas';

  @override
  String get recordsHealthTests => 'Pruebas de salud';

  @override
  String get recordsWeights => 'Pesos';

  @override
  String get recordsVisits => 'Visitas al veterinario';

  @override
  String get recordsSymptoms => 'Síntomas';

  @override
  String get recordsPhotos => 'Fotos';

  @override
  String get recordsPlacements => 'Entregas';

  @override
  String get recordsEmpty => 'Todavía no hay nada registrado.';

  @override
  String get detailStoryLine => 'Cada línea aquí forma parte de su historia.';

  @override
  String get detailDiedLine => 'Su registro queda como estaba.';

  @override
  String placedFarewell(String name) {
    return '$name se ha ido a un nuevo hogar. El registro se queda contigo.';
  }

  @override
  String reminderHeadsUpBody(String what, String dueDay) {
    return 'Aviso: $what vence el $dueDay';
  }

  @override
  String reminderDueBody(String what) {
    return '$what toca hoy. Dos minutos bastan';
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
  String get actionAdd => 'Añadir';

  @override
  String get actionClose => 'Cerrar';

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get actionClear => 'Borrar';

  @override
  String get actionReplace => 'Sustituir';

  @override
  String get lockTitle => 'Companion está bloqueado';

  @override
  String get lockEnterPin => 'Introduzca su PIN';

  @override
  String get lockUnlock => 'Desbloquear';

  @override
  String get lockWrongPin => 'PIN incorrecto';

  @override
  String get lockSetPinTitle => 'Cree un PIN';

  @override
  String get lockSetPinBody =>
      'Cuatro dígitos o más. Se queda en este dispositivo y no se puede recuperar, así que apúntelo.';

  @override
  String get lockConfirmPin => 'Repita el PIN';

  @override
  String get lockPinTooShort => 'Cuatro dígitos o más';

  @override
  String get lockPinMismatch => 'Los dos PIN no coinciden';

  @override
  String get lockEnable => 'Bloquear la aplicación';

  @override
  String get lockDisable => 'Desactivar el bloqueo';

  @override
  String get lockCurrentPin => 'PIN actual';

  @override
  String get lockChangeFailed =>
      'El teléfono no cambió el bloqueo de la aplicación.';

  @override
  String get lockChangePinDone => 'PIN cambiado.';

  @override
  String lockTooManyAttempts(int seconds) {
    return 'Demasiados PIN incorrectos. Inténtelo en $seconds s.';
  }

  @override
  String get settingsAppLock => 'Bloqueo de la aplicación';

  @override
  String get settingsChangePin => 'Cambiar el PIN';

  @override
  String get settingsChangePinBody =>
      'Introduzca el PIN actual y elija uno nuevo.';

  @override
  String get buyersSearchHint => 'Buscar por nombre, teléfono o correo';

  @override
  String get littersSearchHint => 'Buscar por camada, madre o padre';

  @override
  String get listNoMatches => 'Nada coincide con esta búsqueda.';

  @override
  String get settingsBiometric => 'Desbloqueo con huella';

  @override
  String get settingsBiometricBody =>
      'Ofrecer la huella de este teléfono en la pantalla de bloqueo';

  @override
  String get settingsBiometricUnavailable =>
      'No hay ninguna huella registrada en este teléfono';

  @override
  String get unlockWithBiometric => 'Desbloquear con huella';

  @override
  String get unlockWithBiometricReason => 'Desbloquear Companion';

  @override
  String get biometricNotStored => 'El teléfono no pudo guardar esta elección.';

  @override
  String get financeReportButton => 'Informe financiero anual';

  @override
  String get financeReportDialogTitle => '¿Qué año?';

  @override
  String get financeReportNoData =>
      'Aún no hay entregas con precio ni gastos veterinarios registrados.';

  @override
  String financePdfTitle(int year) {
    return 'Finanzas $year';
  }

  @override
  String get financeCurrency => 'Moneda';

  @override
  String get financeIncome => 'Ingresos';

  @override
  String get financeExpenses => 'Gastos';

  @override
  String get financeNet => 'Neto';

  @override
  String financeCount(int count) {
    return '$count apuntes';
  }

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get calendarPreviousMonth => 'Mes anterior';

  @override
  String get calendarNextMonth => 'Mes siguiente';

  @override
  String get calendarNoEvents => 'Nada este día.';

  @override
  String get calendarDoseDue => 'Vacuna pendiente';

  @override
  String get calendarDoseGiven => 'Vacuna dada';

  @override
  String get calendarMating => 'Monta';

  @override
  String get calendarExpectedWhelping => 'Parto esperado';

  @override
  String get calendarWhelping => 'Parto';

  @override
  String get calendarWeaning => 'Destete';

  @override
  String get calendarTestExpiry => 'Prueba caduca';

  @override
  String get calendarVisit => 'Visita al veterinario';

  @override
  String get backupBannerNever =>
      'Aún no ha salido ninguna copia de este teléfono';

  @override
  String backupBannerStale(int days) {
    return 'Han pasado $days días desde su última copia';
  }

  @override
  String get visitLocation => 'Ubicación';

  @override
  String get visitOpenInMaps => 'Abrir en Mapas';

  @override
  String get visitMapsFailed => 'Ninguna aplicación de mapas respondió.';

  @override
  String get herdFilterBreeding => 'Solo cría';

  @override
  String get herdFilterAll => 'Todos';

  @override
  String get herdSpeciesDogs => 'Perros';

  @override
  String get herdSpeciesCats => 'Gatos';

  @override
  String get herdFilterAnyStatus => 'Cualquier estado';

  @override
  String get herdSortTitle => 'Ordenar y estado';

  @override
  String get herdSortLedger => 'Orden del registro';

  @override
  String get herdSortName => 'Nombre';

  @override
  String get herdSortYoungest => 'Los más jóvenes primero';

  @override
  String get herdSortOldest => 'Los mayores primero';

  @override
  String get herdSortNewest => 'Añadidos recientemente';

  @override
  String get herdNoFilterMatches => 'Ningún animal coincide con estos filtros.';

  @override
  String get herdClearFilters => 'Borrar filtros';

  @override
  String get settingsTheme => 'Apariencia';

  @override
  String get settingsThemeSystem => 'Predeterminado del sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get themeNotStored => 'El teléfono no pudo guardar esta apariencia.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Idioma del sistema';

  @override
  String get languageNotStored => 'El teléfono no guardó este idioma.';

  @override
  String get startupFailedTitle =>
      'Companion no pudo abrir el libro de cría en este teléfono.';

  @override
  String get startupFailedBody =>
      'Sus registros siguen en el archivo. Cierre la aplicación y ábrala de nuevo.';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsTrial => 'Prueba gratuita';

  @override
  String settingsTrialRemaining(String days) {
    return 'Quedan $days días';
  }

  @override
  String get settingsTrialOver => 'La prueba ha terminado';

  @override
  String get settingsBuildTag => 'Versión';

  @override
  String get settingsOfflineNote =>
      'Todo se guarda en este dispositivo. Sin cuenta, sin servidor, sin seguimiento.';

  @override
  String get settingsExport => 'Exportar registros';

  @override
  String get settingsExportBody =>
      'Un archivo ZIP con todos los registros y fotos de este teléfono';

  @override
  String get settingsImport => 'Restaurar desde un paquete';

  @override
  String get settingsImportBody => 'Volver a leer un paquete en este teléfono';

  @override
  String settingsLastBackup(String day) {
    return 'Última copia: $day';
  }

  @override
  String get settingsNeverBackedUp =>
      'Ninguna copia ha salido aún de este teléfono';

  @override
  String get settingsCsv => 'Hoja de cálculo (CSV)';

  @override
  String get settingsCsvBody =>
      'Para su contable, un formulario de registro o un copropietario. Se abre en Excel, Numbers o Hojas de cálculo de Google.';

  @override
  String get settingsCsvHerd => 'Animales';

  @override
  String get settingsCsvLitters => 'Camadas';

  @override
  String get settingsCsvVaccinations => 'Vacunas';

  @override
  String get settingsCsvPlacements => 'Entregas';

  @override
  String csvShared(String file) {
    return '$file está listo para enviar';
  }

  @override
  String get csvShareFailed => 'La hoja no se pudo escribir en este teléfono';

  @override
  String get csvEmpty => 'Todavía no hay nada que exportar en este teléfono';

  @override
  String get csvColAnimal => 'Animal';

  @override
  String get csvColCountry => 'País';

  @override
  String get csvColPuppies => 'Cachorros';

  @override
  String get csvColBreedingStock => 'Reproductor';

  @override
  String get csvColYes => 'sí';

  @override
  String get csvColNo => 'no';

  @override
  String packShared(String file) {
    return '$file está listo para enviar';
  }

  @override
  String get packShareFailed =>
      'El paquete no se pudo escribir en este teléfono';

  @override
  String get packReadFailed => 'Ese archivo no se pudo abrir';

  @override
  String get packNotAPack =>
      'Ese archivo no es un paquete de Companion, o está dañado';

  @override
  String get packFromTheFuture =>
      'Ese paquete viene de una versión de Companion más reciente que esta';

  @override
  String packIncomplete(String table) {
    return 'A ese paquete le falta parte del libro: $table';
  }

  @override
  String packUnknownTable(String table) {
    return 'Ese paquete contiene una tabla que esta Companion no conoce: $table';
  }

  @override
  String packBadValue(String detail) {
    return 'Ese paquete contiene un valor que esta Companion no puede leer: $detail';
  }

  @override
  String get packRestoreTitle => '¿Sustituir todo lo que hay en este teléfono?';

  @override
  String packRestoreBody(int animals, int rows, String day) {
    return 'Del $day. Animales: $animals. Registros: $rows. La restauración sustituye todo lo que hay ahora en este teléfono.';
  }

  @override
  String packRestored(int rows) {
    return 'Registros restaurados: $rows';
  }

  @override
  String get packRestoreFailed =>
      'El paquete no se pudo restaurar. Nada cambió en este teléfono.';

  @override
  String get litterAdd => 'Nueva camada';

  @override
  String get litterEditTitle => 'Editar camada';

  @override
  String get litterAddPuppies => 'Añadir cachorros';

  @override
  String get litterHowMany => '¿Cuántos?';

  @override
  String get litterAddTitle => 'Registrar una camada';

  @override
  String get litterEmptyTitle => 'Aún no hay camadas';

  @override
  String get litterEmptyBody =>
      'Registre un apareamiento para seguir la gestación y registrar los cachorros en un solo paso.';

  @override
  String get litterName => 'Nombre de la camada';

  @override
  String get litterNameRequired => 'El nombre de la camada es obligatorio';

  @override
  String get litterDam => 'Madre';

  @override
  String get litterDamRequired => 'Elija la madre';

  @override
  String get litterDamMissing => 'Madre eliminada';

  @override
  String get litterSire => 'Padre';

  @override
  String get litterSireUnknown => 'Padre desconocido';

  @override
  String get litterNoDams => 'Marque primero una hembra como reproductora';

  @override
  String get litterMatingDate => 'Fecha del apareamiento';

  @override
  String get litterWhelpingDate => 'Fecha del parto';

  @override
  String get litterWeaningDate => 'Fecha del destete';

  @override
  String get litterWhelpingBeforeMating =>
      'La fecha del parto es anterior a la del apareamiento.';

  @override
  String get litterWeaningBeforeWhelping =>
      'La fecha del destete es anterior a la del parto.';

  @override
  String litterExpected(String date) {
    return 'Parto previsto: $date';
  }

  @override
  String get statsTitle => 'La crianza en cifras';

  @override
  String get settingsStats => 'La crianza en cifras';

  @override
  String get statsHerdGroup => 'Quién está aquí';

  @override
  String get statsBreedingGroup => 'Camadas y cachorros';

  @override
  String get statsMoneyGroup => 'Entregas';

  @override
  String get statsAtHome => 'Animales en casa';

  @override
  String get statsBreedingStock => 'Reproductores';

  @override
  String get statsFemales => 'Hembras en casa';

  @override
  String get statsMales => 'Machos en casa';

  @override
  String get statsEverRecorded => 'Todos los registrados';

  @override
  String get statsWhelpings => 'Camadas en el registro';

  @override
  String get statsPuppies => 'Cachorros de tus camadas';

  @override
  String statsPuppiesThisYear(String year) {
    return 'Cachorros nacidos en $year';
  }

  @override
  String get statsPlacements => 'Entregas';

  @override
  String get statsUnnamedCurrency => 'Sin moneda indicada';

  @override
  String statsHandoverCount(String count) {
    return '$count de ellas pagadas';
  }

  @override
  String get statsNoRevenue => 'Ningún precio registrado';

  @override
  String get statsFooter =>
      'Contado a partir de tu propio registro, en este teléfono. Nada de esto sale de él.';

  @override
  String get birthdayTitle => 'Próximamente';

  @override
  String get birthdayToday => 'hoy';

  @override
  String birthdayIn(String days) {
    return 'en $days';
  }

  @override
  String birthdayTurning(String name, String years) {
    return '$name cumple $years';
  }

  @override
  String get heatCardTitle => 'Próximo celo';

  @override
  String heatCardWindow(String earliest, String latest) {
    return 'Entre el $earliest y el $latest';
  }

  @override
  String heatCardSteady(String count) {
    return 'Según $count ciclos de su propio registro.';
  }

  @override
  String get heatCardThin =>
      'Solo hay un ciclo registrado, así que la ventana es amplia. Registra otro apareamiento y se estrecha.';

  @override
  String heatCardWhelping(String day) {
    return 'Un apareamiento en esta ventana pariría hacia el $day.';
  }

  @override
  String get bulkVaccineTitle => 'Vacunar juntos';

  @override
  String bulkVaccineCount(String count) {
    return '$count animales reciben la misma dosis';
  }

  @override
  String get bulkVaccineAction => 'Vacunar la camada';

  @override
  String bulkVaccineDone(String count) {
    return 'Registrado para $count animales';
  }

  @override
  String get pedigreeTitle => 'Pedigrí';

  @override
  String litterPuppyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cachorros',
      one: '1 cachorro',
      zero: 'Ningún cachorro registrado',
    );
    return '$_temp0';
  }

  @override
  String get litterPuppiesToRegister => 'Cachorros nacidos';

  @override
  String get litterPuppiesHint =>
      'Cada cachorro se añade a sus animales y lleva el nombre de la camada';

  @override
  String get litterNoPuppies =>
      'Todavía no hay cachorros registrados para esta camada.';

  @override
  String get litterGone => 'Esta camada fue eliminada.';

  @override
  String litterDeleteTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get litterDeleteBody =>
      'Los cachorros siguen en sus animales; solo se elimina el registro del apareamiento. Esto no se puede deshacer.';

  @override
  String get animalGone => 'Este animal fue eliminado.';

  @override
  String get animalDeathDate => 'Falleció el';

  @override
  String get animalDam => 'Madre';

  @override
  String get animalSire => 'Padre';

  @override
  String get valueUnknown => 'Sin registrar';

  @override
  String get recordDeleteTitle => '¿Eliminar este registro?';

  @override
  String get recordSaveFailed =>
      'Esto no se pudo guardar. No se escribió nada.';

  @override
  String get recordDeleteFailed =>
      'Esto no se pudo eliminar. El registro sigue ahí.';

  @override
  String get recordDateBeforeBirth =>
      'Esta fecha es anterior al nacimiento de este animal.';

  @override
  String get vaccinationAdd => 'Añadir vacuna';

  @override
  String get vaccinationAddTitle => 'Registrar una vacuna';

  @override
  String get vaccinationEditTitle => 'Editar vacuna';

  @override
  String get vaccinationName => 'Vacuna';

  @override
  String get vaccinationNameRequired => 'El nombre de la vacuna es obligatorio';

  @override
  String get vaccinationGiven => 'Administrada';

  @override
  String get vaccinationNextDue => 'Próxima dosis';

  @override
  String get vaccinationNextDueHint =>
      'Una dosis cuya fecha ha pasado se marca como atrasada.';

  @override
  String get doseDueBeforeAdministered =>
      'La próxima dosis toca antes de esta.';

  @override
  String get vaccinationOverdue => 'Atrasada';

  @override
  String get vaccinationManufacturer => 'Fabricante';

  @override
  String get vaccinationBatch => 'Número de lote';

  @override
  String get vaccinationVet => 'Veterinario';

  @override
  String get vaccinationClinic => 'Clínica';

  @override
  String get vaccinationCertificate => 'Número de certificado';

  @override
  String get vaccinationDeleteBody =>
      'La dosis se elimina del historial de este animal. Esto no se puede deshacer.';

  @override
  String get weightAdd => 'Añadir peso';

  @override
  String get weightKg => 'Peso (kg)';

  @override
  String get weightColumn => 'Peso';

  @override
  String get weightRequired => 'Introduzca el peso';

  @override
  String get weightInvalid => 'Introduzca un peso como 4,2';

  @override
  String get weightMeasuredOn => 'Medido el';

  @override
  String get unitKg => 'kg';

  @override
  String get unitGrams => 'g';

  @override
  String get weightNote => 'Nota';

  @override
  String get weightDeleteBody =>
      'La pesada se elimina. Esto no se puede deshacer.';

  @override
  String get weightAppendOnlyHint =>
      'Las pesadas nunca se editan. ¿Midió mal? Bórrela y vuelva a pesar.';

  @override
  String get animalSpeciesHelper => 'perro · gato';

  @override
  String get healthTestAdd => 'Añadir prueba';

  @override
  String get healthTestAddTitle => 'Registrar una prueba de salud';

  @override
  String get healthTestEditTitle => 'Editar prueba de salud';

  @override
  String get healthTestType => 'Cribado';

  @override
  String get healthTestTypeRequired => 'Nombre el cribado';

  @override
  String get healthTestResult => 'Resultado';

  @override
  String get healthTestResultRequired => 'Introduzca el resultado';

  @override
  String get healthTestResultHelper => 'Clear · Carrier · Affected';

  @override
  String get healthTestDate => 'Probado el';

  @override
  String get healthTestValidUntil => 'Válido hasta';

  @override
  String get certificateExpiresBeforeTest =>
      'Este certificado caduca antes del día de la prueba que certifica.';

  @override
  String get healthTestBody => 'Organismo';

  @override
  String get healthTestVerifiedBy => 'Verificado por';

  @override
  String get healthTestExpired => 'Caducado';

  @override
  String get healthTestDeleteBody =>
      'El cribado se elimina del historial de este animal. Esto no se puede deshacer.';

  @override
  String get visitAdd => 'Añadir visita';

  @override
  String get visitAddTitle => 'Registrar una visita al veterinario';

  @override
  String get visitEditTitle => 'Editar visita al veterinario';

  @override
  String get visitDate => 'Fecha de la visita';

  @override
  String get visitReason => 'Motivo';

  @override
  String get visitNoReason => 'Consulta';

  @override
  String get visitOutcome => 'Resultado';

  @override
  String get visitCost => 'Coste';

  @override
  String get visitCostInvalid => 'Introduzca un importe como 250';

  @override
  String get visitCurrency => 'Moneda';

  @override
  String get visitDeleteBody =>
      'La visita se elimina del historial de este animal. Esto no se puede deshacer.';

  @override
  String get symptomAdd => 'Añadir síntoma';

  @override
  String get symptomAddTitle => 'Registrar un síntoma';

  @override
  String get symptomEditTitle => 'Editar síntoma';

  @override
  String get symptomName => 'Síntoma';

  @override
  String get symptomNameRequired => 'Escriba lo que vio';

  @override
  String get symptomSeverity => 'Gravedad';

  @override
  String get severityMild => 'Leve';

  @override
  String get severityModerate => 'Moderado';

  @override
  String get severitySevere => 'Grave';

  @override
  String get symptomObservedOn => 'Visto el';

  @override
  String get symptomState => 'Estado';

  @override
  String get symptomOngoing => 'Sigue presente';

  @override
  String get symptomResolved => 'Resuelto';

  @override
  String get symptomDeleteBody =>
      'El síntoma se elimina del historial de este animal. Esto no se puede deshacer.';

  @override
  String get photoAdd => 'Añadir foto';

  @override
  String get photoFromGallery => 'Elegir de la galería';

  @override
  String get photoFromCamera => 'Hacer una foto';

  @override
  String get photoDeleteBody =>
      'La foto se elimina del libro de este animal, y el archivo con ella. Esto no se puede deshacer.';

  @override
  String get photoMissing => 'No está en este teléfono';

  @override
  String get photoTooLarge => 'Esta foto es demasiado grande para guardarla';

  @override
  String get photoNotAnImage => 'Este archivo no es una foto';

  @override
  String get placementAdd => 'Añadir entrega';

  @override
  String get placementAddTitle => 'Registrar una entrega';

  @override
  String get placementEditTitle => 'Editar entrega';

  @override
  String get placementBuyer => 'Comprador';

  @override
  String get placementNoBuyer => 'Comprador sin registrar';

  @override
  String get placementDate => 'Entregado el';

  @override
  String get placementPrice => 'Precio';

  @override
  String get placementPriceInvalid => 'Introduzca un importe como 2500';

  @override
  String get placementCurrency => 'Moneda';

  @override
  String get placementGuarantee => 'Condiciones de garantía';

  @override
  String get contractAttach => 'Adjuntar un contrato';

  @override
  String get contractAttached => 'Contrato adjunto';

  @override
  String get contractStoredName => 'Un documento adjuntado antes';

  @override
  String get contractRemove => 'Quitar el contrato';

  @override
  String get contractOpen => 'Abrir el contrato';

  @override
  String get contractMissing => 'Ese documento no está en este teléfono';

  @override
  String get contractOpenFailed => 'No se pudo abrir el documento';

  @override
  String get contractPickFailed => 'No se pudo elegir ningún documento';

  @override
  String get contractTooLarge =>
      'Ese archivo es demasiado grande para guardarlo';

  @override
  String get placementDeleteBody =>
      'La entrega se elimina del historial de este animal. El comprador sigue en sus contactos. Esto no se puede deshacer.';

  @override
  String get buyerAdd => 'Nuevo comprador';

  @override
  String get buyerAddTitle => 'Añadir un comprador';

  @override
  String get buyerEditTitle => 'Editar comprador';

  @override
  String get buyerPhone => 'Teléfono';

  @override
  String get buyerEmail => 'Correo electrónico';

  @override
  String get buyerCountryCode => 'Código de país';

  @override
  String get buyersEmptyTitle => 'Aún no hay compradores';

  @override
  String get buyersEmptyBody =>
      'Un comprador se añade con una entrega, o aquí antes: quien le compró el año pasado todavía quiere el pedigrí.';

  @override
  String get buyersNoAnimals => 'Ningún animal registrado para este contacto';

  @override
  String buyerDeleteBody(String name) {
    return '$name se elimina de sus contactos. La entrega sigue en el historial del animal, sin comprador nombrado. Esto no se puede deshacer.';
  }

  @override
  String get pdfAction => 'Dossier PDF';

  @override
  String get pdfFailed => 'El PDF no se pudo crear';

  @override
  String get pdfTitle => 'Historial de salud y linaje';

  @override
  String get pdfLitterTitle => 'Registro de camada';

  @override
  String pdfGenerated(String day) {
    return 'Generado el $day';
  }

  @override
  String get pdfPedigree => 'Pedigrí';

  @override
  String get pdfLitters => 'Camadas de este animal';

  @override
  String get pdfPuppies => 'Cachorros';

  @override
  String get pdfPlacement => 'Entrega';

  @override
  String get pdfBuyer => 'Comprador';

  @override
  String get pdfPhone => 'Teléfono';

  @override
  String get pdfEmail => 'Correo electrónico';

  @override
  String get pdfPlacedOn => 'Entregado el';

  @override
  String get pdfPrice => 'Precio';

  @override
  String get pdfGuarantee => 'Condiciones de garantía';

  @override
  String get pdfChartAxes =>
      'Peso en kilogramos frente a la edad en meses. La tabla de arriba escribe el peso de un cachorro pequeño en gramos.';

  @override
  String get pdfDisclaimer =>
      'Generado sin conexión por Companion a partir de los registros del propio criador. No es un certificado veterinario.';

  @override
  String get triageTitle => 'Qué hacer ahora';

  @override
  String get triageActNow => 'Actúe ya';

  @override
  String get triageWatch => 'Siga observando';

  @override
  String get triageRoutineVet => 'Visita rutinaria al veterinario';

  @override
  String get triageNothing => 'Nada en este registro pide un paso siguiente';

  @override
  String get triageNotDiagnosis =>
      'Companion solo lee lo que usted escribió aquí. Esto no es un diagnóstico veterinario.';

  @override
  String triageNoDoseYoung(String days) {
    return 'Sin vacuna registrada, a los $days';
  }

  @override
  String triageDoseOverdue(String name, String days) {
    return '$name tocaba hace $days';
  }

  @override
  String triageDoseDueSoon(String name, String days) {
    return '$name toca en $days';
  }

  @override
  String triageDoseToday(String what) {
    return '$what vence hoy';
  }

  @override
  String triageWeightLossPuppy(String percent) {
    return 'Un animal joven ha perdido el $percent % de su peso desde la última pesada';
  }

  @override
  String triageWeightLoss(String percent) {
    return 'El peso ha bajado un $percent % desde la última pesada';
  }

  @override
  String triageNoGainPuppy(String days) {
    return 'Casi nada de peso ganado en $days';
  }

  @override
  String triageTestFlagged(String name) {
    return '$name no volvió limpio';
  }

  @override
  String triageTestExpired(String name, String days) {
    return 'El certificado $name caducó hace $days';
  }

  @override
  String triageWhelpingOverdue(String name, String days) {
    return '$name: el parto va $days por encima de la fecha prevista';
  }

  @override
  String triageSevereSymptom(String name) {
    return '$name se registró como grave y sigue presente';
  }

  @override
  String triageSymptomUnresolved(String name, String days) {
    return '$name se vio hace $days y sigue presente';
  }

  @override
  String get agendaTitle => 'Vacunas por concertar';

  @override
  String daysSingle(String n) {
    return '$n día';
  }

  @override
  String daysDual(String n) {
    return '$n días';
  }

  @override
  String get onboardingSlide1Title => 'Un registro por animal';

  @override
  String get onboardingSlide1Body =>
      'Un perro o un gato, su raza, su fecha de nacimiento y de dónde viene. El primero lleva menos de un minuto.';

  @override
  String get onboardingSlide2Title => 'Su salud, en orden';

  @override
  String get onboardingSlide2Body =>
      'Vacunas con su próxima fecha, pesajes, pruebas y visitas. Companion reserva el recordatorio por ti.';

  @override
  String get onboardingSlide3Title => 'Su historia viaja con él';

  @override
  String get onboardingSlide3Body =>
      'Un PDF o una hoja de cálculo para el comprador, y un único ZIP que lleva cada registro y cada foto a un teléfono nuevo.';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingStart => 'Añadir mi primer animal';

  @override
  String get settingsOnboarding => 'Ver la introducción otra vez';

  @override
  String get settingsHelp => 'Ayuda';

  @override
  String get settingsRate => 'Valorar Companion';

  @override
  String get settingsRateBody => 'Abre la tarjeta de valoración de la tienda.';

  @override
  String get settingsWhatsNew => 'Novedades';

  @override
  String get settingsPrivacy => 'Privacidad';

  @override
  String get settingsTerms => 'Condiciones de uso';

  @override
  String get settingsLicenses => 'Licencias libres';

  @override
  String get settingsShare => 'Compartir Companion';

  @override
  String get settingsShareBody => 'Un enlace y un código QR para la app';

  @override
  String get shareTitle => 'Compartir Companion';

  @override
  String get shareLinkLabel => 'Enlace de la tienda';

  @override
  String get shareCopy => 'Copiar enlace';

  @override
  String get shareCopied => 'Enlace copiado.';

  @override
  String get shareCopyFailed => 'Este teléfono no pudo copiar el enlace.';

  @override
  String get shareQrLabel => 'Código QR';

  @override
  String get shareQrBody => 'Apunta la cámara de otro teléfono a este código.';

  @override
  String get rateUnavailable =>
      'Este teléfono no puede mostrar la tarjeta de valoración ahora.';

  @override
  String get aboutTitle => 'Acerca de Companion';

  @override
  String get aboutBody =>
      'Un registro sin conexión para una pequeña crianza. Sin cuenta, sin servidor, sin rastreo — los registros viven en este teléfono y solo salen por tus manos.';

  @override
  String aboutVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get privacyTitle => 'Privacidad';

  @override
  String get privacyIntro =>
      'Companion guarda una sola cosa: lo que escribiste sobre tus animales. Esta página dice dónde está y qué puede sacarlo de este teléfono.';

  @override
  String get privacyStoredHeading => 'Qué se guarda';

  @override
  String get privacyStoredBody =>
      'Cada animal, vacuna, pesaje, prueba, visita, síntoma, entrega y contacto de comprador — y las fotos que adjuntaste — en una base de datos y una carpeta de imágenes dentro del almacenamiento privado de la aplicación. Android mantiene esa carpeta fuera del alcance de otras aplicaciones, y los archivos no están cifrados más allá de eso.';

  @override
  String get privacyBackupHeading => 'Qué sale de este teléfono';

  @override
  String get privacyBackupBody =>
      'Solo lo que exportas: un ZIP con todos los registros e imágenes, un CSV de una tabla, o un PDF de un animal. Cada uno va a donde lo envías, así que una copia lleva los nombres y teléfonos de tus compradores — trata el archivo como el papel al que sustituye. Activa el bloqueo si el teléfono viaja.';

  @override
  String get privacyCollectHeading => 'Qué se recoge sobre ti';

  @override
  String get privacyCollectBody =>
      'Nada. No hay analíticas, ni informes de fallos, ni identificador publicitario, ni ninguna llamada de red en esta aplicación.';

  @override
  String get privacyRemoveHeading => 'Cómo borrarlo';

  @override
  String get privacyRemoveBody =>
      'Desinstalar elimina la base de datos y la carpeta de imágenes. No hay copia en ningún otro sitio, así que exporta un paquete primero si los registros importan — y el PIN del bloqueo tampoco se recupera.';

  @override
  String get termsTitle => 'Condiciones de uso';

  @override
  String get termsUseHeading => 'Para qué sirve esta aplicación';

  @override
  String get termsUseBody =>
      'Llevar tus propios registros de los animales a tu cargo. Una licencia por persona; instálala en los teléfonos que uses.';

  @override
  String get termsDataHeading => 'Tus datos son tuyos';

  @override
  String get termsDataBody =>
      'No guardamos copia y no podemos restaurar nada. Las copias son tu responsabilidad, y el botón de exportar en Ajustes es todo el mecanismo.';

  @override
  String get termsAdviceHeading => 'No es consejo veterinario';

  @override
  String get termsAdviceBody =>
      'Companion repite lo que escribiste y hace aritmética con fechas y pesos. No diagnostica, y un recordatorio es una entrada de calendario, no una opinión clínica. Llama a un veterinario.';

  @override
  String get termsWarrantyHeading => 'Sin garantía';

  @override
  String get termsWarrantyBody =>
      'La aplicación se ofrece tal cual. En la medida que la ley permita, no se acepta responsabilidad por un registro perdido, un recordatorio perdido o una decisión tomada sobre lo aquí escrito.';

  @override
  String get helpTitle => 'Ayuda';

  @override
  String get helpQ1 => '¿Cómo hago una copia?';

  @override
  String get helpA1 =>
      'Ajustes y luego Exportar registros. El ZIP lleva cada fila y cada foto; envíatelo y guárdalo. Restaurar lee el mismo archivo en cualquier teléfono.';

  @override
  String get helpQ2 => 'He olvidado mi PIN';

  @override
  String get helpA2 =>
      'No se puede recuperar, porque solo se guarda un hash. Desinstalar borra el bloqueo y con él el registro, así que si tienes un paquete reciente, restáuralo después.';

  @override
  String get helpQ3 => 'He perdido el teléfono';

  @override
  String get helpA3 =>
      'Nada está en un servidor, así que nada puede volver. Un paquete exportado antes restaura el registro en un teléfono nuevo; uno que nunca exportaste está perdido.';

  @override
  String get helpQ4 => '¿De dónde salen los recordatorios?';

  @override
  String get helpA4 =>
      'De las próximas fechas que escribiste. Companion pone una alarma un mes antes y otra la mañana misma; si las notificaciones están apagadas, las fechas siguen en la agenda de la manada.';

  @override
  String get helpQ5 => '¿Por qué una foto dice que no está en este teléfono?';

  @override
  String get helpA5 =>
      'La fila sobrevivió y el archivo no — normalmente tras restaurar un paquete sin fotos. Añadir la foto otra vez lo arregla.';

  @override
  String get helpQ6 => '¿Puedo entregar el registro del animal?';

  @override
  String get helpA6 =>
      'Sí. Abre el animal y exporta su PDF: un documento fijo que el comprador conserva sin esta aplicación. La entrega en sí se registra en la misma página.';

  @override
  String get helpQ7 => '¿Qué idiomas hay?';

  @override
  String get helpA7 =>
      'Inglés, árabe, francés, alemán, español, italiano, portugués y neerlandés. Ajustes y luego Idioma — el cambio se aplica al instante.';

  @override
  String get helpQ8 => 'Algo va mal con la aplicación';

  @override
  String get helpA8 =>
      'Escríbenos y cuéntanos qué estabas haciendo cuando pasó. La versión está en la página Acerca de.';

  @override
  String get helpContactHeading => 'Escríbenos';

  @override
  String get whatsNewTitle => 'Novedades';

  @override
  String get whatsNew1 =>
      'Fotos en las tarjetas de la manada, y un diseño más cálido y amplio en todo.';

  @override
  String get whatsNew2 =>
      'Un recordatorio pulsado abre el animal al que se refiere.';

  @override
  String get whatsNew3 =>
      'La exportación a hoja de cálculo habla el idioma que estás leyendo.';

  @override
  String get whatsNew4 =>
      'Cinco idiomas más: alemán, español, italiano, portugués y neerlandés.';

  @override
  String get whatsNew5 =>
      'Páginas de privacidad, condiciones y ayuda, y una fila de valoración en Ajustes.';

  @override
  String get whatsNew6 =>
      'Una sola lista por animal: cada vacuna, pesaje, visita y entrega por fecha.';

  @override
  String get timelineTitle => 'Qué ha pasado';

  @override
  String get timelineEmpty => 'Aún no hay nada con fecha.';

  @override
  String timelineShowAll(String count) {
    return 'Mostrar los $count';
  }

  @override
  String get timelineShowLess => 'Mostrar menos';

  @override
  String get timelineKindBorn => 'Nacimiento';

  @override
  String get timelineKindDied => 'Fallecimiento';

  @override
  String get timelineKindWhelped => 'Camada';

  @override
  String get timelineKindVaccination => 'Vacuna';

  @override
  String get timelineKindHealthTest => 'Prueba de salud';

  @override
  String get timelineKindVisit => 'Visita al veterinario';

  @override
  String get timelineKindSymptom => 'Síntoma';

  @override
  String get timelineKindWeight => 'Pesaje';

  @override
  String get timelineKindPhoto => 'Foto';

  @override
  String get timelineKindPlacement => 'Entrega';

  @override
  String daysPlural(String n) {
    return '$n días';
  }

  @override
  String get onboardingLittersTitle =>
      'Cada camada, del apareamiento al destete';

  @override
  String get onboardingLittersBody =>
      'Anota la monta y Companion te da una ventana de parto, no una adivinanza. Después cada cachorro, su sexo, su color y su peso al nacer.';

  @override
  String get onboardingPedigreeTitle => 'El pedigrí en una página';

  @override
  String get onboardingPedigreeBody =>
      'Padre, madre y abuelos dibujados como árbol, impresos junto al historial de salud. Suficiente para un comprador, sin pagar a un registro.';

  @override
  String get onboardingBuyersTitle => 'Quién espera, quién ha pagado';

  @override
  String get onboardingBuyersBody =>
      'Señales, el cachorro que eligió cada comprador, el día que se fue a casa y el contrato firmado archivado con él.';

  @override
  String get onboardingYoursTitle => 'El servidor de nadie más';

  @override
  String get onboardingYoursBody =>
      'Sin cuenta, sin anuncios, sin rastreo. Funciona en un cobertizo sin cobertura, y tus datos solo salen del teléfono cuando los exportas.';

  @override
  String get onboardingSupportTitle => 'Hecho por una persona';

  @override
  String get onboardingSupportBody =>
      'Companion lo construye un solo programador, no una empresa. Sin anuncios y sin inversores. Si se gana su sitio en tu criadero, comprarlo es lo que mantiene las actualizaciones.';

  @override
  String get upgradeTitle => 'Companion Pro';

  @override
  String get upgradeIntro =>
      'El libro de cría sigue siendo gratis para siempre. Pro es la parte que enseñas a los demás: fotos sin límite, el árbol genealógico, el contrato de venta, el PDF con tu cabecera y copias de seguridad sin límite.';

  @override
  String get upgradeProTitle => 'Pro';

  @override
  String get upgradeProBody => 'Un criadero.';

  @override
  String get upgradeStudioTitle => 'Studio';

  @override
  String get upgradeStudioBody => 'Más de un criadero, las mismas funciones.';

  @override
  String get upgradeMonthly => 'Mensual';

  @override
  String get upgradeYearly => 'Anual';

  @override
  String get upgradeYearlyNote => 'Dos meses gratis';

  @override
  String get upgradePriceLoading => 'Consultando el precio en la tienda...';

  @override
  String get upgradeSubscribe => 'Suscribirse';

  @override
  String get upgradeRestore => 'Restaurar una compra';

  @override
  String get upgradeRestored => 'Tu compra ha vuelto.';

  @override
  String get upgradeNothingToRestore =>
      'No se encontró ninguna compra en esta cuenta.';

  @override
  String get upgradeStoreUnreachable =>
      'No se pudo acceder a la tienda. Inténtalo de nuevo cuando tengas conexión.';

  @override
  String get upgradeThankYou => 'Gracias. Todo está desbloqueado.';

  @override
  String get upgradeFailed =>
      'La tienda no completó la operación. No se ha cobrado nada.';

  @override
  String get upgradeLater => 'Ahora no';

  @override
  String upgradeTrialDays(int days) {
    return 'Quedan $days días de todo';
  }

  @override
  String get upgradeTrialOver => 'La prueba ha terminado';

  @override
  String get settingsProTitle => 'Companion Pro';

  @override
  String get settingsProOwned => 'Activo en este teléfono';

  @override
  String get settingsProFree => 'Ver qué añade Pro';

  @override
  String proGateTitle(String feature) {
    return '$feature forma parte de Pro';
  }

  @override
  String get proGateBody =>
      'Tus animales, camadas, historiales, pedigrí y copias de seguridad siguen gratis. Pro añade lo que ve el comprador.';

  @override
  String get proGateSee => 'Ver los planes';

  @override
  String get featurePhotos => 'Fotos sin límite';

  @override
  String get featureReports => 'Informes con cabecera';

  @override
  String get featureContracts => 'Contratos de venta';

  @override
  String get featureStats => 'Las estadísticas del criadero';
}
