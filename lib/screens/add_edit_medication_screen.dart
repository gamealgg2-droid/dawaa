import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/medication.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class AddEditMedicationScreen extends StatefulWidget {
  final Medication? existingMedication;

  const AddEditMedicationScreen({super.key, this.existingMedication});

  @override
  State<AddEditMedicationScreen> createState() =>
      _AddEditMedicationScreenState();
}

class _AddEditMedicationScreenState extends State<AddEditMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _doseController;
  late final TextEditingController _notesController;
  late final TextEditingController _intervalHoursController;
  late final TextEditingController _durationDaysController;

  String? _imagePath;
  late RecurrenceType _recurrenceType;
  late DateTime _startDate;
  late TimeOfDay _startTime;
  late List<int> _selectedWeekdays;
  bool _saving = false;

  bool get _isEditing => widget.existingMedication != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingMedication;
    final now = DateTime.now();

    _nameController = TextEditingController(text: existing?.name ?? '');
    _doseController = TextEditingController(text: existing?.dose ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _intervalHoursController = TextEditingController(
      text: (existing?.intervalHours ?? 8).toString(),
    );
    _durationDaysController = TextEditingController(
      text: existing?.durationDays?.toString() ?? '',
    );

    _imagePath = existing?.imagePath;
    _recurrenceType = existing?.recurrenceType ?? RecurrenceType.dailyAtTime;

    final start = existing?.startDateTime ??
        DateTime(now.year, now.month, now.day, now.hour, (now.minute + 5) % 60);
    _startDate = DateTime(start.year, start.month, start.day);
    _startTime = TimeOfDay(hour: start.hour, minute: start.minute);
    _selectedWeekdays = existing?.weekdays.isNotEmpty == true
        ? List<int>.from(existing!.weekdays)
        : [DateTime.saturday, DateTime.monday, DateTime.wednesday];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _notesController.dispose();
    _intervalHoursController.dispose();
    _durationDaysController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() => _imagePath = file.path);
      }
    } catch (_) {}
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null && mounted) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null && mounted) {
      setState(() => _startTime = picked);
    }
  }

  String _recurrenceLabel(AppStrings s, RecurrenceType type) {
    switch (type) {
      case RecurrenceType.dailyAtTime:
        return s.recDaily;
      case RecurrenceType.every24Hours:
        return s.recEvery24;
      case RecurrenceType.everyNHours:
        return s.recEveryNHours;
      case RecurrenceType.everyOtherDay:
        return s.recEveryOtherDay;
      case RecurrenceType.specificDaysOfWeek:
        return s.recSpecificDays;
      case RecurrenceType.once:
        return s.recOnce;
      case RecurrenceType.limitedDuration:
        return s.recLimitedDuration;
    }
  }

  Future<void> _save() async {
    final state = context.read<AppState>();
    final strings = state.strings;

    if (!_formKey.currentState!.validate()) return;

    if (_recurrenceType == RecurrenceType.specificDaysOfWeek &&
        _selectedWeekdays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.pickDaysHint)),
      );
      return;
    }

    int? intervalHours;
    if (_recurrenceType == RecurrenceType.everyNHours) {
      intervalHours =
          int.tryParse(_intervalHoursController.text.trim())?.clamp(1, 168) ?? 8;
    }

    int? durationDays = int.tryParse(_durationDaysController.text.trim());
    if (_recurrenceType == RecurrenceType.limitedDuration &&
        (durationDays == null || durationDays <= 0)) {
      durationDays = 7;
    }

    final startDateTime = DateTime(
      _startDate.year,
      _startDate.month,
      _startDate.day,
      _startTime.hour,
      _startTime.minute,
    );

    final med = Medication(
      id: widget.existingMedication?.id,
      name: _nameController.text.trim(),
      dose: _doseController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      imagePath: _imagePath,
      recurrenceType: _recurrenceType,
      startDateTime: startDateTime,
      intervalHours: intervalHours,
      weekdays: _recurrenceType == RecurrenceType.specificDaysOfWeek
          ? _selectedWeekdays
          : const [],
      durationDays: durationDays,
      isActive: true,
      createdAt: widget.existingMedication?.createdAt ?? DateTime.now(),
    );

    setState(() => _saving = true);
    await state.saveMedication(med);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(strings.savedMsg)),
    );
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final state = context.read<AppState>();
    final strings = state.strings;
    final id = widget.existingMedication?.id;
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.confirmDeleteTitle),
        content: Text(strings.confirmDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerRed,
              minimumSize: const Size(100, 44),
            ),
            child: Text(strings.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await state.deleteMedication(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.deletedMsg)),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppState>().strings;
    final dateText =
        DateFormat('yyyy/MM/dd', strings.languageCode).format(_startDate);
    final timeText = _startTime.format(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? strings.editMedication : strings.addMedication),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppTheme.dangerRed, size: 28),
              onPressed: _confirmDelete,
              tooltip: strings.delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
          children: [
            // Medication Name
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                labelText: strings.medName,
                hintText: strings.medNameHint,
                prefixIcon: const Icon(Icons.medication_rounded,
                    color: AppTheme.primaryBlue),
              ),
              validator: (val) => (val == null || val.trim().isEmpty)
                  ? strings.medNameRequired
                  : null,
            ),
            const SizedBox(height: 16),

            // Dose + Quick Presets
            TextFormField(
              controller: _doseController,
              textInputAction: TextInputAction.next,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                labelText: strings.dose,
                hintText: strings.doseHint,
                prefixIcon: const Icon(Icons.local_hospital_rounded,
                    color: AppTheme.primaryBlue),
              ),
              validator: (val) => (val == null || val.trim().isEmpty)
                  ? strings.doseRequired
                  : null,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: strings.dosePresets.map((preset) {
                final selected = _doseController.text.trim() == preset;
                return ChoiceChip(
                  label: Text(
                    preset,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppTheme.textPrimary,
                    ),
                  ),
                  selected: selected,
                  selectedColor: AppTheme.primaryBlue,
                  backgroundColor: AppTheme.surface,
                  onSelected: (_) =>
                      setState(() => _doseController.text = preset),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Optional Notes
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              style: const TextStyle(fontSize: 17),
              decoration: InputDecoration(
                labelText: strings.notes,
                hintText: strings.notesHint,
                prefixIcon: const Icon(Icons.notes_rounded,
                    color: AppTheme.primaryBlue),
              ),
            ),
            const SizedBox(height: 20),

            // Optional Photo
            _SectionCard(
              title: strings.photoLabel,
              child: Column(
                children: [
                  if (_imagePath != null && File(_imagePath!).existsSync()) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(
                        File(_imagePath!),
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: () => setState(() => _imagePath = null),
                      icon: const Icon(Icons.close_rounded,
                          color: AppTheme.dangerRed),
                      label: Text(
                        strings.removePhoto,
                        style: const TextStyle(color: AppTheme.dangerRed),
                      ),
                    ),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_rounded),
                          label: Text(strings.takePhoto),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_rounded),
                          label: Text(strings.pickGallery),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Date & Time
            _SectionCard(
              title: '${strings.startDateLabel} & ${strings.startTimeLabel}',
              child: Row(
                children: [
                  Expanded(
                    child: _PickerButton(
                      icon: Icons.calendar_today_rounded,
                      label: dateText,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PickerButton(
                      icon: Icons.access_time_rounded,
                      label: timeText,
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // All 7 Recurrence Types
            _SectionCard(
              title: strings.recurrenceTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...RecurrenceType.values.map((type) {
                    final selected = _recurrenceType == type;
                    return RadioListTile<RecurrenceType>(
                      contentPadding: EdgeInsets.zero,
                      value: type,
                      groupValue: _recurrenceType,
                      activeColor: AppTheme.primaryBlue,
                      title: Text(
                        _recurrenceLabel(strings, type),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _recurrenceType = val);
                        }
                      },
                    );
                  }),

                  // Extra picker for Every N Hours
                  if (_recurrenceType == RecurrenceType.everyNHours) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [6, 8, 12].map((h) {
                        final isSelected =
                            _intervalHoursController.text.trim() == '$h';
                        return ChoiceChip(
                          label: Text('$h ${strings.hoursUnit}'),
                          selected: isSelected,
                          selectedColor: AppTheme.primaryBlue,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                          onSelected: (_) => setState(
                            () => _intervalHoursController.text = '$h',
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _intervalHoursController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: strings.intervalHoursLabel,
                        suffixText: strings.hoursUnit,
                      ),
                    ),
                  ],

                  // Extra picker for Specific Days of Week
                  if (_recurrenceType ==
                      RecurrenceType.specificDaysOfWeek) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [6, 7, 1, 2, 3, 4, 5].map((day) {
                        final selected = _selectedWeekdays.contains(day);
                        return FilterChip(
                          label: Text(strings.weekdayShort(day)),
                          selected: selected,
                          selectedColor: AppTheme.primaryBlue,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (checked) {
                            setState(() {
                              if (checked) {
                                _selectedWeekdays.add(day);
                              } else {
                                _selectedWeekdays.remove(day);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],

                  // Duration in days (required visually for limitedDuration, optional for others)
                  if (_recurrenceType != RecurrenceType.once) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _durationDaysController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _recurrenceType ==
                                RecurrenceType.limitedDuration
                            ? strings.durationDaysLabel
                            : strings.optionalDuration,
                        hintText: '7',
                        suffixText: strings.daysUnit,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 28),

            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Icon(Icons.check_rounded, size: 26),
              label: Text(strings.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _PickerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: AppTheme.primaryBlueLight,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.primaryBlue, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.primaryBlueDark,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
