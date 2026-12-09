import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/gestation.dart';
import '../../core/utils/herd_search.dart';
import '../../data/models/animal.dart';
import '../../data/models/litter.dart';
import '../../services/litter_pdf.dart';
import '../../services/pack_files.dart';
import '../../services/pdf_layout.dart';
import '../providers/app_providers.dart';
import '../providers/record_providers.dart';
import '../widgets/animal_card.dart';
import '../widgets/bulk_vaccination_dialog.dart';
import '../widgets/litter_pedigree.dart';
import '../widgets/record_refusal.dart';
import '../widgets/companion_nav_bar.dart';

class LitterListScreen extends ConsumerStatefulWidget {
  const LitterListScreen({super.key});

  @override
  ConsumerState<LitterListScreen> createState() => _LitterListScreenState();
}

class _LitterListScreenState extends ConsumerState<LitterListScreen> {
  String _query = '';
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// The litters the search keeps: the litter's own name first, then the
  /// parents' names — "Nala's litter" is how a whelping is remembered at the
  /// vet, not by the name typed into it on the day.
  List<Litter> _filtered(List<Litter> list, List<Animal> animals) {
    final needle = normalizeForSearch(_query);
    if (needle.isEmpty) return list;
    return list.where((litter) {
      final fields = <String>[
        litter.name,
        animalById(animals, litter.damId)?.name ?? '',
        animalById(animals, litter.sireId)?.name ?? '',
      ];
      return fields.any((f) => normalizeForSearch(f).contains(needle));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final litters = ref.watch(littersProvider);
    final animals = ref.watch(animalsProvider).value ?? const <Animal>[];
    final filtering = normalizeForSearch(_query).isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navLitters),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.done,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: l10n.littersSearchHint,
                isDense: true,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: filtering
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CompanionNavBar(index: 1),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppPaths.newLitter),
        icon: const Icon(Icons.add),
        label: Text(l10n.litterAdd),
      ),
      body: litters.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: FilledButton(
            onPressed: () => ref.read(littersProvider.notifier).refresh(),
            child: Text(l10n.actionRetry),
          ),
        ),
        data: (list) {
          if (list.isEmpty) return const _EmptyBody();
          final filtered = _filtered(list, animals);
          if (filtered.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.listNoMatches, textAlign: TextAlign.center),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
            children: <Widget>[
              for (final litter in filtered)
                _LitterCard(litter: litter, animals: animals),
            ],
          );
        },
      ),
    );
  }
}

/// One whelping row: who was bred, when it happened or is due, and how many
/// puppies the ledger already holds for it.
class _LitterCard extends StatelessWidget {
  const _LitterCard({required this.litter, required this.animals});

  final Litter litter;
  final List<Animal> animals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final puppies = puppiesOf(animals, litter.id);
    final dam = animalById(animals, litter.damId);
    final sire = animalById(animals, litter.sireId);
    final expected = expectedWhelpingDate(
      species: dam?.species,
      matingDate: litter.matingDate,
    );

    final when = litter.whelpingDate != null
        ? formatDay(context, litter.whelpingDate)
        : expected != null
        ? l10n.litterExpected(formatDay(context, expected))
        : null;

    return Card(
      child: ListTile(
        onTap: () => context.push(AppPaths.litter(litter.id)),
        leading: CircleAvatar(
          child: Text(
            litter.name.isEmpty
                ? '?'
                : litter.name.substring(0, 1).toUpperCase(),
          ),
        ),
        title: Text(
          litter.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          <String>[
            '${dam?.name ?? l10n.litterDamMissing} × '
                '${sire?.name ?? l10n.litterSireUnknown}',
            ?when,
            l10n.litterPuppyCount(puppies.length),
          ].join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

/// A single whelping with its registered puppies.
class LitterDetailScreen extends ConsumerWidget {
  const LitterDetailScreen({super.key, required this.litterId});

  final String litterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final litters = ref.watch(littersProvider);
    final animals = ref.watch(animalsProvider).value ?? const <Animal>[];
    final matches = (litters.value ?? const <Litter>[]).where(
      (l) => l.id == litterId,
    );
    final litter = matches.isEmpty ? null : matches.first;

    return Scaffold(
      appBar: AppBar(
        title: Text(litter?.name ?? l10n.navLitters),
        actions: <Widget>[
          if (litter != null)
            IconButton(
              tooltip: l10n.pdfAction,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => _shareLitterPdf(context, ref, litter),
            ),
          if (litter != null)
            IconButton(
              tooltip: l10n.actionEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(AppPaths.editLitter(litter.id)),
            ),
          if (litter != null)
            IconButton(
              tooltip: l10n.actionDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, ref, litter),
            ),
        ],
      ),
      body: litters.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: FilledButton(
            onPressed: () => ref.read(littersProvider.notifier).refresh(),
            child: Text(l10n.actionRetry),
          ),
        ),
        data: (_) {
          if (litter == null) {
            // Deleted while this screen was open; the list behind it is already
            // correct, so say so instead of rendering a phantom whelping.
            return Center(child: Text(l10n.litterGone));
          }
          final puppies = puppiesOf(animals, litter.id);
          final dam = animalById(animals, litter.damId);
          final expected = expectedWhelpingDate(
            species: dam?.species,
            matingDate: litter.matingDate,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      <String>[
                        dam?.name ?? l10n.litterDamMissing,
                        ' × ',
                        animalById(animals, litter.sireId)?.name ??
                            l10n.litterSireUnknown,
                      ].join(),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    for (final row in <(String, int?)>[
                      (l10n.litterMatingDate, litter.matingDate),
                      (l10n.litterWhelpingDate, litter.whelpingDate),
                      (l10n.litterWeaningDate, litter.weaningDate),
                    ])
                      if (row.$2 != null)
                        Text('${row.$1}: ${formatDay(context, row.$2)}'),
                    if (litter.whelpingDate == null && expected != null)
                      Text(l10n.litterExpected(formatDay(context, expected))),
                    Text(l10n.litterPuppyCount(puppies.length)),
                    if (litter.notes != null && litter.notes!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(litter.notes!),
                    ],
                  ],
                ),
              ),
              // The same three facts as above, drawn as their shape. The lines are
              // kept because the tree names things and the lines date them; a
              // breeder reading a pedigree wants both, and the tree is what makes
              // "which line is this puppy from" answerable at a glance.
              LitterPedigree(
                litter: litter,
                dam: dam,
                sire: animalById(animals, litter.sireId),
                puppies: puppies,
                animals: animals,
                coverFor: ref.watch(herdPhotosProvider).value,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: () => _addPuppies(context, ref, litter),
                      icon: const Icon(Icons.pets_outlined),
                      label: Text(l10n.litterAddPuppies),
                    ),
                    // Disabled rather than hidden on an empty litter: a breeder
                    // who came here to vaccinate needs to see that the door
                    // exists and what it is waiting for, not guess at a page
                    // that grew a button once puppies were registered.
                    OutlinedButton.icon(
                      onPressed: puppies.isEmpty
                          ? null
                          : () => _vaccinateLitter(context, ref, puppies),
                      icon: const Icon(Icons.vaccines_outlined),
                      label: Text(l10n.bulkVaccineAction),
                    ),
                  ],
                ),
              ),
              if (puppies.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.litterNoPuppies),
                )
              else
                for (final puppy in puppies) AnimalCard(animal: puppy),
            ],
          );
        },
      ),
    );
  }
}

/// Writes the whelping record for this litter and hands it to the share sheet.
///
/// Same shape as the animal's pack, including reading the font on each tap — the
/// litter page is opened a few times a year, not on the way past.
Future<void> _shareLitterPdf(
  BuildContext context,
  WidgetRef ref,
  Litter litter,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);

  try {
    final baseFont = await rootBundle.load(pdfFontAsset);
    final bytes = await litterPackPdf(
      ref.read(daosProvider),
      litterId: litter.id,
      l10n: l10n,
      baseFont: baseFont,
    );
    final name = await ref
        .read(packFilesProvider)
        .shareBytes(pdfFileName(litter.name, DateTime.now()), bytes);
    messenger.showSnackBar(SnackBar(content: Text(l10n.packShared(name))));
  } catch (error) {
    debugPrint('Litter PDF failed: $error');
    messenger.showSnackBar(SnackBar(content: Text(l10n.pdfFailed)));
  }
}

/// Opens the bulk dose dialog for a whole litter and says how many rows landed.
///
/// The count in the snackbar is not decoration: the breeder is holding the
/// puppies, and the number is what she checks against the ones in front of her.
Future<void> _vaccinateLitter(
  BuildContext context,
  WidgetRef ref,
  List<Animal> puppies,
) async {
  final l10n = AppLocalizations.of(context);
  final written = await showBulkVaccinationDialog(context, animals: puppies);
  if (written == null || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(l10n.bulkVaccineDone('$written'))),
  );
}

/// Registers more puppies for a whelping already in the ledger.
///
/// A breeder registers five and the sixth arrives the next morning, or enters
/// the litter before the count is known. Before this the only way to add one was
/// to delete the whelping — losing its dates and the puppies' lineage — and type
/// it in again, which is exactly the kind of re-typing this ledger exists to
/// end. The count is a list, not a field: a typed number can register the same
/// litter twice by a slipped keypress.
Future<void> _addPuppies(
  BuildContext context,
  WidgetRef ref,
  Litter litter,
) async {
  final l10n = AppLocalizations.of(context);
  var count = 1;
  final chosen = await showDialog<int>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setLocal) => AlertDialog(
        title: Text(l10n.litterAddPuppies),
        content: DropdownButtonFormField<int>(
          initialValue: count,
          decoration: InputDecoration(labelText: l10n.litterHowMany),
          items: <DropdownMenuItem<int>>[
            for (var index = 1; index <= maxPuppiesPerLitter; index++)
              DropdownMenuItem(value: index, child: Text('$index')),
          ],
          onChanged: (value) => setLocal(() => count = value ?? count),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(count),
            child: Text(l10n.actionAdd),
          ),
        ],
      ),
    ),
  );
  if (chosen == null) return;

  try {
    await ref.read(littersProvider.notifier).addPuppies(litter, chosen);
  } catch (error) {
    // They landed or they did not, together: a refusal leaves the litter exactly
    // as it was, so the screen stays put and says the write failed rather than
    // showing puppies that are not in the ledger.
    debugPrint('Adding puppies failed: $error');
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.recordSaveFailed)));
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  Litter litter,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.litterDeleteTitle(litter.name)),
      content: Text(l10n.litterDeleteBody),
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
    await ref.read(littersProvider.notifier).delete(litter.id);
  } catch (error) {
    if (context.mounted) refuseRecordDelete(context, error);
    return;
  }
  if (context.mounted) context.pop();
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.family_restroom_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.litterEmptyTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(l10n.litterEmptyBody, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.push(AppPaths.newLitter),
              icon: const Icon(Icons.add),
              label: Text(l10n.litterAdd),
            ),
          ],
        ),
      ),
    );
  }
}
