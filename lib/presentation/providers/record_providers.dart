import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/utils/day_math.dart';
import '../../core/utils/timeline.dart';
import '../../data/models/animal.dart';
import '../../data/models/buyer.dart';
import '../../data/models/health_test.dart';
import '../../data/models/litter.dart';
import '../../data/models/photo.dart';
import '../../data/models/placement.dart';
import '../../data/models/symptom.dart';
import '../../data/models/vaccination.dart';
import '../../data/models/vet_visit.dart';
import '../../data/models/weight_entry.dart';
import '../../services/photo_files.dart';
import 'agenda_providers.dart';
import 'app_providers.dart';

/// Every dose on this phone, newest first as the ledger shows them.
///
/// A herd-wide read, for the spreadsheet export: the CSV is one table for the
/// accountant, not an animal's own section. The animal screens use
/// [vaccinationsForAnimalProvider], which is a family and reads one id.
final allVaccinationsProvider = FutureProvider.autoDispose<List<Vaccination>>(
  (ref) => ref.read(daosProvider).vaccinations.all(),
);

/// Every screening on the phone, for the calendar's expiry marks.
final allHealthTestsProvider = FutureProvider.autoDispose<List<HealthTest>>(
  (ref) => ref.read(daosProvider).healthTests.all(),
);

/// Every consultation on the phone, for the calendar's visit marks.
final allVisitsProvider = FutureProvider.autoDispose<List<VetVisit>>(
  (ref) => ref.read(daosProvider).vetVisits.all(),
);

/// One animal's vaccination history, newest dose first.
///
/// Family + autoDispose rather than a controller per animal: a herd is open-ended
/// and a breeder works through it one card at a time, so keeping every animal's
/// records in memory for the whole session buys nothing.
final vaccinationsForAnimalProvider = FutureProvider.autoDispose
    .family<List<Vaccination>, String>(
      (ref, animalId) =>
          ref.read(daosProvider).vaccinations.forAnimal(animalId),
    );

/// One animal's weigh-ins, oldest first — the order a growth curve is drawn in.
final weightsForAnimalProvider = FutureProvider.autoDispose
    .family<List<WeightEntry>, String>(
      (ref, animalId) => ref.read(daosProvider).weights.forAnimal(animalId),
    );

/// Writes a dose either way and re-reads the animal it belongs to, plus the herd
/// agenda the home screen shows.
///
/// The row as it is now stored comes back: an insert only gains its uuid in the
/// dao, and the caller needs that id to schedule reminders against the dose.
///
/// The agenda is invalidated here rather than from the widget that saved, because
/// a dose is a booking: recording the shot is exactly what takes the animal off
/// the to-do list, and a screen that forgot to ask for the re-read would leave a
/// line telling the breeder to book something already booked.
Future<Vaccination> saveVaccination(
  WidgetRef ref,
  Vaccination vaccination,
) async {
  final daos = ref.read(daosProvider);
  if (vaccination.id.isEmpty) {
    final created = await daos.vaccinations.create(vaccination);
    ref.invalidate(vaccinationsForAnimalProvider(created.animalId));
    ref.invalidate(agendaDosesProvider);
    return created;
  }
  await daos.vaccinations.update(vaccination);
  ref.invalidate(vaccinationsForAnimalProvider(vaccination.animalId));
  ref.invalidate(agendaDosesProvider);
  return vaccination;
}

Future<void> deleteVaccination(WidgetRef ref, Vaccination vaccination) async {
  await ref.read(daosProvider).vaccinations.delete(vaccination.id);
  ref.invalidate(vaccinationsForAnimalProvider(vaccination.animalId));
  ref.invalidate(agendaDosesProvider);
}

Future<void> saveWeight(WidgetRef ref, WeightEntry entry) async {
  await ref.read(daosProvider).weights.create(entry);
  ref.invalidate(weightsForAnimalProvider(entry.animalId));
}

Future<void> deleteWeight(WidgetRef ref, WeightEntry entry) async {
  await ref.read(daosProvider).weights.delete(entry.id);
  ref.invalidate(weightsForAnimalProvider(entry.animalId));
}

/// One animal's life, newest first, read from the six sections already loaded.
///
/// A family over the same rows rather than a table of its own: the timeline is a
/// second *reading* of records that other screens own, so it costs the queries
/// the page was going to make anyway and can never disagree with them.
///
/// The seven lists are awaited one after another rather than in parallel, which
/// is deliberate: Riverpod hands each of them back already resolved once its own
/// query has landed, so the cost is the slowest query and not their sum — and a
/// `Future.wait` over families would have to cast every result back out of
/// `Object` to pass it on. A missing animal is an empty list: the page above
/// already says the animal is gone.
final animalTimelineProvider = FutureProvider.autoDispose
    .family<List<TimelineEvent>, String>((ref, animalId) async {
      final herd = await ref.watch(animalsProvider.future);
      Animal? animal;
      for (final candidate in herd) {
        if (candidate.id == animalId) {
          animal = candidate;
          break;
        }
      }
      if (animal == null) return const <TimelineEvent>[];

      final doses = await ref.watch(
        vaccinationsForAnimalProvider(animalId).future,
      );
      final tests = await ref.watch(
        healthTestsForAnimalProvider(animalId).future,
      );
      final visits = await ref.watch(visitsForAnimalProvider(animalId).future);
      final weights = await ref.watch(
        weightsForAnimalProvider(animalId).future,
      );
      final symptoms = await ref.watch(
        symptomsForAnimalProvider(animalId).future,
      );
      final photos = await ref.watch(photosForAnimalProvider(animalId).future);
      final placements = await ref.watch(
        placementsForAnimalProvider(animalId).future,
      );

      return animalTimeline(
        animal: animal,
        vaccinations: doses,
        healthTests: tests,
        visits: visits,
        weights: weights,
        symptoms: symptoms,
        photos: photos,
        placements: placements,
        // Her own whelpings come from the herd-wide list the page already
        // watches: `litters` is one small table, and asking it per animal would
        // be a scan per card on the herd list.
        litters: ref.watch(littersProvider).value ?? const <Litter>[],
      );
    });

/// One animal's pictures, oldest first — the order a growth strip reads in.
final photosForAnimalProvider = FutureProvider.autoDispose
    .family<List<Photo>, String>(
      (ref, animalId) => ref.read(daosProvider).photos.forAnimal(animalId),
    );

/// The newest picture of every animal, keyed by animal id.
///
/// One read for the whole herd, and the reason the herd list can be cards with
/// faces: a per-card query would start a database call inside the frame that
/// built that row, which is a read in the middle of a scroll.
final herdPhotosProvider = FutureProvider.autoDispose<Map<String, Photo>>(
  (ref) => ref.read(daosProvider).photos.newestPerAnimal(),
);

/// Where one picture's bytes actually are, or null when they are not.
///
/// Its own provider rather than a `FutureBuilder` built in `build`: a section
/// rebuilds on every save on the page, and a future made in a build body is a new
/// filesystem stat per frame — and a widget that restarts its own future keeps
/// painting the loading state, which is how a thumbnail flickers on a phone.
final photoPathProvider = FutureProvider.autoDispose.family<String?, Photo>(
  (ref, photo) =>
      ref.read(photoFilesProvider).pathFor(photo.animalId, photo.fileName),
);

/// Asks for an image, puts the bytes in the animal's folder, then writes the row.
///
/// In that order, because the reverse leaves the ledger holding a name with
/// nothing behind it: a row written first and a copy that then fails is a
/// picture that cannot be deleted through the screen that would have shown it.
/// A file written without a row is only a stray in a folder the animal's own
/// delete clears, so the failure this ordering can produce is the smaller one.
///
/// Returns null when the breeder backed out of the picker — which is not a
/// failure to report, and not a row to write.
Future<Photo?> addPhoto(
  WidgetRef ref,
  String animalId, {
  PhotoSource source = PhotoSource.gallery,
}) async {
  final files = ref.read(photoFilesProvider);
  final picked = switch (source) {
    PhotoSource.gallery => await files.pick(),
    PhotoSource.camera => await files.capture(),
  };
  if (picked == null) return null;
  final fileName = await files.store(animalId, picked);
  final Photo created;
  try {
    created = await ref
        .read(daosProvider)
        .photos
        .create(
          Photo(id: '', animalId: animalId, fileName: fileName, createdAt: 0),
        );
  } catch (error) {
    // The screen answers a refused insert with "nothing was written", and a
    // JPEG sitting in the folder with no row would make that sentence false.
    try {
      await files.delete(animalId, fileName);
    } catch (cleanup) {
      debugPrint('Stray photo $fileName outlived the row it refused: $cleanup');
    }
    rethrow;
  }
  ref.invalidate(photosForAnimalProvider(animalId));
  ref.invalidate(herdPhotosProvider);
  return created;
}

/// Deletes the row first, then the file.
///
/// The row is the thing the breeder pressed delete on; the file is behind it. If
/// the file refuses to go, the ledger is already correct and the leftover is
/// swept by the folder delete that follows the animal itself.
Future<void> deletePhoto(WidgetRef ref, Photo photo) async {
  await ref.read(daosProvider).photos.delete(photo.id);
  ref.invalidate(photosForAnimalProvider(photo.animalId));
  ref.invalidate(herdPhotosProvider);
  try {
    await ref.read(photoFilesProvider).delete(photo.animalId, photo.fileName);
  } catch (error) {
    debugPrint('Photo file ${photo.fileName} survived its row: $error');
  }
}

/// Screening results, newest test first.
final healthTestsForAnimalProvider = FutureProvider.autoDispose
    .family<List<HealthTest>, String>(
      (ref, animalId) => ref.read(daosProvider).healthTests.forAnimal(animalId),
    );

/// Consultations, newest first.
final visitsForAnimalProvider = FutureProvider.autoDispose
    .family<List<VetVisit>, String>(
      (ref, animalId) => ref.read(daosProvider).vetVisits.forAnimal(animalId),
    );

Future<HealthTest> saveHealthTest(WidgetRef ref, HealthTest test) async {
  final daos = ref.read(daosProvider);
  if (test.id.isEmpty) {
    final created = await daos.healthTests.create(test);
    ref.invalidate(healthTestsForAnimalProvider(created.animalId));
    return created;
  }
  await daos.healthTests.update(test);
  ref.invalidate(healthTestsForAnimalProvider(test.animalId));
  return test;
}

Future<void> deleteHealthTest(WidgetRef ref, HealthTest test) async {
  await ref.read(daosProvider).healthTests.delete(test.id);
  ref.invalidate(healthTestsForAnimalProvider(test.animalId));
}

Future<void> saveVisit(WidgetRef ref, VetVisit visit) async {
  final daos = ref.read(daosProvider);
  if (visit.id.isEmpty) {
    await daos.vetVisits.create(visit);
  } else {
    await daos.vetVisits.update(visit);
  }
  ref.invalidate(visitsForAnimalProvider(visit.animalId));
}

Future<void> deleteVisit(WidgetRef ref, VetVisit visit) async {
  await ref.read(daosProvider).vetVisits.delete(visit.id);
  ref.invalidate(visitsForAnimalProvider(visit.animalId));
}

/// Sightings the breeder typed, newest first.
final symptomsForAnimalProvider = FutureProvider.autoDispose
    .family<List<Symptom>, String>(
      (ref, animalId) => ref.read(daosProvider).symptoms.forAnimal(animalId),
    );

Future<void> saveSymptom(WidgetRef ref, Symptom symptom) async {
  final daos = ref.read(daosProvider);
  if (symptom.id.isEmpty) {
    await daos.symptoms.create(symptom);
  } else {
    await daos.symptoms.update(symptom);
  }
  ref.invalidate(symptomsForAnimalProvider(symptom.animalId));
}

Future<void> deleteSymptom(WidgetRef ref, Symptom symptom) async {
  await ref.read(daosProvider).symptoms.delete(symptom.id);
  ref.invalidate(symptomsForAnimalProvider(symptom.animalId));
}

/// One animal's placements, most recent handover first.
///
/// A ledger can hold more than one: an animal bought back and re-homed, or a
/// row corrected by deleting it and writing it again. The transfer pack reads
/// the newest one, so the section lists them in the order the pack will print.
final placementsForAnimalProvider = FutureProvider.autoDispose
    .family<List<Placement>, String>(
      (ref, animalId) => ref.read(daosProvider).placements.forAnimal(animalId),
    );

/// Every buyer this breeder has handed an animal to, in name order.
///
/// One list rather than a lookup per placement: a contact list stays short, the
/// placement form offers it as its choices, and each ledger row has to print the
/// name beside the day it was written. Creating a buyer invalidates it, which is
/// what makes a contact typed for one animal show up for the next.
final buyersProvider = FutureProvider.autoDispose<List<Buyer>>(
  (ref) => ref.read(daosProvider).buyers.alphabetical(),
);

/// Every handover on this phone, for the two screens that ask a question about
/// all of them at once: the contact list (which animal went to whom) and the
/// search (an animal can be remembered by its buyer's name).
///
/// Not a family and not derived from [placementsForAnimalProvider]: a herd-wide
/// read is one query, and asking it per animal would be a scan per card.
final placementsProvider = FutureProvider.autoDispose<List<Placement>>(
  (ref) => ref.read(daosProvider).placements.all(),
);

Future<Placement> savePlacement(WidgetRef ref, Placement placement) async {
  final daos = ref.read(daosProvider);
  final Placement saved;
  if (placement.id.isEmpty) {
    saved = await daos.placements.create(placement);
  } else {
    await daos.placements.update(placement);
    saved = placement;
  }
  ref.invalidate(placementsForAnimalProvider(saved.animalId));
  ref.invalidate(placementsProvider);
  await _syncAnimalStatusToPlacements(ref, saved.animalId);
  return saved;
}

Future<void> deletePlacement(WidgetRef ref, Placement placement) async {
  await ref.read(daosProvider).placements.delete(placement.id);
  ref.invalidate(placementsForAnimalProvider(placement.animalId));
  ref.invalidate(placementsProvider);
  // A handover removed is a handover that never happened, so the animal comes
  // back into the herd if she is still marked sold and nothing else says she
  // left. See [_syncAnimalStatusToPlacements] for why a `deceased` animal is
  // never touched and why a future-dated handover changes nothing.
  await _syncAnimalStatusToPlacements(
    ref,
    placement.animalId,
    reactivate: true,
  );
}

/// Keeps `animals.status` and the handover on file saying the same thing.
///
/// They were two answers to one question, and only one of them was ever written:
/// the ledger read "handed over on 3 May" while the herd list still counted the
/// dog at home, still put her on the agenda and kept her alarm in the phone.
/// Running this after every write to `placements` is what stops the two from
/// drifting again.
///
/// A handover dated in the future does not move the status: the puppy that goes
/// to a waiting family next month is booked, not gone, and still needs her
/// booster while she is here. [reactivate] is set only by a delete, because that
/// is the one path where the breeder is explicitly taking the handover back —
/// an animal marked `retired` or `deceased` by hand keeps her own status
/// otherwise.
Future<void> _syncAnimalStatusToPlacements(
  WidgetRef ref,
  String animalId, {
  bool reactivate = false,
}) async {
  final daos = ref.read(daosProvider);
  final animal = await daos.animals.findById(animalId);
  if (animal == null) return;
  if (animal.status == AnimalStatus.deceased) return;

  final nowMs = DateTime.now().millisecondsSinceEpoch;
  final placements = await daos.placements.forAnimal(animalId);
  final delivered = placements.any((p) {
    final ms = p.placedDate;
    return ms != null && wholeDaysBetween(ms, nowMs) >= 0;
  });

  final AnimalStatus? wanted;
  if (delivered) {
    wanted = AnimalStatus.sold;
  } else if (reactivate && animal.status == AnimalStatus.sold) {
    wanted = AnimalStatus.active;
  } else {
    wanted = null;
  }
  if (wanted == null || animal.status == wanted) return;

  // Written through the dao rather than through `AnimalsController.edit`, which
  // awaits a full re-read of the herd before it answers: the handover form is
  // waiting behind this call, and the list is rebuilt from the invalidation
  // below on its next read anyway.
  await daos.animals.update(animal.copyWith(status: wanted));
  ref.invalidate(animalsProvider);
}

/// Writes a contact and returns it as stored, because the placement form that
/// asked for it has to select the id the dao just assigned.
Future<Buyer> saveBuyer(WidgetRef ref, Buyer buyer) async {
  final daos = ref.read(daosProvider);
  if (buyer.id.isNotEmpty) {
    await daos.buyers.update(buyer);
    ref.invalidate(buyersProvider);
    return buyer;
  }
  final created = await daos.buyers.create(buyer);
  ref.invalidate(buyersProvider);
  return created;
}

/// Takes a contact out of the ledger, and says what that leaves behind.
///
/// A name and a phone number belong to the person who gave them, and this app
/// keeps them on one device with their knowledge for one purpose: being able to
/// call the dog back, or send its papers. When they ask for them back there has to
/// be a way to say yes — the offline promise of `settingsOfflineNote` is not a
/// reason to hold a contact forever, only a reason nobody else can read it.
///
/// What survives is the handover. `placements.buyer_id` is `ON DELETE SET NULL`,
/// so the row that says *this animal went to someone on this day, for this price*
/// stays exactly as it was except for the name: the breeder's record of the sale is
/// theirs, and deleting a person must not quietly rewrite history into "unrecorded".
/// The blank is what the confirmation sentence says out loud before it happens.
///
/// Every contact is reachable from here because the placement form's dropdown is
/// the whole list, not one buyer's own page: a contact whose animal was deleted, or
/// whose handover was never written, can still be asked to leave.
Future<void> deleteBuyer(WidgetRef ref, Buyer buyer) async {
  await ref.read(daosProvider).buyers.delete(buyer.id);
  ref.invalidate(buyersProvider);
}

/// The name a reminder notification is filed under.
///
/// Read off the herd list every screen already watches, so naming a dose costs
/// no second query. `l10n.appTitle` stands in when the animal is not in that
/// list: a notification with an empty title cannot be acted on, and the app's
/// own name is the honest thing to show instead.
String reminderTitle(WidgetRef ref, AppLocalizations l10n, String animalId) {
  final animals = ref.read(animalsProvider).value ?? const <Animal>[];
  for (final animal in animals) {
    if (animal.id == animalId) return animal.name;
  }
  return l10n.appTitle;
}

/// Whether the phone may wake anyone for this animal at all (D40).
///
/// The record forms ask it before booking, because a dose saved for an animal who
/// has been sold or died is the same 09:00 message about a booking somebody else
/// now owns that the launch filter refuses — and without this question the two
/// halves of Stage 3r cancel each other out: mark a dog Placed, take her alarms
/// back out, then save one more dose for her and have the phone hold it again.
///
/// An animal the herd list has not finished loading for counts as at home: the
/// save is the breeder's own act, and a screen whose providers are still filling
/// in must not quietly un-book the row it just wrote. That is the one case where
/// the list and the ledger can disagree for a reason that is not about the animal.
bool reminderAllowedFor(WidgetRef ref, String animalId) {
  final loaded = ref.read(animalsProvider).value;
  if (loaded == null) return true;
  for (final animal in loaded) {
    if (animal.id == animalId) return animal.status.isAtHome;
  }
  return false;
}
