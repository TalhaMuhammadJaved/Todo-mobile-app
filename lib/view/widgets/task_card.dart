import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../model/todo_model.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String formatDue(DateTime d) {
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final mm = d.minute.toString().padLeft(2, '0');
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  return '${d.day} ${_months[d.month - 1]} ${d.year} · $h12:$mm $ap';
}

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.todo,
    required this.query,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Todo todo;
  final String query;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Bolds the part of [text] that matches the search [query].
  Widget _highlighted(String text, TextStyle style, {int? maxLines}) {
    final q = query.trim().toLowerCase();
    final i = q.isEmpty ? -1 : text.toLowerCase().indexOf(q);
    if (i < 0) {
      return Text(text, style: style, maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis);
    }
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, i)),
          TextSpan(
            text: text.substring(i, i + q.length),
            style: const TextStyle(
              backgroundColor: Color(0x559B82C6),
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(text: text.substring(i + q.length)),
        ],
      ),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }

  @override
  Widget build(BuildContext context) {
    final done = todo.isCompleted;
    final due = todo.dateTime;
    final overdue = !done && due != null && due.isBefore(DateTime.now());
    final chipColor = overdue ? const Color(0xFFFF6B6B) : AppColors.fabColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: AppColors.taskCardBgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: done
              ? AppColors.taskCardBorderColor.withValues(alpha: 0.35)
              : AppColors.taskCardBorderColor,
          width: 1.4,
        ),
        boxShadow: done
            ? null
            : [
                BoxShadow(
                  color: AppColors.appbarColor.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            shape: const CircleBorder(),
            checkColor: AppColors.bgColor,
            activeColor: AppColors.activeCheckboxColor,
            side: const BorderSide(color: AppColors.inactiveCheckboxBorderColor, width: 1.6),
            value: done,
            onChanged: (v) => onToggle(v ?? false),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 9, right: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _highlighted(
                    todo.title,
                    TextStyle(
                      color: done ? AppColors.completedText : AppColors.primaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      decoration: done ? TextDecoration.lineThrough : null,
                      decorationColor: AppColors.primaryText.withValues(alpha: 0.5),
                    ),
                  ),
                  if (todo.description != null) ...[
                    const SizedBox(height: 4),
                    _highlighted(
                      todo.description!,
                      TextStyle(
                        color: done ? AppColors.completedText : AppColors.secondaryText,
                        fontSize: 14.5,
                        height: 1.3,
                      ),
                      maxLines: 3,
                    ),
                  ],
                  if (due != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: chipColor.withValues(alpha: done ? 0.08 : 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            overdue ? Icons.warning_amber_rounded : Icons.schedule_rounded,
                            size: 14,
                            color: done ? AppColors.completedText : chipColor,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              overdue ? 'Overdue · ${formatDue(due)}' : formatDue(due),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: done ? AppColors.completedText : chipColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Column(
            children: [
              IconButton(
                tooltip: 'Edit',
                visualDensity: VisualDensity.compact,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 22, color: AppColors.fabColor),
              ),
              IconButton(
                tooltip: 'Delete',
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 22, color: Color(0xFFFF6B6B)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
