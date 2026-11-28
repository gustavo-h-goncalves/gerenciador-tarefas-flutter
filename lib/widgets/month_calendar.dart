import 'package:flutter/material.dart';

class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.selectedDate,
    required this.taskDates,
    required this.onDateSelected,
  });

  final DateTime selectedDate;
  final List<DateTime> taskDates;
  final ValueChanged<DateTime> onDateSelected;

  bool _hasTask(DateTime date) {
    return taskDates.any(
      (taskDate) =>
          taskDate.year == date.year &&
          taskDate.month == date.month &&
          taskDate.day == date.day,
    );
  }

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final today = DateTime.now();

    final firstDay = DateTime(selectedDate.year, selectedDate.month, 1);
    final daysInMonth = DateTime(
      selectedDate.year,
      selectedDate.month + 1,
      0,
    ).day;

    final leadingSpaces = firstDay.weekday - 1;
    final monthName = _monthName(selectedDate.month);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFF263B59)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mês anterior',
                  onPressed: () => onDateSelected(
                    DateTime(selectedDate.year, selectedDate.month - 1, 1),
                  ),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    '$monthName ${selectedDate.year}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE8F0FF),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Próximo mês',
                  onPressed: () => onDateSelected(
                    DateTime(selectedDate.year, selectedDate.month + 1, 1),
                  ),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom']
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: const Color(0xFF9BAFCB),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),

            const SizedBox(height: 12),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: leadingSpaces + daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (context, index) {
                if (index < leadingSpaces) {
                  return const SizedBox.shrink();
                }

                final day = index - leadingSpaces + 1;
                final date = DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  day,
                );

                final isSelected = _isSameDay(date, selectedDate);
                final isToday = _isSameDay(date, today);
                final hasTask = _hasTask(date);

                return Semantics(
                  button: true,
                  selected: isSelected,
                  label:
                      '$day de $monthName'
                      '${hasTask ? ', possui tarefas' : ''}'
                      '${isToday ? ', hoje' : ''}',
                  child: InkWell(
                    onTap: () => onDateSelected(date),
                    borderRadius: BorderRadius.circular(14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryColor
                                : Colors.transparent,
                            shape: BoxShape.circle,
                            border: isToday && !isSelected
                                ? Border.all(color: primaryColor, width: 1.5)
                                : null,
                          ),
                          child: Text(
                            '$day',
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFFE8F0FF),
                              fontWeight: isSelected || isToday
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),

                        const SizedBox(height: 3),

                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: hasTask ? primaryColor : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  'Dia com tarefas',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF9BAFCB),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];

    return months[month - 1];
  }
}
