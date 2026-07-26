import 'package:expend/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum AppDateTimePickerMode { date, time }

class AppDateTimePickerSheet extends StatefulWidget {
  final AppDateTimePickerMode mode;
  final DateTime initialDateTime;
  final ValueChanged<DateTime> onDateTimeSelected;

  const AppDateTimePickerSheet({
    super.key,
    required this.mode,
    required this.initialDateTime,
    required this.onDateTimeSelected,
  });

  static void show({
    required BuildContext context,
    required AppDateTimePickerMode mode,
    required DateTime initialDateTime,
    required ValueChanged<DateTime> onDateTimeSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return AppDateTimePickerSheet(
          mode: mode,
          initialDateTime: initialDateTime,
          onDateTimeSelected: onDateTimeSelected,
        );
      },
    );
  }

  @override
  State<AppDateTimePickerSheet> createState() => _AppDateTimePickerSheetState();
}

class _AppDateTimePickerSheetState extends State<AppDateTimePickerSheet> {
  late DateTime _currentTempDateTime;

  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;
  late FixedExtentScrollController _periodController;

  final List<String> _months = [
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

  @override
  void initState() {
    super.initState();
    _currentTempDateTime = widget.initialDateTime;

    if (widget.mode == AppDateTimePickerMode.time) {
      final int hour24 = _currentTempDateTime.hour;
      final int hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
      final int periodIndex = hour24 >= 12 ? 1 : 0;
      _hourController = FixedExtentScrollController(initialItem: hour12 - 1);
      _minuteController = FixedExtentScrollController(
        initialItem: _currentTempDateTime.minute,
      );
      _periodController = FixedExtentScrollController(initialItem: periodIndex);
    }
  }

  @override
  void dispose() {
    if (widget.mode == AppDateTimePickerMode.time) {
      _hourController.dispose();
      _minuteController.dispose();
      _periodController.dispose();
    }
    super.dispose();
  }

  int _getDaysInMonth(int month, int year) {
    if (month == 2) {
      final bool isLeap =
          (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
      return isLeap ? 29 : 28;
    }
    const days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    return days[month - 1];
  }

  void _prevMonth() {
    HapticFeedback.lightImpact();
    setState(() {
      int newMonth = _currentTempDateTime.month - 1;
      int newYear = _currentTempDateTime.year;
      if (newMonth < 1) {
        newMonth = 12;
        newYear--;
      }
      final maxDays = _getDaysInMonth(newMonth, newYear);
      final newDay = _currentTempDateTime.day > maxDays
          ? maxDays
          : _currentTempDateTime.day;
      _currentTempDateTime = DateTime(
        newYear,
        newMonth,
        newDay,
        _currentTempDateTime.hour,
        _currentTempDateTime.minute,
      );
    });
  }

  void _nextMonth() {
    HapticFeedback.lightImpact();
    setState(() {
      int newMonth = _currentTempDateTime.month + 1;
      int newYear = _currentTempDateTime.year;
      if (newMonth > 12) {
        newMonth = 1;
        newYear++;
      }
      final maxDays = _getDaysInMonth(newMonth, newYear);
      final newDay = _currentTempDateTime.day > maxDays
          ? maxDays
          : _currentTempDateTime.day;
      _currentTempDateTime = DateTime(
        newYear,
        newMonth,
        newDay,
        _currentTempDateTime.hour,
        _currentTempDateTime.minute,
      );
    });
  }

  void _showYearPickerSelector() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      builder: (context) {
        final currentYear = DateTime.now().year;
        final years = List.generate(30, (index) => (currentYear - 15) + index);
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          height: 250,
          child: Column(
            children: [
              const Text(
                'Select Year',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: years.length,
                  itemBuilder: (context, index) {
                    final y = years[index];
                    final isSelected = y == _currentTempDateTime.year;
                    return ListTile(
                      title: Text(
                        '$y',
                        style: TextStyle(
                          color: isSelected ? Colors.green : Colors.white60,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      onTap: () {
                        setState(() {
                          final maxDays = _getDaysInMonth(
                            _currentTempDateTime.month,
                            y,
                          );
                          final day = _currentTempDateTime.day > maxDays
                              ? maxDays
                              : _currentTempDateTime.day;
                          _currentTempDateTime = DateTime(
                            y,
                            _currentTempDateTime.month,
                            day,
                            _currentTempDateTime.hour,
                            _currentTempDateTime.minute,
                          );
                        });
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onSave() {
    HapticFeedback.mediumImpact();
    DateTime finalResult = _currentTempDateTime;

    if (widget.mode == AppDateTimePickerMode.time) {
      int selectedHour = _hourController.selectedItem + 1;
      int selectedMinute = _minuteController.selectedItem;
      int periodIndex = _periodController.selectedItem;

      int hour24 = selectedHour;
      if (periodIndex == 1 && hour24 < 12) {
        hour24 += 12;
      } else if (periodIndex == 0 && hour24 == 12) {
        hour24 = 0;
      }

      finalResult = DateTime(
        _currentTempDateTime.year,
        _currentTempDateTime.month,
        _currentTempDateTime.day,
        hour24,
        selectedMinute,
      );
    }

    widget.onDateTimeSelected(finalResult);
    Navigator.of(context).pop();
  }

  Widget _buildBottomActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _onSave,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2E3D),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    final year = _currentTempDateTime.year;
    final month = _currentTempDateTime.month;
    final selectedDay = _currentTempDateTime.day;

    final firstDayOfMonth = DateTime(year, month, 1);
    final weekdayOfFirst = firstDayOfMonth.weekday;
    final int offset = weekdayOfFirst == 7 ? 0 : weekdayOfFirst;

    final totalDays = _getDaysInMonth(month, year);
    final totalCells = offset + totalDays;
    final rowsCount = (totalCells / 7).ceil();

    final List<String> weekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Select Date',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Row(
              children: [
                GestureDetector(
                  onTap: _showYearPickerSelector,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '$year',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                GestureDetector(
                  onTap: _prevMonth,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white70,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                GestureDetector(
                  onTap: _nextMonth,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white70,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),

        Center(
          child: Text(
            '${_months[month - 1]} $year',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: weekdays.map((day) {
            return Expanded(
              child: Center(
                child: Text(
                  day,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),

        ...List.generate(rowsCount, (rowIndex) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (colIndex) {
                final cellIndex = rowIndex * 7 + colIndex;
                if (cellIndex < offset || cellIndex >= totalCells) {
                  return const Expanded(child: SizedBox());
                }
                final dayNum = cellIndex - offset + 1;
                final isSelected = dayNum == selectedDay;

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() {
                        _currentTempDateTime = DateTime(
                          year,
                          month,
                          dayNum,
                          _currentTempDateTime.hour,
                          _currentTempDateTime.minute,
                        );
                      });
                    },
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF2A2E3D)
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$dayNum',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.8),
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTimeWheelPicker({
    required FixedExtentScrollController controller,
    required int itemCount,
    required ValueChanged<int> onSelectedItemChanged,
    required Widget Function(int, bool) itemBuilder,
  }) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 44,
      perspective: 0.003,
      diameterRatio: 1.1,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: (index) {
        HapticFeedback.selectionClick();
        setState(() {});
        onSelectedItemChanged(index);
      },
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: itemCount,
        builder: (context, index) {
          final isSelected = controller.selectedItem == index;
          return Center(child: itemBuilder(index, isSelected));
        },
      ),
    );
  }

  Widget _buildTimePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Select Time',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 32),

        SizedBox(
          height: 180,
          child: Stack(
            children: [
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 56,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 14,
                      alignment: Alignment.center,
                      child: const Text(
                        ':',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    Container(
                      width: 56,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 16),

                    Container(
                      width: 64,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 56,
                    child: _buildTimeWheelPicker(
                      controller: _hourController,
                      itemCount: 12,
                      onSelectedItemChanged: (index) {},
                      itemBuilder: (index, isSelected) {
                        return Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.3),
                            fontSize: 18,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),

                  const SizedBox(width: 14),
                  const SizedBox(width: 8),

                  SizedBox(
                    width: 56,
                    child: _buildTimeWheelPicker(
                      controller: _minuteController,
                      itemCount: 60,
                      onSelectedItemChanged: (index) {},
                      itemBuilder: (index, isSelected) {
                        return Text(
                          index.toString().padLeft(2, '0'),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.3),
                            fontSize: 18,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),

                  SizedBox(
                    width: 64,
                    child: _buildTimeWheelPicker(
                      controller: _periodController,
                      itemCount: 2,
                      onSelectedItemChanged: (index) {},
                      itemBuilder: (index, isSelected) {
                        final text = index == 0 ? 'AM' : 'PM';
                        return Text(
                          text,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.3),
                            fontSize: 16,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: MediaQuery.of(context).padding.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: AppColor.CARD_BACKGROUND_COLOR,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          if (widget.mode == AppDateTimePickerMode.date)
            _buildDatePicker()
          else
            _buildTimePicker(),
          const SizedBox(height: 24),

          _buildBottomActions(),
        ],
      ),
    );
  }
}
