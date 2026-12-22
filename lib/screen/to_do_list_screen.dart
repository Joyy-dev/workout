import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout/model/workout.dart';
import 'package:workout/provider/workout_provider.dart';
import 'package:workout/screen/workout_detail_screen.dart';

class _ScheduledWorkout {
  final String id;
  final String title;
  final String time;
  final String category;
  final bool isDone;
  final String? workoutId;

  const _ScheduledWorkout({
    required this.id,
    required this.title,
    required this.time,
    required this.category,
    this.isDone = false,
    this.workoutId,
  });

  _ScheduledWorkout copyWith({bool? isDone}) {
    return _ScheduledWorkout(
      id: id,
      title: title,
      time: time,
      category: category,
      isDone: isDone ?? this.isDone,
      workoutId: workoutId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'time': time,
        'category': category,
        'isDone': isDone,
        'workoutId': workoutId,
      };

  factory _ScheduledWorkout.fromJson(Map<String, dynamic> json) {
    return _ScheduledWorkout(
      id: json['id'] as String,
      title: json['title'] as String,
      time: json['time'] as String,
      category: (json['category'] as String?) ?? 'Workout',
      isDone: (json['isDone'] as bool?) ?? false,
      workoutId: json['workoutId'] as String?,
    );
  }
}

class ToDoListScreen extends StatefulWidget {
  const ToDoListScreen({super.key});

  @override
  State<ToDoListScreen> createState() => _ToDoListScreenState();
}

class _ToDoListScreenState extends State<ToDoListScreen> {
  static const String _storageKey = 'calendar_scheduled_workouts_v1';
  static const Color _primaryColor = Color(0xFF12005F);
  static const Color _bgColor = Color(0xFFD4D4D4);

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _weekdayShort = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  Map<String, List<_ScheduledWorkout>> _eventsByDate = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _focusedMonth = DateTime(now.year, now.month);
    _loadEvents();
  }

  String _dateKey(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  Future<void> _loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    final loaded = <String, List<_ScheduledWorkout>>{};

    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      decoded.forEach((key, value) {
        final list = (value as List<dynamic>)
            .map((e) => _ScheduledWorkout.fromJson(e as Map<String, dynamic>))
            .toList();
        if (list.isNotEmpty) {
          loaded[key] = list;
        }
      });
    }

    if (!mounted) return;
    setState(() {
      _eventsByDate = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      _eventsByDate.map(
        (key, list) => MapEntry(key, list.map((e) => e.toJson()).toList()),
      ),
    );
    await prefs.setString(_storageKey, encoded);
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    });
  }

  void _jumpToToday() {
    final now = DateTime.now();
    setState(() {
      _selectedDate = DateTime(now.year, now.month, now.day);
      _focusedMonth = DateTime(now.year, now.month);
    });
  }

  void _toggleDone(String dateKey, String id) {
    setState(() {
      final list = _eventsByDate[dateKey];
      if (list == null) return;
      _eventsByDate[dateKey] = list
          .map((item) => item.id == id ? item.copyWith(isDone: !item.isDone) : item)
          .toList();
    });
    _saveEvents();
  }

  void _deleteEvent(String dateKey, String id) {
    setState(() {
      final list = _eventsByDate[dateKey];
      if (list == null) return;
      final updated = list.where((item) => item.id != id).toList();
      if (updated.isEmpty) {
        _eventsByDate.remove(dateKey);
      } else {
        _eventsByDate[dateKey] = updated;
      }
    });
    _saveEvents();
  }

  Future<void> _openAddWorkoutSheet(List<Workout> availableWorkouts) async {
    final titleController = TextEditingController();
    TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);
    Workout? pickedWorkout;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Schedule for ${_formatReadableDate(_selectedDate)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Quick Pick Workout',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: availableWorkouts.map((workout) {
                        final isSelected = pickedWorkout?.id == workout.id;
                        return ChoiceChip(
                          label: Text(workout.title),
                          selected: isSelected,
                          selectedColor: _primaryColor,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) {
                            setModalState(() {
                              pickedWorkout = workout;
                              titleController.text = workout.title;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: 'Workout or Goal Title',
                        hintText: 'e.g. Morning Run or Upper Body',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (_) {
                        if (pickedWorkout != null &&
                            titleController.text.trim() != pickedWorkout!.title) {
                          setModalState(() {
                            pickedWorkout = null;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                        );
                        if (picked != null) {
                          setModalState(() {
                            selectedTime = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  color: _primaryColor,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Time: ${selectedTime.format(context)}',
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ],
                            ),
                            const Text(
                              'Change',
                              style: TextStyle(
                                color: _primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          final title = titleController.text.trim();
                          if (title.isEmpty) return;

                          final key = _dateKey(_selectedDate);
                          final newItem = _ScheduledWorkout(
                            id: DateTime.now().microsecondsSinceEpoch.toString(),
                            title: title,
                            time: selectedTime.format(context),
                            category: pickedWorkout?.category ?? 'Custom',
                            workoutId: pickedWorkout?.id,
                          );

                          setState(() {
                            final current = _eventsByDate[key] ?? [];
                            _eventsByDate[key] = [...current, newItem];
                          });
                          _saveEvents();
                          Navigator.of(sheetContext).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Text(
                          'Add to Calendar',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatReadableDate(DateTime date) {
    final month = _monthNames[date.month - 1].substring(0, 3);
    return '$month ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final availableWorkouts = Provider.of<Pleasure>(context).execise;
    final selectedKey = _dateKey(_selectedDate);
    final selectedEvents = _eventsByDate[selectedKey] ?? [];
    final completedCount = selectedEvents.where((e) => e.isDone).length;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Workout Calendar',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Plan and track your daily sessions',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: _jumpToToday,
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text(
                            'Today',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildCalendarCard(),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatReadableDate(_selectedDate),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              selectedEvents.isEmpty
                                  ? 'No workouts scheduled'
                                  : '$completedCount of ${selectedEvents.length} completed',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          onPressed: () =>
                              _openAddWorkoutSheet(availableWorkouts),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (selectedEvents.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.event_available_outlined,
                              size: 40,
                              color: _primaryColor,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Nothing planned for this day yet.',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Tap Add to schedule a workout.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: selectedEvents.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = selectedEvents[index];
                          final matchedWorkout = item.workoutId == null
                              ? null
                              : availableWorkouts
                                  .where((w) => w.id == item.workoutId)
                                  .firstOrNull;

                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () =>
                                      _toggleDone(selectedKey, item.id),
                                  icon: Icon(
                                    item.isDone
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color:
                                        item.isDone ? Colors.green : _primaryColor,
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: matchedWorkout == null
                                        ? () => _toggleDone(selectedKey, item.id)
                                        : () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    WorkoutDetailScreen(
                                                  workout: matchedWorkout,
                                                ),
                                              ),
                                            );
                                          },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            decoration: item.isDone
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: item.isDone
                                                ? Colors.grey
                                                : Colors.black,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Text(
                                              item.time,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black54,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFECE9F7),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                item.category,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: _primaryColor,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _deleteEvent(selectedKey, item.id),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCalendarCard() {
    final firstDayOfMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth =
        DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final leadingEmptyDays = firstDayOfMonth.weekday - 1;
    final totalCells = leadingEmptyDays + daysInMonth;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${_monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: _weekdayShort
                .map(
                  (day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (context, index) {
              if (index < leadingEmptyDays) {
                return const SizedBox.shrink();
              }

              final dayNumber = index - leadingEmptyDays + 1;
              final cellDate = DateTime(
                _focusedMonth.year,
                _focusedMonth.month,
                dayNumber,
              );
              final isSelected = cellDate == _selectedDate;
              final isToday = cellDate == today;
              final events = _eventsByDate[_dateKey(cellDate)] ?? [];
              final hasEvents = events.isNotEmpty;
              final allDone =
                  hasEvents && events.every((element) => element.isDone);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDate = cellDate;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? _primaryColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: isToday && !isSelected
                        ? Border.all(color: _primaryColor, width: 1.5)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected || isToday
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (hasEvents)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? Colors.white
                                : (allDone ? Colors.green : _primaryColor),
                          ),
                        )
                      else
                        const SizedBox(height: 6),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
