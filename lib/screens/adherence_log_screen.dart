import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/dose_log.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class AdherenceLogScreen extends StatefulWidget {
  const AdherenceLogScreen({super.key});

  @override
  State<AdherenceLogScreen> createState() => _AdherenceLogScreenState();
}

class _AdherenceLogScreenState extends State<AdherenceLogScreen> {
  DoseStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final strings = state.strings;
    final dateTimeFormat =
        DateFormat('d MMM • h:mm a', strings.languageCode);

    final filteredLogs = _filter == null
        ? state.allLogs
        : state.allLogs.where((l) => l.status == _filter).toList();

    final rate = state.adherencePercentage.round();

    return Scaffold(
      appBar: AppBar(title: Text(strings.logTitle)),
      body: RefreshIndicator(
        onRefresh: state.refreshData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Adherence percentage summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: (rate / 100).clamp(0.0, 1.0),
                            strokeWidth: 8,
                            backgroundColor: AppTheme.primaryBlueLight,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              rate >= 80
                                  ? AppTheme.calmGreen
                                  : (rate >= 50
                                      ? AppTheme.warningAmber
                                      : AppTheme.dangerRed),
                            ),
                          ),
                          Center(
                            child: Text(
                              '$rate%',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.adherenceRate,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${state.allLogs.length} ${strings.isArabic ? "سجل" : "records"}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: strings.filterAll,
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: strings.statusTaken,
                    selected: _filter == DoseStatus.taken,
                    onTap: () => setState(() => _filter = DoseStatus.taken),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: strings.statusLate,
                    selected: _filter == DoseStatus.late,
                    onTap: () => setState(() => _filter = DoseStatus.late),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: strings.statusMissed,
                    selected: _filter == DoseStatus.missed,
                    onTap: () => setState(() => _filter = DoseStatus.missed),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: strings.statusSkipped,
                    selected: _filter == DoseStatus.skipped,
                    onTap: () => setState(() => _filter = DoseStatus.skipped),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (filteredLogs.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.history_toggle_off_rounded,
                      size: 48,
                      color: AppTheme.neutralGrey,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.noLogsYet,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              )
            else
              ...filteredLogs.map((log) {
                Color color;
                Color bg;
                String statusLabel;
                IconData icon;

                switch (log.status) {
                  case DoseStatus.taken:
                    color = AppTheme.calmGreen;
                    bg = AppTheme.calmGreenLight;
                    statusLabel = strings.statusTaken;
                    icon = Icons.check_circle_rounded;
                    break;
                  case DoseStatus.late:
                    color = AppTheme.warningAmber;
                    bg = AppTheme.warningAmberLight;
                    statusLabel = strings.statusLate;
                    icon = Icons.schedule_rounded;
                    break;
                  case DoseStatus.missed:
                    color = AppTheme.dangerRed;
                    bg = AppTheme.dangerRedLight;
                    statusLabel = strings.statusMissed;
                    icon = Icons.error_outline_rounded;
                    break;
                  case DoseStatus.skipped:
                    color = AppTheme.neutralGrey;
                    bg = const Color(0xFFEEF2F5);
                    statusLabel = strings.statusSkipped;
                    icon = Icons.skip_next_rounded;
                    break;
                  case DoseStatus.pending:
                    color = AppTheme.primaryBlue;
                    bg = AppTheme.primaryBlueLight;
                    statusLabel = strings.statusPending;
                    icon = Icons.access_time_rounded;
                    break;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: bg,
                        child: Icon(icon, color: color, size: 26),
                      ),
                      title: Text(
                        log.medicationName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${log.dose} • ${dateTimeFormat.format(log.scheduledTime)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : AppTheme.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
      selected: selected,
      selectedColor: AppTheme.primaryBlue,
      backgroundColor: AppTheme.surface,
      onSelected: (_) => onTap(),
    );
  }
}
