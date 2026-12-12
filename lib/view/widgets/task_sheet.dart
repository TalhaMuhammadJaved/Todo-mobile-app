import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/app_colors.dart';
import '../../model/todo_model.dart';

/// What the user entered in the add/edit sheet.
typedef TaskInput = ({String title, String? description, DateTime dateTime});

/// Opens the add/edit bottom sheet. Pass [existing] to edit a task.
/// Returns null when dismissed.
Future<TaskInput?> showTaskSheet(BuildContext context, {Todo? existing}) {
  return showModalBottomSheet<TaskInput>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.bottomSheetBgColor,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _TaskSheet(existing: existing),
  );
}

class _TaskSheet extends StatefulWidget {
  const _TaskSheet({this.existing});
  final Todo? existing;

  @override
  State<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<_TaskSheet> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existing?.title ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existing?.description ?? '',
  );
  late DateTime _date;
  late TimeOfDay _time;
  String? _titleError;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.existing?.dateTime ?? DateTime.now();
    _date = DateTime(initial.year, initial.month, initial.day);
    _time = TimeOfDay(hour: initial.hour, minute: initial.minute);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final earliest = DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      // Editing an overdue task must still be able to show its old date.
      firstDate: _date.isBefore(earliest) ? _date : earliest,
      lastDate: DateTime(3000),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Title is required');
      return;
    }
    final desc = _description.text.trim();
    Navigator.pop<TaskInput>(context, (
      title: title,
      description: desc.isEmpty ? null : desc,
      dateTime: DateTime(
        _date.year,
        _date.month,
        _date.day,
        _time.hour,
        _time.minute,
      ),
    ));
  }

  InputDecoration _decoration(String label, String hint, {String? error}) {
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c, width: w),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: error,
      filled: true,
      fillColor: AppColors.inputFieldBgColor,
      labelStyle: TextStyle(
        color: AppColors.primaryText.withValues(alpha: 0.6),
      ),
      hintStyle: const TextStyle(color: AppColors.inputHintTextColor),
      enabledBorder: border(
        AppColors.taskCardBorderColor.withValues(alpha: 0.7),
        1,
      ),
      focusedBorder: border(AppColors.fabColor, 2),
      errorBorder: border(AppColors.cancelIconColor, 1),
      focusedErrorBorder: border(AppColors.cancelIconColor, 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _isEdit ? 'Edit Task' : 'New Task',
                style: GoogleFonts.acme(
                  color: AppColors.primaryText,
                  fontSize: 26,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _title,
            autofocus: !_isEdit,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            style: const TextStyle(color: AppColors.primaryText),
            onChanged: (_) {
              if (_titleError != null) setState(() => _titleError = null);
            },
            decoration: _decoration(
              'TITLE',
              'Enter task title',
              error: _titleError,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _description,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.newline,
            style: const TextStyle(color: AppColors.primaryText),
            decoration: _decoration(
              'DESCRIPTION',
              'Enter description (optional)',
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _PickerButton(
                  icon: Icons.calendar_month_outlined,
                  label: '${_date.day}/${_date.month}/${_date.year}',
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PickerButton(
                  icon: Icons.schedule_outlined,
                  label: _time.format(context),
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryBtnColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                _isEdit ? 'SAVE CHANGES' : 'ADD TASK',
                style: GoogleFonts.acme(
                  color: AppColors.primaryBtnTextColor,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerButton extends StatelessWidget {
  const _PickerButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20, color: AppColors.fabColor),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: const TextStyle(color: AppColors.primaryText),
        ),
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        side: BorderSide(color: AppColors.taskCardBorderColor.withValues(alpha: 0.7)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: AppColors.inputFieldBgColor,
      ),
    );
  }
}
