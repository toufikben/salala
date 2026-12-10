import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/calendar_events.dart';
import '../providers/app_providers.dart';
import '../providers/record_providers.dart';

IconData _kindIcon(CalendarEventKind kind) => switch (kind) {
  CalendarEventKind.doseGiven => Icons.vaccines_outlined,
  CalendarEventKind.doseDue => Icons.vaccines,
  CalendarEventKind.mating => Icons.favorite_outline,
  CalendarEventKind.expectedWhelping => Icons.schedule_outlined,
  CalendarEventKind.whelping => Icons.pets_outlined,
  CalendarEventKind.weaning => Icons.child_care_outlined,
  CalendarEventKind.testExpiry => Icons.verified_outlined,
  CalendarEventKind.visit => Icons.medical_services_outlined,
};

String _kindLabel(AppLocalizations l10n, CalendarEventKind kind) =>
    switch (kind) {
      CalendarEventKind.doseGiven => l10n.calendarDoseGiven,
      CalendarEventKind.doseDue => l10n.calendarDoseDue,
      CalendarEventKind.mating => l10n.calendarMating,
      CalendarEventKind.expectedWhelping => l10n.calendarExpectedWhelping,
      CalendarEventKind.whelping => l10n.calendarWhelping,
      CalendarEventKind.weaning => l10n.calendarWeaning,
      CalendarEventKind.testExpiry => l10n.calendarTestExpiry,
      CalendarEventKind.visit => l10n.calendarVisit,
    };

/// The month, dotted with everything the ledger can date.
///
/// One grid over all five record kinds because that is the question the
/// per-animal ledgers cannot answer: "what happens this month, in order?" A
/// day's dots are colored by urgency the way the agenda already speaks —
/// due doses and expiring screenings in the error color, whelpings in the
/// accent, the rest neutral — and the list under the grid is the same events
/// the dots count, so the two readings cannot drift.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _selected = DateTime(now.year, now.month, now.day);
  }

  void _shiftMonth(int delta) => setState(() {
    _month = DateTime(_month.year, _month.month + delta);
    // Keep the selection inside the month being shown, on its first day at
    // the latest: a selected day in another month would list events the
    // grid is not showing.
    if (_selected.month != _month.month || _selected.year != _month.year) {
      _selected = _month;
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final localeTag = Localizations.localeOf(context).toString();

    final animals = ref.watch(animalsProvider).value;
    final litters = ref.watch(littersProvider).value;
    final vaccinations = ref.watch(allVaccinationsProvider).value;
    final healthTests = ref.watch(allHealthTestsProvider).value;
    final visits = ref.watch(allVisitsProvider).value;
    if (animals == null ||
        litters == null ||
        vaccinations == null ||
        healthTests == null ||
        visits == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.calendarTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final byDay = calendarEventsByDay(
      buildCalendarEvents(
        animals: animals,
        litters: litters,
        vaccinations: vaccinations,
        healthTests: healthTests,
        visits: visits,
      ),
    );
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leadingBlanks = _month.weekday - DateTime.monday;
    final today = DateTime.now();
    final todayDay = DateTime(today.year, today.month, today.day);
    final selectedEvents = byDay[_selected] ?? const <CalendarEvent>[];

    Color dotColor(CalendarEventKind kind) => switch (kind) {
      CalendarEventKind.doseDue ||
      CalendarEventKind.testExpiry => theme.colorScheme.error,
      CalendarEventKind.expectedWhelping ||
      CalendarEventKind.whelping => theme.colorScheme.tertiary,
      _ => theme.colorScheme.primary,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('MMMM yyyy', localeTag).format(_month)),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.calendarPreviousMonth,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _shiftMonth(-1),
          ),
          IconButton(
            tooltip: l10n.calendarNextMonth,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _shiftMonth(1),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Row(
              children: <Widget>[
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Text(
                      DateFormat('EEE', localeTag).format(
                        DateTime(2024, 1, 1).add(Duration(days: i)),
                      ),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
              ],
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
            ),
            itemCount: leadingBlanks + daysInMonth,
            itemBuilder: (context, index) {
              if (index < leadingBlanks) return const SizedBox.shrink();
              final day = DateTime(
                _month.year,
                _month.month,
                index - leadingBlanks + 1,
              );
              final dayEvents = byDay[day] ?? const <CalendarEvent>[];
              final isSelected = day == _selected;
              final isToday = day == todayDay;
              return InkWell(
                onTap: () => setState(() => _selected = day),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primaryContainer
                        : null,
                    border: isToday
                        ? Border.all(color: theme.colorScheme.primary, width: 2)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        '${day.day}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: isToday || isSelected
                              ? FontWeight.bold
                              : null,
                        ),
                      ),
                      if (dayEvents.isNotEmpty)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            for (final event in dayEvents.take(3))
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: dotColor(event.kind),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              DateFormat('EEEE d MMMM', localeTag).format(_selected),
              style: theme.textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: selectedEvents.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        l10n.calendarNoEvents,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
                    children: <Widget>[
                      for (final event in selectedEvents)
                        ListTile(
                          leading: Icon(
                            _kindIcon(event.kind),
                            color: dotColor(event.kind),
                          ),
                          title: Text(event.title),
                          subtitle: Text(
                            <String>[
                              _kindLabel(l10n, event.kind),
                              if (event.detail != null &&
                                  event.detail!.isNotEmpty)
                                event.detail!,
                            ].join(' · '),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            if (event.litterId != null) {
                              context.push(AppPaths.litter(event.litterId!));
                            } else if (event.animalId != null) {
                              context.push(AppPaths.animal(event.animalId!));
                            }
                          },
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
