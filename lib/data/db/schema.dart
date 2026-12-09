// Database schema v2 for Companion (breeder health + lineage records).
//
// Design notes (see ARCHITECTURE.md):
// - Single breeder per device: no `owners` table (the consumer-app idea from the
//   original spec was dropped for the breeder wedge).
// - `animals` covers both breeding stock and puppies; lineage is dam_id/sire_id.
// - `health_tests` is the paid differentiator (OFA/PENNFID/FCI-style screening).
// - Timestamps are Unix milliseconds (INTEGER) so they survive locale changes.
// - `symptoms` hangs off an animal like every other record type, never off a
//   litter: a litter's puppies *are* animals, so a second ownership model would
//   only be a second way for a row to end up belonging to nobody.
// - Version 3 adds `photos`. It is the one table whose row is a pointer rather
//   than a value, which is why it is listed in [fileBackedTables] and not in
//   [dataTables] below.
// - Version 4 adds `vet_visits.location`: where the visit happened, as text a
//   breeder typed — the maps handoff is an external app, so no coordinates are
//   stored and no location permission is asked for.

const int schemaVersion = 4;

/// The `symptoms` table is named here rather than written inline because version
/// 2 has to create exactly this shape for the installs it upgrades; a copy that
/// drifts from the one below would leave old phones with a table the DAO in this
/// build cannot read.
const String createSymptomsTable = '''
  CREATE TABLE symptoms (
    id TEXT PRIMARY KEY,
    animal_id TEXT NOT NULL,
    label TEXT NOT NULL,
    severity TEXT NOT NULL DEFAULT 'mild',
    observed_at INTEGER NOT NULL,
    ongoing INTEGER NOT NULL DEFAULT 1,
    note TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (animal_id) REFERENCES animals (id) ON DELETE CASCADE
  )
''';

const String createSymptomsIndex =
    'CREATE INDEX idx_symptoms_animal ON symptoms (animal_id, observed_at)';

/// Version 3: one row per picture of an animal.
///
/// `file_name` is a bare name, never a path. The bytes live in one folder this
/// app owns (`photos/<animal_id>/` under the app's documents), so a row cannot
/// point outside it — and a row whose bytes this phone does not hold, from a
/// database file carried across by hand, draws a named blank rather than reaching
/// for someone else's files. A pack carries no rows here at all, and D42 is what
/// keeps a restore from leaving a file that no row names.
///
/// `animals.photo_path` is *not* that mechanism. It has been in the table since
/// the scaffold, nothing has ever written it, and dropping it now would make
/// every pack this app has already exported fail to restore on a column it no
/// longer has. So the dormant column stays dormant and pictures live here.
///
/// There is no caption column and no `updated_at`: a picture is written once,
/// shown, and deleted, and a column nothing fills is exactly the dormant
/// scaffold `photo_path` became.
const String createPhotosTable = '''
  CREATE TABLE photos (
    id TEXT PRIMARY KEY,
    animal_id TEXT NOT NULL,
    file_name TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    FOREIGN KEY (animal_id) REFERENCES animals (id) ON DELETE CASCADE
  )
''';

const String createPhotosIndex =
    'CREATE INDEX idx_photos_animal ON photos (animal_id, created_at)';

const List<String> createStatements = <String>[
  '''
  CREATE TABLE animals (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    species TEXT NOT NULL,
    breed TEXT,
    sex TEXT NOT NULL DEFAULT 'unknown',
    birth_date INTEGER,
    death_date INTEGER,
    color TEXT,
    registration_no TEXT,
    registry TEXT,
    microchip_id TEXT,
    microchip_date INTEGER,
    dam_id TEXT,
    sire_id TEXT,
    litter_id TEXT,
    is_breeding_stock INTEGER NOT NULL DEFAULT 0,
    photo_path TEXT,
    notes TEXT,
    status TEXT NOT NULL DEFAULT 'active',
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (dam_id) REFERENCES animals (id) ON DELETE SET NULL,
    FOREIGN KEY (sire_id) REFERENCES animals (id) ON DELETE SET NULL,
    FOREIGN KEY (litter_id) REFERENCES litters (id) ON DELETE SET NULL
  )
  ''',
  '''
  CREATE TABLE litters (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    dam_id TEXT NOT NULL,
    sire_id TEXT,
    matings INTEGER,
    whelping_date INTEGER,
    weaning_date INTEGER,
    notes TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (dam_id) REFERENCES animals (id) ON DELETE CASCADE,
    FOREIGN KEY (sire_id) REFERENCES animals (id) ON DELETE SET NULL
  )
  ''',
  '''
  CREATE TABLE vaccinations (
    id TEXT PRIMARY KEY,
    animal_id TEXT NOT NULL,
    vaccine_name TEXT NOT NULL,
    manufacturer TEXT,
    batch_number TEXT,
    date_administered INTEGER NOT NULL,
    next_due_date INTEGER,
    vet_name TEXT,
    clinic_name TEXT,
    certificate_number TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (animal_id) REFERENCES animals (id) ON DELETE CASCADE
  )
  ''',
  '''
  CREATE TABLE health_tests (
    id TEXT PRIMARY KEY,
    animal_id TEXT NOT NULL,
    test_type TEXT NOT NULL,
    result TEXT NOT NULL,
    testing_body TEXT,
    certificate_no TEXT,
    test_date INTEGER NOT NULL,
    valid_until INTEGER,
    verified_by TEXT,
    notes TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (animal_id) REFERENCES animals (id) ON DELETE CASCADE
  )
  ''',
  '''
  CREATE TABLE weight_entries (
    id TEXT PRIMARY KEY,
    animal_id TEXT NOT NULL,
    weight_grams INTEGER NOT NULL,
    measured_at INTEGER NOT NULL,
    note TEXT,
    FOREIGN KEY (animal_id) REFERENCES animals (id) ON DELETE CASCADE
  )
  ''',
  '''
  CREATE TABLE vet_visits (
    id TEXT PRIMARY KEY,
    animal_id TEXT NOT NULL,
    visit_date INTEGER NOT NULL,
    clinic_name TEXT,
    vet_name TEXT,
    location TEXT,
    reason TEXT,
    outcome TEXT,
    cost REAL,
    currency TEXT,
    notes TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (animal_id) REFERENCES animals (id) ON DELETE CASCADE
  )
  ''',
  createSymptomsTable,
  createPhotosTable,
  // `contract_file_path` is a bare file name inside this app's folder, and like
  // `animals.photo_path` above it is the one kind of value a pack cannot promise
  // to make good on: a name that arrives on a second phone names a file that
  // phone does not hold. So the export blanks the column (`_pathsNotWorthCarrying`
  // in `data_pack.dart`) and the handover keeps its price, buyer and date while
  // saying plainly that the document did not travel. A contract's bytes are
  // deleted with the animal, and the delete warning names them.
  '''
  CREATE TABLE buyers (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT,
    email TEXT,
    country_code TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
  )
  ''',
  '''
  CREATE TABLE placements (
    id TEXT PRIMARY KEY,
    animal_id TEXT NOT NULL,
    buyer_id TEXT,
    placed_date INTEGER,
    price REAL,
    currency TEXT,
    guarantee_terms TEXT,
    contract_file_path TEXT,
    notes TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (animal_id) REFERENCES animals (id) ON DELETE CASCADE,
    FOREIGN KEY (buyer_id) REFERENCES buyers (id) ON DELETE SET NULL
  )
  ''',
  '''
  CREATE TABLE user_settings (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL,
    updated_at INTEGER NOT NULL
  )
  ''',
  'CREATE INDEX idx_animals_litter ON animals (litter_id)',
  'CREATE INDEX idx_animals_dam ON animals (dam_id)',
  'CREATE INDEX idx_animals_species ON animals (species)',
  'CREATE INDEX idx_vaccinations_animal ON vaccinations (animal_id)',
  'CREATE INDEX idx_vaccinations_due ON vaccinations (next_due_date)',
  'CREATE INDEX idx_health_tests_animal ON health_tests (animal_id)',
  'CREATE INDEX idx_weights_animal ON weight_entries (animal_id, measured_at)',
  'CREATE INDEX idx_visits_animal ON vet_visits (animal_id, visit_date)',
  createSymptomsIndex,
  createPhotosIndex,
  'CREATE INDEX idx_placements_animal ON placements (animal_id)',
];

/// Every table whose rows a JSON pack carries, in the order a reader thinks
/// about the ledger: an animal before its litter, a buyer before a placement.
///
/// The order is for reading, not for correctness — `animals.litter_id` and
/// `litters.dam_id` point at each other, so no order inserts without a dangling
/// reference. That circular pair is why a restore defers its foreign key checks
/// (see `data_pack.dart`) instead of trusting this list to break the cycle.
///
/// Export and import iterate this list, so a new table of values is one line
/// here and nothing else; the test in `schema_test.dart` compares this list
/// *plus* [fileBackedTables] against the `CREATE TABLE` statements above, which
/// is what stops a table from quietly belonging to neither.
const List<String> dataTables = <String>[
  'animals',
  'litters',
  'vaccinations',
  'health_tests',
  'weight_entries',
  'vet_visits',
  'symptoms',
  'buyers',
  'placements',
  'user_settings',
];

/// Tables a pack deliberately leaves out, because their rows are pointers into
/// this phone's filesystem rather than values the app can rewrite from a file.
///
/// A `photos` row is a filename. The bytes it names stay behind on the old
/// phone, so carrying the row would restore a list of pictures that no longer
/// open and let a pack claim it holds images it does not hold. D22's promise is
/// that the pack carries the *ledger*; the pictures travel as themselves, or as
/// a printed PDF.
const List<String> fileBackedTables = <String>['photos'];
