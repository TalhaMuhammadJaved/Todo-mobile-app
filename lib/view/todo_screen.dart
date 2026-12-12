import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../model/todo_model.dart';
import '../services/todo_storage.dart';
import 'widgets/task_card.dart';
import 'widgets/task_sheet.dart';

enum _Filter { all, pending, done }

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key, required this.userEmailKey});

  final String userEmailKey;

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  late final TodoStorage _storage = TodoStorage(widget.userEmailKey);
  final TextEditingController _searchController = TextEditingController();

  List<Todo> _tasks = [];
  bool _loading = true;
  String _query = '';
  _Filter _filter = _Filter.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- storage

  Future<void> _load() async {
    final todos = await _storage.load();
    if (!mounted) return;
    setState(() {
      _tasks = todos;
      _loading = false;
    });
  }

  Future<void> _persist() => _storage.save(_tasks);

  // ---------------------------------------------------------------- actions

  Future<void> _addTask() async {
    final input = await showTaskSheet(context);
    if (input == null || !mounted) return;
    setState(() {
      _tasks.add(
        Todo(
          title: input.title,
          description: input.description,
          dateTime: input.dateTime,
        ),
      );
    });
    await _persist();
    _toast('Task added');
  }

  Future<void> _editTask(Todo todo) async {
    final input = await showTaskSheet(context, existing: todo);
    if (input == null || !mounted) return;
    setState(() {
      todo.title = input.title;
      todo.description = input.description;
      todo.dateTime = input.dateTime;
    });
    await _persist();
    _toast('Task updated');
  }

  Future<void> _toggle(Todo todo, bool value) async {
    setState(() => todo.isCompleted = value);
    await _persist();
  }

  Future<void> _deleteTask(Todo todo) async {
    final index = _tasks.indexWhere((t) => t.id == todo.id);
    if (index < 0) return;
    setState(() => _tasks.removeAt(index));
    await _persist();
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.bottomSheetBgColor,
        content: const Text('Task deleted', style: TextStyle(color: AppColors.primaryText)),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: AppColors.fabColor,
          onPressed: () async {
            if (!mounted) return;
            setState(() => _tasks.insert(math.min(index, _tasks.length), todo));
            await _persist();
          },
        ),
      ),
    );
  }

  void _toast(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.activeCheckboxColor,
        duration: const Duration(seconds: 2),
        content: Text(message, style: GoogleFonts.robotoSerif(color: AppColors.primaryText, fontSize: 16)),
      ),
    );
  }

  // ----------------------------------------------------------------- search

  List<Todo> get _visible {
    final q = _query.trim().toLowerCase();
    return _tasks.where((t) {
      if (_filter == _Filter.pending && t.isCompleted) return false;
      if (_filter == _Filter.done && !t.isCompleted) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          (t.description ?? '').toLowerCase().contains(q);
    }).toList();
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.appbarColor,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.appbarColor, Color(0xFF2E1B5C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text('My Tasks', style: GoogleFonts.acme(fontSize: 26, color: AppColors.primaryText)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        backgroundColor: AppColors.fabColor,
        foregroundColor: AppColors.fabIconColor,
        onPressed: _addTask,
        icon: const Icon(Icons.add_rounded),
        label: Text('New task', style: GoogleFonts.acme(fontSize: 17)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.fabColor))
          : LayoutBuilder(
              builder: (context, box) {
                final hPad = box.maxWidth < 400 ? 12.0 : 20.0;
                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 4),
                          child: _searchAndFilters(),
                        ),
                        Expanded(child: _list(hPad, box.maxWidth)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _searchAndFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _query = v),
          textInputAction: TextInputAction.search,
          style: const TextStyle(color: AppColors.primaryText),
          cursorColor: AppColors.fabColor,
          decoration: InputDecoration(
            hintText: 'Search tasks',
            hintStyle: const TextStyle(color: AppColors.inputHintTextColor),
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.inputHintTextColor),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close_rounded, color: AppColors.secondaryText),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
            filled: true,
            fillColor: AppColors.taskCardBgColor,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.taskCardBorderColor.withValues(alpha: 0.7)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.fabColor, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final f in _Filter.values) ...[
                ChoiceChip(
                  label: Text(switch (f) {
                    _Filter.all => 'All',
                    _Filter.pending => 'Pending',
                    _Filter.done => 'Done',
                  }),
                  selected: _filter == f,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _filter = f),
                  labelStyle: TextStyle(color: _filter == f ? AppColors.primaryText : AppColors.secondaryText),
                  selectedColor: AppColors.appbarColor,
                  backgroundColor: AppColors.taskCardBgColor,
                  side: BorderSide(color: AppColors.taskCardBorderColor.withValues(alpha: 0.6)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _list(double hPad, double width) {
    final items = _visible;
    final showProgress = _tasks.isNotEmpty;

    // Empty states: nothing saved yet, or nothing matches the search/filter.
    if (items.isEmpty) {
      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 100),
        children: [
          if (showProgress) _progressCard(),
          _emptyState(width),
        ],
      );
    }

    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 100), // room for the FAB
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i == 0) return _progressCard();
        final todo = items[i - 1];
        return Dismissible(
          key: ValueKey(todo.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            decoration: BoxDecoration(
              color: AppColors.cancelIconColor.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
          ),
          onDismissed: (_) => _deleteTask(todo),
          child: TaskCard(
            todo: todo,
            query: _query,
            onToggle: (v) => _toggle(todo, v),
            onEdit: () => _editTask(todo),
            onDelete: () => _deleteTask(todo),
          ),
        );
      },
    );
  }

  Widget _progressCard() {
    final total = _tasks.length;
    final done = _tasks.where((t) => t.isCompleted).length;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4B2E83), Color(0xFF2E1B5C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('$done of $total completed', style: const TextStyle(color: AppColors.primaryText, fontSize: 16, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text('${(total == 0 ? 0 : done * 100 / total).round()}%', style: const TextStyle(color: AppColors.fabColor, fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              color: AppColors.activeCheckboxColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(double width) {
    final searching = _query.trim().isNotEmpty;
    final String title;
    final String subtitle;
    if (_tasks.isEmpty) {
      title = 'No tasks yet';
      subtitle = 'Tap "New task" to add your first one.';
    } else if (searching) {
      title = 'No results for "${_query.trim()}"';
      subtitle = 'Try a different keyword.';
    } else {
      title = 'Nothing here';
      subtitle = 'No ${_filter == _Filter.done ? 'completed' : 'pending'} tasks.';
    }

    final size = math.min(width * 0.7, 300.0);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          Lottie.asset(
            AppAssets.noDataAnimation,
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(Icons.search_off_rounded, size: size * 0.5, color: AppColors.completedText),
          ),
          Text(title, textAlign: TextAlign.center, style: GoogleFonts.acme(color: AppColors.primaryText, fontSize: 22)),
          const SizedBox(height: 6),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.secondaryText, fontSize: 15)),
        ],
      ),
    );
  }
}
