import 'package:flutter/material.dart';

import '../models/meal_record.dart';
import '../models/menu_models.dart';
import '../theme/app_theme.dart';
import '../widgets/menu_image_view.dart';

class MealCalendarScreen extends StatefulWidget {
  final List<MealRecord> initialRecords;
  final Future<void> Function(String recordId) onDeleteRecord;
  final String? Function(String menuId)? imagePathForMenuId;
  final DateTime? initialFocusedMonth;

  const MealCalendarScreen({
    super.key,
    required this.initialRecords,
    required this.onDeleteRecord,
    this.imagePathForMenuId,
    this.initialFocusedMonth,
  });

  @override
  State<MealCalendarScreen> createState() => _MealCalendarScreenState();
}

class _MealCalendarScreenState extends State<MealCalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  late List<MealRecord> _records;

  @override
  void initState() {
    super.initState();
    final now = widget.initialFocusedMonth ?? DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
    _records = List<MealRecord>.from(widget.initialRecords);
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<MealRecord> _recordsForDay(DateTime day) {
    return _records.where((r) => _isSameDay(r.eatenAt, day)).toList();
  }

  String _formatDateKorean(DateTime dt) {
    return '${dt.year}년 ${dt.month}월 ${dt.day}일';
  }

  String _formatTimeOnly(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _deleteRecord(MealRecord record) async {
    await widget.onDeleteRecord(record.id);
    if (!mounted) return;
    setState(() {
      _records.removeWhere((r) => r.id == record.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${record.menuName} 기록을 삭제했습니다. 추천 제외 조건도 다시 계산됩니다.'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysInMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
      0,
    ).day;
    final firstWeekdayOffset = _focusedMonth.weekday % 7;
    final totalCells = firstWeekdayOffset + daysInMonth;
    final selectedDayRecords = _recordsForDay(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '식사 기록 캘린더',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: ResponsiveContentContainer(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.06),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          key: const Key('calendar-prev-month'),
                          onPressed: () => _changeMonth(-1),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Text(
                          '${_focusedMonth.year}년 ${_focusedMonth.month}월',
                          key: const Key('calendar-month-title'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        IconButton(
                          key: const Key('calendar-next-month'),
                          onPressed: () => _changeMonth(1),
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              '일',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.allergyRed,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text('월', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text('화', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text('수', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text('목', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text('금', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              '토',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.deliveryBlue,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: totalCells,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 4,
                            crossAxisSpacing: 4,
                            mainAxisExtent: 42,
                          ),
                      itemBuilder: (context, index) {
                        if (index < firstWeekdayOffset) {
                          return const SizedBox.shrink();
                        }
                        final dayNum = index - firstWeekdayOffset + 1;
                        final cellDate = DateTime(
                          _focusedMonth.year,
                          _focusedMonth.month,
                          dayNum,
                        );
                        final dayRecords = _recordsForDay(cellDate);
                        final hasHome = dayRecords.any(
                          (r) => r.category == '집밥',
                        );
                        final hasDelivery = dayRecords.any(
                          (r) => r.category == '배달',
                        );
                        final isSelected = _isSameDay(cellDate, _selectedDate);
                        final isToday = _isSameDay(cellDate, today);

                        return InkWell(
                          key: Key('calendar-day-$dayNum'),
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            setState(() {
                              _selectedDate = cellDate;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryOrange.withValues(
                                      alpha: 0.16,
                                    )
                                  : isToday
                                  ? AppTheme.background
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected
                                  ? Border.all(
                                      color: AppTheme.primaryOrange,
                                      width: 1.5,
                                    )
                                  : isToday
                                  ? Border.all(
                                      color: AppTheme.primaryOrange.withValues(
                                        alpha: 0.55,
                                      ),
                                    )
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$dayNum',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected || isToday
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppTheme.primaryOrange
                                        : AppTheme.textPrimary,
                                  ),
                                ),
                                if (hasHome || hasDelivery)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (hasHome)
                                          Container(
                                            width: 5,
                                            height: 5,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 1,
                                            ),
                                            decoration: const BoxDecoration(
                                              color: AppTheme.primaryOrange,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        if (hasDelivery)
                                          Container(
                                            width: 5,
                                            height: 5,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 1,
                                            ),
                                            decoration: const BoxDecoration(
                                              color: AppTheme.deliveryBlue,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryOrange,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text('집밥', style: TextStyle(fontSize: 11)),
                        const SizedBox(width: 12),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.deliveryBlue,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text('배달', style: TextStyle(fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${_formatDateKorean(_selectedDate)} 식사 기록',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${selectedDayRecords.length}건)',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (selectedDayRecords.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.05),
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      '선택한 날짜에 저장된 식사 기록이 없습니다.',
                      style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                    ),
                  ),
                )
              else
                for (final record in selectedDayRecords)
                  Container(
                    key: Key('meal-record-item-${record.id}'),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.06),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MenuImageView(
                          imagePath: widget.imagePathForMenuId?.call(
                            record.menuId,
                          ),
                          category: record.category,
                          width: 56,
                          height: 56,
                          borderRadius: 12,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: record.category == '집밥'
                                          ? AppTheme.primaryOrange.withValues(
                                              alpha: 0.12,
                                            )
                                          : AppTheme.deliveryBlue.withValues(
                                              alpha: 0.10,
                                            ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${record.category} · ${record.time}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: record.category == '집밥'
                                            ? AppTheme.primaryOrange
                                            : AppTheme.deliveryBlue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _formatTimeOnly(record.eatenAt),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    key: Key('delete-meal-record-${record.id}'),
                                    onPressed: () => _deleteRecord(record),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 20,
                                      color: AppTheme.allergyRed,
                                    ),
                                    tooltip: '기록 삭제',
                                    constraints: const BoxConstraints(),
                                    padding: EdgeInsets.zero,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                record.menuName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              if (record.category == '배달' &&
                                  record.estimatedTotalPrice != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  '예상 금액: ${formatWon(record.estimatedTotalPrice!)}'
                                  '${record.selectedSides.isNotEmpty ? ' · 사이드: ${record.selectedSides.join(', ')}' : ''}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryOrange.withValues(
                                    alpha: 0.10,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '재추천 가능 날짜: ${_formatDateKorean(record.rerecommendAvailableDate)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryOrange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
