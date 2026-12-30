import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_strings.dart';
import '../models/dose_log.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class MedicationCard extends StatelessWidget {
  final TodayDoseItem item;
  final AppStrings strings;
  final VoidCallback onTaken;
  final VoidCallback onSnooze;
  final VoidCallback onSkip;
  final VoidCallback onEdit;

  const MedicationCard({
    super.key,
    required this.item,
    required this.strings,
    required this.onTaken,
    required this.onSnooze,
    required this.onSkip,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final med = item.medication;
    final timeFormat = DateFormat('h:mm a', strings.languageCode);
    final timeText = timeFormat.format(item.scheduledTime);
    final now = DateTime.now();
    final isDueNow = item.status == DoseStatus.pending &&
        !now.isBefore(item.scheduledTime);

    Color badgeColor;
    Color badgeBg;
    String badgeText;
    IconData badgeIcon;

    switch (item.status) {
      case DoseStatus.taken:
        badgeColor = AppTheme.calmGreen;
        badgeBg = AppTheme.calmGreenLight;
        badgeText = strings.statusTaken;
        badgeIcon = Icons.check_circle_rounded;
        break;
      case DoseStatus.late:
        badgeColor = AppTheme.warningAmber;
        badgeBg = AppTheme.warningAmberLight;
        badgeText = strings.statusLate;
        badgeIcon = Icons.schedule_rounded;
        break;
      case DoseStatus.missed:
        badgeColor = AppTheme.dangerRed;
        badgeBg = AppTheme.dangerRedLight;
        badgeText = strings.statusMissed;
        badgeIcon = Icons.error_outline_rounded;
        break;
      case DoseStatus.skipped:
        badgeColor = AppTheme.neutralGrey;
        badgeBg = const Color(0xFFEEF2F5);
        badgeText = strings.statusSkipped;
        badgeIcon = Icons.skip_next_rounded;
        break;
      case DoseStatus.pending:
        badgeColor = isDueNow ? AppTheme.warningAmber : AppTheme.primaryBlue;
        badgeBg =
            isDueNow ? AppTheme.warningAmberLight : AppTheme.primaryBlueLight;
        badgeText = isDueNow ? strings.statusDue : strings.statusPending;
        badgeIcon = isDueNow
            ? Icons.notifications_active_rounded
            : Icons.access_time_rounded;
        break;
    }

    final hasImage =
        med.imagePath != null && File(med.imagePath!).existsSync();

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Photo/Icon + Name/Dose + Time badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: hasImage
                        ? Image.file(
                            File(med.imagePath!),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 60,
                            height: 60,
                            color: AppTheme.primaryBlueLight,
                            child: const Icon(
                              Icons.medication_rounded,
                              color: AppTheme.primaryBlue,
                              size: 32,
                            ),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          med.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          med.dose,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                        if (med.notes != null && med.notes!.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              med.notes!.trim(),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        timeText,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(badgeIcon, size: 15, color: badgeColor),
                            const SizedBox(width: 4),
                            Text(
                              badgeText,
                              style: TextStyle(
                                color: badgeColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Action buttons for pending or missed doses
              if (item.status == DoseStatus.pending ||
                  item.status == DoseStatus.missed) ...[
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppTheme.border),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onTaken,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.calmGreen,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 24),
                    label: Text(strings.actionTaken),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onSnooze,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                        ),
                        icon: const Icon(Icons.snooze_rounded, size: 20),
                        label: Text(
                          strings.actionSnooze,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onSkip,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.neutralGrey,
                          side: const BorderSide(color: AppTheme.border, width: 1.5),
                          minimumSize: const Size.fromHeight(46),
                        ),
                        icon: const Icon(Icons.skip_next_rounded, size: 20),
                        label: Text(
                          strings.actionSkip,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
