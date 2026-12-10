import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/enum_labels.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/heat_cycle.dart';
import '../../core/utils/money.dart';
import '../../core/utils/weight.dart';
import '../../data/models/animal.dart';
import '../../data/models/buyer.dart';
import '../../data/models/health_test.dart';
import '../../data/models/litter.dart';
import '../../data/models/placement.dart';
import '../../data/models/photo.dart';
import '../../data/models/symptom.dart';
import '../../data/models/vaccination.dart';
import '../../data/models/vet_visit.dart';
import '../../data/models/weight_entry.dart';
import '../../services/animal_pdf.dart';
import '../../services/billing.dart';
import '../../services/pack_files.dart';
import '../../services/pdf_layout.dart';
import '../../services/photo_files.dart';
import '../../services/trial.dart';
import '../providers/app_providers.dart';
import '../providers/billing_providers.dart';
import '../providers/record_providers.dart';
import '../providers/triage_providers.dart';
import '../widgets/animal_timeline_card.dart';
import '../widgets/heat_cycle_card.dart';
import '../widgets/photo_thumb.dart';
import '../widgets/placement_dialog.dart';
import '../widgets/pro_gate.dart';
import '../widgets/record_refusal.dart';
import '../widgets/symptom_dialog.dart';
import '../widgets/triage_card.dart';

/// One animal's whole ledger: identity, parentage, doses and weigh-ins.
class AnimalDetailScreen extends ConsumerWidget {
  const AnimalDetailScreen({super.key, required this.animalId});

  final String animalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final animalsAsync = ref.watch(animalsProvider);
    final animals = animalsAsync.value ?? const <Animal>[];
    final litters = ref.watch(littersProvider).value ?? const <Litter>[];
    final matches = animals.where((a) => a.id == animalId);
    final animal = matches.isEmpty ? null : matches.first;

    return Scaffold(
      appBar: AppBar(
        title: Text(animal?.name ?? l10n.animalGone),
        actions: <Widget>[
          if (animal != null)
            IconButton(
              tooltip: l10n.pdfAction,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => _sharePdfPack(context, ref, animal),
            ),
          if (animal != null)
            IconButton(
              tooltip: l10n.actionEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(AppPaths.editAnimal(animal.id)),
            ),
        ],
      ),
      body: animalsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: FilledButton(
            onPressed: () => ref.read(animalsProvider.notifier).refresh(),
            child: Text(l10n.actionRetry),
          ),
        ),
        data: (_) {
          if (animal == null) {
            return Center(child: Text(l10n.animalGone));
          }
          return ListView(
            // The last section of a ledger sat under the phone's three-button
            // bar with no scroll left to free it, so the list keeps its own
            // clearance for that bar whatever section happens to be last.
            padding: EdgeInsets.fromLTRB(
              8,
              8,
              8,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: <Widget>[
              _IdentityCard(animal: animal, animals: animals, litters: litters),
              // Above the records, because it is the one part of this page that
              // answers a question rather than showing what was typed.
              ref
                  .watch(triageForAnimalProvider(animal.id))
                  .when(
                    loading: () => const _SectionLoading(),
                    error: (error, stack) => _SectionError(
                      onRetry: () =>
                          ref.invalidate(triageForAnimalProvider(animal.id)),
                    ),
                    data: (findings) => TriageCard(findings: findings),
                  ),
              // Above the records and below the triage card, because it is a
              // planning aid rather than a warning: the windows a breeder acts
              // on before anything is wrong. A dam with fewer than two matings
              // on file gets nothing at all, and `forecastHeat` decides that.
              _HeatSection(animal: animal, litters: litters),
              // Above the records and below the heat card: the one card on this
              // page that answers *when*, so it sits where the eye arrives
              // before the six sections that answer *what*. It cannot fail on
              // its own — every list it reads is one the sections below read —
              // so an error here is drawn as empty rather than as a retry the
              // breeder would press to no effect.
              ref
                  .watch(animalTimelineProvider(animal.id))
                  .when(
                    loading: () => const _SectionLoading(),
                    error: (error, stack) => const SizedBox.shrink(),
                    data: (events) => AnimalTimelineCard(events: events),
                  ),
              _RecordSection(
                title: l10n.recordsSymptoms,
                addLabel: l10n.symptomAdd,
                onAdd: () => showSymptomDialog(context, animalId: animal.id),
                body: ref
                    .watch(symptomsForAnimalProvider(animal.id))
                    .when(
                      loading: () => const _SectionLoading(),
                      error: (error, stack) => _SectionError(
                        onRetry: () => ref.invalidate(
                          symptomsForAnimalProvider(animal.id),
                        ),
                      ),
                      data: (records) => records.isEmpty
                          ? _SectionEmpty(text: l10n.recordsEmpty)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final record in records)
                                  _SymptomTile(symptom: record),
                              ],
                            ),
                    ),
              ),
              _RecordSection(
                title: l10n.recordsVaccinations,
                addLabel: l10n.vaccinationAdd,
                onAdd: () => context.push(AppPaths.newVaccination(animal.id)),
                body: ref
                    .watch(vaccinationsForAnimalProvider(animal.id))
                    .when(
                      loading: () => const _SectionLoading(),
                      error: (error, stack) => _SectionError(
                        onRetry: () => ref.invalidate(
                          vaccinationsForAnimalProvider(animal.id),
                        ),
                      ),
                      data: (doses) => doses.isEmpty
                          ? _SectionEmpty(text: l10n.recordsEmpty)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final dose in doses)
                                  _VaccinationTile(
                                    dose: dose,
                                    nowMs: DateTime.now()
                                        .toUtc()
                                        .millisecondsSinceEpoch,
                                  ),
                              ],
                            ),
                    ),
              ),
              _RecordSection(
                title: l10n.recordsHealthTests,
                addLabel: l10n.healthTestAdd,
                onAdd: () => context.push(AppPaths.newHealthTest(animal.id)),
                body: ref
                    .watch(healthTestsForAnimalProvider(animal.id))
                    .when(
                      loading: () => const _SectionLoading(),
                      error: (error, stack) => _SectionError(
                        onRetry: () => ref.invalidate(
                          healthTestsForAnimalProvider(animal.id),
                        ),
                      ),
                      data: (tests) => tests.isEmpty
                          ? _SectionEmpty(text: l10n.recordsEmpty)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final test in tests)
                                  _HealthTestTile(
                                    test: test,
                                    nowMs: DateTime.now()
                                        .toUtc()
                                        .millisecondsSinceEpoch,
                                  ),
                              ],
                            ),
                    ),
              ),
              _RecordSection(
                title: l10n.recordsVisits,
                addLabel: l10n.visitAdd,
                onAdd: () => context.push(AppPaths.newVisit(animal.id)),
                body: ref
                    .watch(visitsForAnimalProvider(animal.id))
                    .when(
                      loading: () => const _SectionLoading(),
                      error: (error, stack) => _SectionError(
                        onRetry: () =>
                            ref.invalidate(visitsForAnimalProvider(animal.id)),
                      ),
                      data: (visits) => visits.isEmpty
                          ? _SectionEmpty(text: l10n.recordsEmpty)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final visit in visits)
                                  _VisitTile(visit: visit),
                              ],
                            ),
                    ),
              ),
              _RecordSection(
                title: l10n.recordsWeights,
                addLabel: l10n.weightAdd,
                onAdd: () => context.push(AppPaths.newWeight(animal.id)),
                body: ref
                    .watch(weightsForAnimalProvider(animal.id))
                    .when(
                      loading: () => const _SectionLoading(),
                      error: (error, stack) => _SectionError(
                        onRetry: () =>
                            ref.invalidate(weightsForAnimalProvider(animal.id)),
                      ),
                      data: (entries) => entries.isEmpty
                          ? _SectionEmpty(text: l10n.recordsEmpty)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                if (entries.length > 1)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      8,
                                      4,
                                      8,
                                      8,
                                    ),
                                    child: _WeightSparkline(entries: entries),
                                  ),
                                for (final entry in entries.reversed)
                                  _WeightTile(entry: entry),
                              ],
                            ),
                    ),
              ),
              _PhotoSection(
                animalId: animal.id,
                // Watched here for the reason `placements` is: a section this far
                // down the ledger is not built until it is scrolled to, and a
                // query started in that frame has no time left to answer in.
                photos: ref.watch(photosForAnimalProvider(animal.id)),
                onRetry: () =>
                    ref.invalidate(photosForAnimalProvider(animal.id)),
              ),
              _PlacementSection(
                animalId: animal.id,
                placements: ref.watch(placementsForAnimalProvider(animal.id)),
                buyers: ref.watch(buyersProvider),
                onRetry: () {
                  ref.invalidate(placementsForAnimalProvider(animal.id));
                  ref.invalidate(buyersProvider);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The heat card, or nothing at all when the record cannot support one.
///
/// A separate widget rather than an `if` in the page body so the silence is one
/// decision in one place: `forecastHeat` returns null for a male, a dam with no
/// matings, and a dam with one — and this widget is the only caller that turns
/// that null into "do not draw".
class _HeatSection extends StatelessWidget {
  const _HeatSection({required this.animal, required this.litters});

  final Animal animal;
  final List<Litter> litters;

  @override
  Widget build(BuildContext context) {
    final forecast = forecastHeat(litters, animal);
    if (forecast == null) return const SizedBox.shrink();
    return HeatCycleCard(forecast: forecast, species: animal.species);
  }
}

/// Writes this animal's buyer pack and hands it to the share sheet.
///
/// The font is read on each tap instead of at startup: it is 431 KB, this app has
/// to open fast on a five-year-old phone, and a breeder makes a handful of these
/// documents. A failure leaves the ledger on screen with one line about it — no
/// dialog, because nothing in a PDF is worth interrupting a person for.
Future<void> _sharePdfPack(
  BuildContext context,
  WidgetRef ref,
  Animal animal,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);

  // Asked before the PDF is built rather than after: a page a breeder waited for
  // and then cannot send is worse than a sheet that explains itself in one line.
  if (!await ensurePro(context, ref, ProFeature.reports)) return;

  try {
    final baseFont = await rootBundle.load(pdfFontAsset);
    final bytes = await animalPackPdf(
      ref.read(daosProvider),
      animalId: animal.id,
      l10n: l10n,
      baseFont: baseFont,
    );
    final name = await ref
        .read(packFilesProvider)
        .shareBytes(pdfFileName(animal.name, DateTime.now()), bytes);
    messenger.showSnackBar(SnackBar(content: Text(l10n.packShared(name))));
  } catch (error) {
    debugPrint('PDF pack failed: $error');
    messenger.showSnackBar(SnackBar(content: Text(l10n.pdfFailed)));
  }
}

/// Name, lineage and the paperwork a buyer asks to see.
///
/// It opens with the animal's own photograph and the facts a buyer reads first —
/// species, breed, sex, the day she was born, and whether she is still here — and
/// then lists the paperwork underneath as label/value rows. Before, this was one
/// wall of `Label: value` lines with a chip on top, which on a phone is a form
/// nobody reads; the photograph is what makes it a page about an animal.
class _IdentityCard extends ConsumerWidget {
  const _IdentityCard({
    required this.animal,
    required this.animals,
    required this.litters,
  });

  final Animal animal;
  final List<Animal> animals;
  final List<Litter> litters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final litterMatches = litters.where((l) => l.id == animal.litterId);
    final litter = litterMatches.isEmpty ? null : litterMatches.first;

    // The last picture taken is the one on the card, and the strip below keeps
    // the growth order it always had.
    final photos = ref.watch(photosForAnimalProvider(animal.id)).value;
    final cover = photos == null || photos.isEmpty ? null : photos.last;

    final headline = <String>[
      speciesLabel(animal.species),
      if (animal.breed != null && animal.breed!.isNotEmpty) animal.breed!,
      sexLabel(l10n, animal.sex),
      if (animal.birthDate != null)
        l10n.animalBornOn(formatDay(context, animal.birthDate)),
    ];

    final rows = <(String, String)>[
      if (animal.color != null && animal.color!.isNotEmpty)
        (l10n.animalColor, animal.color!),
      if (animal.microchipId != null && animal.microchipId!.isNotEmpty)
        (l10n.animalMicrochip, animal.microchipId!),
      if (animal.microchipDate != null)
        (l10n.animalMicrochipDate, formatDay(context, animal.microchipDate)),
      if (animal.registrationNo != null && animal.registrationNo!.isNotEmpty)
        (l10n.animalRegistrationNo, animal.registrationNo!),
      if (animal.registry != null && animal.registry!.isNotEmpty)
        (l10n.animalRegistry, animal.registry!),
      // Plain "Dam"/"Sire" rather than the form's "Dam (mother)": on a card the
      // label sits in a column of labels and the parenthetical is noise.
      (
        l10n.animalDam,
        animalById(animals, animal.damId)?.name ?? l10n.valueUnknown,
      ),
      (
        l10n.animalSire,
        animalById(animals, animal.sireId)?.name ?? l10n.valueUnknown,
      ),
      if (litter != null) (l10n.animalLitter, litter.name),
      if (animal.deathDate != null)
        (l10n.animalDeathDate, formatDay(context, animal.deathDate)),
    ];

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _DetailPhoto(animal: animal, cover: cover),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (animal.isBreedingStock ||
                    animal.status != AnimalStatus.active)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        if (animal.isBreedingStock)
                          Chip(
                            label: Text(l10n.homeBreedingStock),
                            backgroundColor:
                                theme.colorScheme.tertiaryContainer,
                            side: BorderSide.none,
                            labelStyle: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onTertiaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if (animal.status != AnimalStatus.active)
                          Chip(
                            label: Text(statusLabel(l10n, animal.status)),
                            side: BorderSide.none,
                            labelStyle: theme.textTheme.labelMedium,
                          ),
                      ],
                    ),
                  ),
                Text(
                  headline.join(' · '),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (rows.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  for (final row in rows)
                    _FactRow(label: row.$1, value: row.$2),
                ],
                if (animal.notes != null &&
                    animal.notes!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    animal.notes!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
                // One quiet line at the foot of the page, and the only warmth on
                // it. Two different sentences because the animal who has died
                // does not want a sentence about her ongoing story — and an app
                // that keeps saying it anyway is an app that has not read its own
                // ledger. Placed after the notes so it reads as a closing line
                // rather than as a caption on the photograph.
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    animal.deathDate != null
                        ? l10n.detailDiedLine
                        : l10n.detailStoryLine,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.85,
                      ),
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The animal's photograph at the top of her own page, or her letter on paper.
class _DetailPhoto extends StatelessWidget {
  const _DetailPhoto({required this.animal, required this.cover});

  final Animal animal;
  final Photo? cover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ground = switch (animal.sex) {
      Sex.male => scheme.primaryContainer,
      Sex.female => scheme.tertiaryContainer,
      Sex.unknown => scheme.surfaceContainerHigh,
    };
    final initial = animal.name.isEmpty
        ? '?'
        : animal.name.characters.first.toUpperCase();

    final fallback = ColoredBox(
      color: ground,
      child: Center(
        child: Text(
          initial,
          style: theme.textTheme.displayLarge?.copyWith(
            color: scheme.onSurface.withValues(alpha: 0.22),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );

    return AspectRatio(
      aspectRatio: 3 / 2,
      child: cover == null
          ? fallback
          : PhotoImage(
              photo: cover!,
              width: double.infinity,
              height: double.infinity,
              radius: 0,
              missing: fallback,
            ),
    );
  }
}

/// One label and its value, on one line: label quiet, value plain.
///
/// Two columns rather than `Label: value` in one string, because the colon form
/// forces every label to the same length by eye and drifts the values around on
/// a phone where they wrap.
class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 116,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// A titled card with one "add" action: the shape every record section takes.
class _RecordSection extends StatelessWidget {
  const _RecordSection({
    required this.title,
    required this.addLabel,
    required this.onAdd,
    required this.body,
  });

  final String title;
  final String addLabel;
  final VoidCallback onAdd;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: Text(addLabel),
                ),
              ],
            ),
          ),
          body,
        ],
      ),
    );
  }
}

/// A sign the breeder saw. Tapping it opens the same dialog, because `ongoing`
/// is what the rules read: the row that keeps the card alarming has to be the
/// row that can say it has passed.
class _SymptomTile extends StatelessWidget {
  const _SymptomTile({required this.symptom});

  final Symptom symptom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      onTap: () => showSymptomDialog(
        context,
        animalId: symptom.animalId,
        existing: symptom,
      ),
      title: Text(symptom.label),
      subtitle: Text(
        <String>[
          severityLabel(l10n, symptom.severity),
          symptom.ongoing ? l10n.symptomOngoing : l10n.symptomResolved,
          formatDay(context, symptom.observedAt),
          if (symptom.note != null && symptom.note!.isNotEmpty) symptom.note!,
        ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

class _VaccinationTile extends StatelessWidget {
  const _VaccinationTile({required this.dose, required this.nowMs});

  final Vaccination dose;
  final int nowMs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final overdue = dose.isOverdue(nowMs);

    return ListTile(
      onTap: () => context.push(AppPaths.vaccination(dose.animalId, dose.id)),
      title: Text(dose.vaccineName),
      subtitle: Text(
        <String>[
          '${l10n.vaccinationGiven} ${formatDay(context, dose.dateAdministered)}',
          if (dose.nextDueDate != null)
            '${l10n.vaccinationNextDue} ${formatDay(context, dose.nextDueDate)}',
          if (dose.batchNumber != null && dose.batchNumber!.isNotEmpty)
            dose.batchNumber!,
        ].join(' · '),
      ),
      trailing: overdue
          ? _FlagBadge(label: l10n.vaccinationOverdue)
          : const Icon(Icons.chevron_right),
    );
  }
}

/// A screening result. The certificate number is the whole point of the row, so
/// it leads; the expiry flag is what stops a lapsed claim reading as a fact.
class _HealthTestTile extends StatelessWidget {
  const _HealthTestTile({required this.test, required this.nowMs});

  final HealthTest test;
  final int nowMs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      onTap: () => context.push(AppPaths.healthTest(test.animalId, test.id)),
      title: Text(test.testType),
      subtitle: Text(
        <String>[
          test.result,
          formatDay(context, test.testDate),
          if (test.certificateNo != null && test.certificateNo!.isNotEmpty)
            test.certificateNo!,
        ].join(' · '),
      ),
      trailing: test.isExpired(nowMs)
          ? _FlagBadge(label: l10n.healthTestExpired)
          : const Icon(Icons.chevron_right),
    );
  }
}

/// A consultation. The reason is the title because that is what a breeder
/// scans for; a visit with no reason still shows the clinic or the vet.
class _VisitTile extends StatelessWidget {
  const _VisitTile({required this.visit});

  final VetVisit visit;

  /// Hands the typed place to the phone's own maps app. The app stores text,
  /// not coordinates, so the handoff is a search query built from what the
  /// breeder wrote — the clinic name rides along because a street address and
  /// its clinic search better together than either alone. A phone with no
  /// maps app answers false (or throws), and the tile says so instead of
  /// looking dead.
  Future<void> _openInMaps(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).visitMapsFailed;
    final query = <String?>[
      visit.location,
      visit.clinicName,
    ].where((s) => s != null && s.isNotEmpty).join(', ');
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query='
      '${Uri.encodeQueryComponent(query)}',
    );
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('Opening maps failed: $error');
    }
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final who = <String?>[
      visit.clinicName,
      visit.vetName,
    ].where((s) => s != null && s.isNotEmpty).join(' · ');
    final hasReason = visit.reason != null && visit.reason!.isNotEmpty;
    final hasLocation = visit.location != null && visit.location!.isNotEmpty;
    // When there is no reason the clinic/vet already carries the title, so the
    // subtitle must not repeat it.
    final title = hasReason
        ? visit.reason!
        : (who.isEmpty ? l10n.visitNoReason : who);

    return ListTile(
      onTap: () => context.push(AppPaths.visit(visit.animalId, visit.id)),
      title: Text(title),
      subtitle: Text(
        <String>[
          formatDay(context, visit.visitDate),
          if (visit.outcome != null && visit.outcome!.isNotEmpty)
            visit.outcome!,
          if (hasReason && who.isNotEmpty) who,
          if (hasLocation) visit.location!,
        ].join(' · '),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (hasLocation)
            IconButton(
              tooltip: l10n.visitOpenInMaps,
              icon: const Icon(Icons.place_outlined),
              onPressed: () => _openInMaps(context),
            ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _FlagBadge extends StatelessWidget {
  const _FlagBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: colors.onErrorContainer),
      ),
    );
  }
}

/// Weigh-ins are append-only, so the row offers deletion and nothing else:
/// correcting a mis-typed measurement means removing it and adding it again.
class _WeightTile extends ConsumerWidget {
  const _WeightTile({required this.entry});

  final WeightEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      // The unit is localized; the order is left to the bidi algorithm, which
      // correctly puts the unit to the left of the number in an RTL row.
      title: Text(
        formatWeight(entry.weightGrams, kg: l10n.unitKg, g: l10n.unitGrams),
      ),
      subtitle: Text(
        <String>[
          formatDay(context, entry.measuredAt),
          if (entry.note != null && entry.note!.isNotEmpty) entry.note!,
        ].join(' · '),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        tooltip: l10n.actionDelete,
        onPressed: () => _confirmDeleteWeight(context, ref, entry),
      ),
    );
  }

  Future<void> _confirmDeleteWeight(
    BuildContext context,
    WidgetRef ref,
    WeightEntry entry,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.recordDeleteTitle),
        content: Text(l10n.weightDeleteBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await deleteWeight(ref, entry);
    } catch (error) {
      if (context.mounted) refuseRecordDelete(context, error);
    }
  }
}

/// Who each animal went to, and the terms it went to them on.
///
/// Its own widget because a placement row needs two lists: this animal's
/// placements and the contacts they name. Both are read by the screen and handed
/// down rather than watched here, like every other section on this page: a
/// section this far down a lazy `ListView` does not exist until it is scrolled
/// to, and a query started at that moment has no real-time window left to answer
/// in — run `37560315166` lost eight tests that way, each one timing out on a
/// bar after sqflite had warned that the database was locked for ten seconds.
/// Reading here also keeps a buyer's name off a query per row, and by the time
/// the add button is pressed the contacts are already in hand, so the form opens
/// on a filled dropdown rather than an empty one.
class _PlacementSection extends StatelessWidget {
  const _PlacementSection({
    required this.animalId,
    required this.placements,
    required this.buyers,
    required this.onRetry,
  });

  final String animalId;
  final AsyncValue<List<Placement>> placements;
  final AsyncValue<List<Buyer>> buyers;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _RecordSection(
      title: l10n.recordsPlacements,
      addLabel: l10n.placementAdd,
      onAdd: () => showPlacementDialog(context, animalId: animalId),
      // A contact list that failed to read is not an empty one: the rows would
      // say "no buyer" about people who are in the ledger. So the rows wait for
      // both lists, and one retry covers both reads.
      body: placements.when(
        loading: () => const _SectionLoading(),
        error: (error, stack) => _SectionError(onRetry: onRetry),
        data: (rows) => buyers.when(
          loading: () => const _SectionLoading(),
          error: (error, stack) => _SectionError(onRetry: onRetry),
          data: (contacts) => rows.isEmpty
              ? _SectionEmpty(text: l10n.recordsEmpty)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final placement in rows)
                      _PlacementTile(
                        placement: placement,
                        buyer: buyerById(contacts, placement.buyerId),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// One handover. The buyer leads the row because that is the name a breeder
/// scans the ledger for; the day, the money and the guarantee are the detail.
///
/// A handover with a contract on file gets one more control. It hands the file
/// to whatever app the phone opens documents with, through the share sheet the
/// pack already uses — this app grows no viewer of its own. A signed agreement is
/// something a breeder prints, reads in the app she trusts with PDFs, or forwards
/// to the buyer, and every one of those is the phone's business.
class _PlacementTile extends ConsumerWidget {
  const _PlacementTile({required this.placement, this.buyer});

  final Placement placement;
  final Buyer? buyer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currency = placement.currency;
    final price = placement.price;
    final guarantee = placement.guaranteeTerms;
    // Digits stay Latin and the line stays ungrouped (D21); the order of the
    // amount and its code is left to the bidi algorithm, which is how a weigh-in
    // row already reads `18.50 كغ` on an Arabic phone.
    final amount = price == null
        ? null
        : (currency == null || currency.isEmpty)
        ? formatPrice(price)
        : '${formatPrice(price)} $currency';
    final details = <String>[
      if (placement.placedDate != null)
        formatDay(context, placement.placedDate),
      ?amount,
      if (guarantee != null && guarantee.isNotEmpty) guarantee,
    ];
    final contract = placement.contractFilePath;

    return ListTile(
      onTap: () => showPlacementDialog(
        context,
        animalId: placement.animalId,
        existing: placement,
      ),
      title: Text(buyer?.name ?? l10n.placementNoBuyer),
      // A row that has nothing beyond the fact of a placement still has to say
      // it happened, so the subtitle is absent rather than an empty line.
      subtitle: details.isEmpty ? null : Text(details.join(' · ')),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (contract != null && contract.isNotEmpty)
            IconButton(
              tooltip: l10n.contractOpen,
              icon: const Icon(Icons.description_outlined),
              onPressed: () =>
                  _openContract(context, ref, placement.animalId, contract),
            ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  /// Hands the stored document to the phone's other apps.
  ///
  /// Three outcomes, three sentences. The commonest failure is a ledger restored
  /// on a second phone: the row travelled, the file did not, and a tap that said
  /// nothing would read as the contract never having been saved.
  static Future<void> _openContract(
    BuildContext context,
    WidgetRef ref,
    String animalId,
    String fileName,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final files = ref.read(contractFilesProvider);
    try {
      final bytes = await files.readBytes(animalId, fileName);
      if (bytes == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.contractMissing)));
        return;
      }
      await ref.read(packFilesProvider).shareBytes(fileName, bytes);
    } catch (error) {
      debugPrint('Contract $fileName could not be opened: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.contractOpenFailed)));
    }
  }
}

/// The growth curve, drawn from the stored weigh-ins in time order.
///
/// A bare polyline in a 72-pixel strip looks like a divider with a kink: the eye
/// cannot tell whether the line rising means grams or kilos. The first and last
/// weigh-in are printed above the line and their dates below it, so the curve
/// answers "from what, to what, over how long" without a legend or a new screen.
class _WeightSparkline extends StatelessWidget {
  const _WeightSparkline({required this.entries});

  final List<WeightEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final caption = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final first = entries.first;
    final last = entries.last;
    String weight(WeightEntry entry) =>
        formatWeight(entry.weightGrams, kg: l10n.unitKg, g: l10n.unitGrams);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(weight(first), style: caption),
            Text(weight(last), style: caption),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 64,
          width: double.infinity,
          child: CustomPaint(
            painter: _SparklinePainter(
              entries: entries,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(formatDay(context, first.measuredAt), style: caption),
            Text(formatDay(context, last.measuredAt), style: caption),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.entries, required this.color});

  final List<WeightEntry> entries;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final values = entries.map((e) => e.weightGrams.toDouble()).toList();
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final span = high - low;
    final stepX = size.width / (values.length - 1);

    final points = <Offset>[
      for (var i = 0; i < values.length; i++)
        Offset(
          i * stepX,
          // A flat series has no span to divide by; draw it through the middle.
          span == 0
              ? size.height / 2
              : size.height - (values[i] - low) / span * size.height,
        ),
    ];

    // `close: false` is what makes a polygon a polyline: the stroke runs through
    // the points without drawing back from the last weigh-in to the first.
    final line = Path()..addPolygon(points, false);
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) =>
      oldDelegate.entries != entries || oldDelegate.color != color;
}

class _SectionLoading extends StatelessWidget {
  const _SectionLoading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: LinearProgressIndicator(),
  );
}

class _SectionError extends StatelessWidget {
  const _SectionError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilledButton(onPressed: onRetry, child: Text(l10n.actionRetry)),
      ),
    );
  }
}

class _SectionEmpty extends StatelessWidget {
  const _SectionEmpty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
    child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
  );
}

/// The animal's pictures, oldest first, as a strip of thumbnails.
///
/// A section with a second store behind it: the row says `1729-…-20480.jpg` and
/// only `PhotoFiles` knows whether this phone still holds those bytes. A row with
/// no file is not a fault to shout about — that is exactly what a ledger restored
/// on a second phone looks like — so it renders as a blank with a name, and the
/// folder itself is the phone's to check.
class _PhotoSection extends ConsumerWidget {
  const _PhotoSection({
    required this.animalId,
    required this.photos,
    required this.onRetry,
  });

  final String animalId;
  final AsyncValue<List<Photo>> photos;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _RecordSection(
      title: l10n.recordsPhotos,
      addLabel: l10n.photoAdd,
      onAdd: () => _addPhoto(context, ref, animalId),
      body: photos.when(
        loading: () => const _SectionLoading(),
        error: (error, stack) => _SectionError(onRetry: onRetry),
        data: (records) => records.isEmpty
            ? _SectionEmpty(text: l10n.recordsEmpty)
            : Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final record in records)
                      _PhotoThumb(
                        photo: record,
                        onOpen: () => _viewPhoto(context, ref, record),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.photo, required this.onOpen});

  final Photo photo;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onOpen,
    child: _PhotoImage(photo: photo),
  );
}

/// One picture in the strip: the bytes when this phone has them, a named blank
/// when not.
///
/// The decode rule and the missing-file sentence moved to [PhotoImage] when the
/// herd card started drawing the same photograph; this is now the strip's frame
/// around it, so a thumbnail and a card cannot drift apart on either.
class _PhotoImage extends StatelessWidget {
  const _PhotoImage({required this.photo, this.size = 104});

  final Photo photo;
  final double size;

  @override
  Widget build(BuildContext context) =>
      PhotoImage(photo: photo, width: size, height: size);
}

/// Takes the file the breeder chose into this animal's folder and its row into
/// the ledger, and says which of the two refused.
///
/// A refusal here has three answers, not one: the file is not a picture, the
/// file is too big, and the database would not take the row. The first two are
/// about the breeder's own file and have to name it; the third is `recordSaveFailed`
/// like every other write on this screen, and `addPhoto` has already taken the
/// copy back out of the folder so that sentence stays true.
Future<void> _addPhoto(
  BuildContext context,
  WidgetRef ref,
  String animalId,
) async {
  final l10n = AppLocalizations.of(context);

  // The free allowance is per animal and the sentence is the allowance: three
  // pictures identify a dog, and the fourth is the one that sells the plan.
  // Read only when this build sells something — a free install must not pay for
  // a query on every tap of the camera.
  if (ref.read(billingEnabledProvider)) {
    final kept = await ref.read(photosForAnimalProvider(animalId).future);
    if (!context.mounted) return;
    if (kept.length >= FreeAllowance.photosPerAnimal &&
        !await ensurePro(context, ref, ProFeature.unlimitedPhotos)) {
      return;
    }
    if (!context.mounted) return;
  }

  // Asked before the picker opens, because the two are different trips out of
  // the app: the gallery is a document that already exists, the camera is a
  // picture of the animal in front of the breeder. One tap decides which.
  final source = await showModalBottomSheet<PhotoSource>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.photoFromGallery),
            onTap: () => Navigator.of(sheetContext).pop(PhotoSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.photoFromCamera),
            onTap: () => Navigator.of(sheetContext).pop(PhotoSource.camera),
          ),
        ],
      ),
    ),
  );
  if (source == null || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  try {
    // Null is the picker closed without a choice. That is a decision, not a
    // failure, and it gets no sentence and no row.
    await addPhoto(ref, animalId, source: source);
  } on PhotoRefused catch (refused) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (refused.problem) {
          PhotoProblem.tooLarge => l10n.photoTooLarge,
          PhotoProblem.notAnImage => l10n.photoNotAnImage,
        }),
      ),
    );
  } catch (error) {
    debugPrint('Photo add failed: $error');
    messenger.showSnackBar(SnackBar(content: Text(l10n.recordSaveFailed)));
  }
}

/// Opens one picture big enough to see, with the day it was taken in, and the
/// delete that takes the row and the file with it.
///
/// The delete is a second dialog rather than a button on the thumbnail because
/// this is the record whose removal destroys something the ledger cannot rewrite:
/// bytes no backup carries. Two questions, then — *do you want it gone*, and
/// *this also deletes the file* — and the row stays until the second one says yes.
Future<void> _viewPhoto(
  BuildContext context,
  WidgetRef ref,
  Photo photo,
) async {
  final l10n = AppLocalizations.of(context);
  final wantsDelete = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _PhotoImage(photo: photo, size: 220),
          const SizedBox(height: 8),
          Text(formatDay(context, photo.createdAt)),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.actionDelete),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.actionClose),
        ),
      ],
    ),
  );
  if (wantsDelete != true || !context.mounted) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.recordDeleteTitle),
      content: Text(l10n.photoDeleteBody),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.actionDelete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  try {
    await deletePhoto(ref, photo);
  } catch (error) {
    if (context.mounted) refuseRecordDelete(context, error);
  }
}
