import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/medication_card.dart';
import '../widgets/summary_header.dart';
import 'add_edit_medication_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final strings = state.strings;
    final dateText = DateFormat('EEEE, d MMMM', strings.languageCode)
        .format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.appTitle),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: state.refreshData,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                children: [
                  Text(
                    dateText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SummaryHeader(
                    strings: strings,
                    totalCount: state.todayDoses.length,
                    takenCount: state.takenTodayCount,
                    remainingCount: state.remainingTodayCount,
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        strings.todaysSchedule,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (state.medications.isNotEmpty)
                        Text(
                          '${state.medications.length}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (state.todayDoses.isEmpty)
                    _EmptyState(
                      title: strings.noMedsTodayTitle,
                      subtitle: strings.noMedsTodaySubtitle,
                    )
                  else
                    ...state.todayDoses.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: MedicationCard(
                          item: item,
                          strings: strings,
                          onTaken: () async {
                            await state.markTaken(item);
                            if (context.mounted) {
                              _showSnack(context, strings.markedTakenMsg);
                            }
                          },
                          onSnooze: () async {
                            await state.snoozeDose(item);
                            if (context.mounted) {
                              _showSnack(context, strings.markedSnoozedMsg);
                            }
                          },
                          onSkip: () async {
                            await state.markSkipped(item);
                            if (context.mounted) {
                              _showSnack(context, strings.markedSkippedMsg);
                            }
                          },
                          onEdit: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AddEditMedicationScreen(
                                  existingMedication: item.medication,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const AddEditMedicationScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded, size: 28),
        label: Text(strings.addMedication),
      ),
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.border, width: 1.2),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppTheme.primaryBlueLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medication_liquid_rounded,
              size: 38,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
