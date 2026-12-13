import 'dart:async';

import 'package:flutter/material.dart';

import '../data/menu_data.dart';
import '../models/meal_record.dart';
import '../models/menu_models.dart';
import '../models/user_preferences.dart';
import '../services/delivery_combo_service.dart';
import '../services/recommendation_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/delivery_recommendation_section.dart';
import '../widgets/home_illustrations.dart';
import '../widgets/home_summary_cards.dart';
import '../widgets/menu_image_view.dart';
import 'meal_calendar_screen.dart';
import 'preferences_screen.dart';

class MenuRouletteScreen extends StatefulWidget {
  final List<MenuData>? menuList;
  final StorageService? storageService;
  final DateTime Function()? nowProvider;
  final Duration loadingDuration;

  const MenuRouletteScreen({
    super.key,
    this.menuList,
    this.storageService,
    this.nowProvider,
    this.loadingDuration = const Duration(milliseconds: 350),
  });

  static List<MenuData> get defaultMenuList => defaultMenuDataset;

  @override
  State<MenuRouletteScreen> createState() => _MenuRouletteScreenState();
}

class _MenuRouletteScreenState extends State<MenuRouletteScreen> {
  final List<bool> _selectedTime = [false, false];
  final List<bool> _selectedCategory = [false, false];
  final Set<int> _selectedSideIndices = {};

  final RecommendationService _recommendationService =
      const RecommendationService();
  final DeliveryComboService _deliveryComboService =
      const DeliveryComboService();
  late final StorageService _storageService;

  UserPreferences _preferences = const UserPreferences();
  List<MealRecord> _mealRecords = [];
  RecommendationOutcome? _lastOutcome;
  MenuData? _recommendedMenu;
  bool _hasSearched = false;
  bool _isLoading = false;

  List<MenuData> get _menuList =>
      widget.menuList ?? MenuRouletteScreen.defaultMenuList;

  DateTime get _now => (widget.nowProvider ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? StorageService();
    _loadPersistedData();
  }

  Future<void> _loadPersistedData() async {
    final loadedPrefs = await _storageService.loadPreferences();
    final loadedRecords = await _storageService.loadMealRecords();
    if (!mounted) return;
    setState(() {
      _preferences = loadedPrefs;
      _mealRecords = loadedRecords;
    });
  }

  String? _imagePathForMenuId(String menuId) {
    for (final m in _menuList) {
      if (m.effectiveId == menuId) {
        return m.imagePath;
      }
    }
    return null;
  }

  Future<void> _recommendMenu({
    bool allowDislikedOverride = false,
    bool allowRecentOverride = false,
  }) async {
    if (_isLoading) return;

    if (!_selectedTime.contains(true) || !_selectedCategory.contains(true)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            '시간대와 식사 방식을 모두 선택해주세요!',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: AppTheme.primaryOliveDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    if (widget.loadingDuration > Duration.zero) {
      await Future<void>.delayed(widget.loadingDuration);
    }

    if (!mounted) return;

    final selectedTimeStr = _selectedTime[0] ? '점심' : '저녁';
    final selectedCategoryStr = _selectedCategory[0] ? '배달' : '집밥';

    final outcome = _recommendationService.recommend(
      menuList: _menuList,
      time: selectedTimeStr,
      category: selectedCategoryStr,
      preferences: _preferences,
      mealRecords: _mealRecords,
      previousMenu: _recommendedMenu,
      now: _now,
      allowDislikedOverride: allowDislikedOverride,
      allowRecentOverride: allowRecentOverride,
    );

    setState(() {
      _isLoading = false;
      _hasSearched = true;
      _selectedSideIndices.clear();
      _lastOutcome = outcome;
      _recommendedMenu = outcome.menu;
      if (outcome.menu != null &&
          outcome.menu!.category == '배달' &&
          outcome.menu!.soloMealInfo != null &&
          outcome.menu!.sideItems.isNotEmpty) {
        final mealPlan = _deliveryComboService.buildPersonalizedMealPlan(
          menu: outcome.menu!,
          preferences: _preferences,
          recommendationService: _recommendationService,
        );
        _selectedSideIndices.addAll(mealPlan.recommendedSideIndices);
      }
    });
  }

  void _resetSelection() {
    if (_isLoading) return;
    setState(() {
      _selectedTime[0] = false;
      _selectedTime[1] = false;
      _selectedCategory[0] = false;
      _selectedCategory[1] = false;
      _selectedSideIndices.clear();
      _hasSearched = false;
      _recommendedMenu = null;
      _lastOutcome = null;
    });
  }

  void _toggleSideItem(int index) {
    final menu = _recommendedMenu;
    if (menu != null) {
      final plan = _deliveryComboService.buildPersonalizedMealPlan(
        menu: menu,
        preferences: _preferences,
      );
      if (plan.blockedSideIndices.contains(index)) {
        return;
      }
    }
    setState(() {
      if (_selectedSideIndices.contains(index)) {
        _selectedSideIndices.remove(index);
      } else {
        _selectedSideIndices.add(index);
      }
    });
  }

  Future<void> _openPreferencesScreen() async {
    final updated = await Navigator.of(context).push<UserPreferences>(
      MaterialPageRoute(
        builder: (_) => PreferencesScreen(
          initialPreferences: _preferences,
          onSave: _storageService.savePreferences,
        ),
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        _preferences = updated;
      });
    }
  }

  Future<void> _openCalendarScreen() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MealCalendarScreen(
          initialRecords: _mealRecords,
          initialFocusedMonth: _now,
          imagePathForMenuId: _imagePathForMenuId,
          onDeleteRecord: _deleteMealRecord,
        ),
      ),
    );
  }

  Future<void> _deleteMealRecord(String recordId) async {
    final updated = _mealRecords.where((r) => r.id != recordId).toList();
    await _storageService.saveMealRecords(updated);
    if (!mounted) return;
    setState(() {
      _mealRecords = updated;
    });
  }

  Future<void> _confirmAndSaveMealRecord() async {
    final menu = _recommendedMenu;
    if (menu == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.cardBackground,
          title: const Text(
            '식사 기록 확인',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          content: Text('오늘 이 메뉴를 드셨나요?\n(${menu.name})'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('아니요'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryOliveDark,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('네, 먹었어요'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    final now = _now;
    final selectedSides = <String>[];
    if (menu.category == '배달') {
      for (final idx in _selectedSideIndices) {
        if (idx >= 0 && idx < menu.sideItems.length) {
          selectedSides.add(menu.sideItems[idx].name);
        }
      }
    }

    final record = MealRecord(
      id: '${now.microsecondsSinceEpoch}_${menu.effectiveId}',
      menuId: menu.effectiveId,
      menuName: menu.name,
      groupId: menu.effectiveGroupId,
      eatenAt: now,
      time: menu.time,
      category: menu.category,
      selectedSides: selectedSides,
    );

    final updated = [record, ..._mealRecords];
    await _storageService.saveMealRecords(updated);
    if (!mounted) return;
    setState(() {
      _mealRecords = updated;
    });
    _showInfoSnackbar('${menu.name}이(가) 캘린더에 기록되었습니다! (7일간 추천 제외)');
  }

  void _showInfoSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.primaryOliveDark,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      key: const Key('home-hero-banner'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.selectedSurface, Color(0xFFECE9DC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '오늘, 어떤 한 끼를 먹을까요?',
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.25,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '고민은 줄이고, 맛있는 일상을 채워요.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const WarmMealIllustration(
            key: Key('home-banner-illustration'),
            size: 84,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeChoiceCard({
    required Key cardKey,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? AppTheme.selectedSurface : AppTheme.cardBackground,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: cardKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppTheme.primaryOlive : AppTheme.border,
              width: isSelected ? 1.8 : 1.0,
            ),
            boxShadow: AppTheme.softCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white
                          : iconColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 20, color: iconColor),
                  ),
                  Icon(
                    isSelected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: isSelected
                        ? AppTheme.primaryOlive
                        : AppTheme.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isSelected
                      ? AppTheme.primaryOliveDark
                      : AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryIllustrationCard({
    required Key cardKey,
    required Widget illustration,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? AppTheme.selectedSurface : AppTheme.cardBackground,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: cardKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppTheme.primaryOlive : AppTheme.border,
              width: 2.0,
            ),
            boxShadow: AppTheme.softCardShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    height: 88,
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.55)
                          : AppTheme.background.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(child: illustration),
                  ),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(2),
                      child: Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 20,
                        color: isSelected
                            ? AppTheme.primaryOlive
                            : AppTheme.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isSelected
                            ? AppTheme.primaryOliveDark
                            : AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: AppTheme.textSecondary,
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

  Widget _buildMetaBadge({
    required IconData icon,
    required String label,
    required Color backgroundColor,
    required Color borderColor,
    required Color foregroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foregroundColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: foregroundColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopMetaBadges(MenuData menu) {
    final badges = <Widget>[];

    if (menu.category == '집밥') {
      if (menu.cookingTime != null && menu.cookingTime!.isNotEmpty) {
        badges.add(
          _buildMetaBadge(
            icon: Icons.schedule_rounded,
            label: '조리 시간 ${menu.cookingTime}',
            backgroundColor: AppTheme.selectedSurface,
            borderColor: AppTheme.primaryOlive.withValues(alpha: 0.30),
            foregroundColor: AppTheme.primaryOliveDark,
          ),
        );
      }
      if (menu.difficulty != null && menu.difficulty!.isNotEmpty) {
        badges.add(
          _buildMetaBadge(
            icon: Icons.signal_cellular_alt_rounded,
            label: '난이도 ${menu.difficulty}',
            backgroundColor: AppTheme.accentGold.withValues(alpha: 0.18),
            borderColor: AppTheme.accentGold.withValues(alpha: 0.45),
            foregroundColor: AppTheme.textPrimary,
          ),
        );
      }
    } else if (menu.category == '배달') {
      for (final tag in menu.featureTags) {
        badges.add(
          _buildMetaBadge(
            icon: Icons.label_outline_rounded,
            label: tag,
            backgroundColor: AppTheme.deliveryBlue.withValues(alpha: 0.08),
            borderColor: AppTheme.deliveryBlue.withValues(alpha: 0.25),
            foregroundColor: AppTheme.deliveryBlue,
          ),
        );
      }
      if (menu.soloMealInfo != null && menu.soloMealInfo!.isNotEmpty) {
        badges.add(
          _buildMetaBadge(
            icon: Icons.person_outline_rounded,
            label: menu.soloMealInfo!,
            backgroundColor: AppTheme.selectedSurface,
            borderColor: AppTheme.primaryOlive.withValues(alpha: 0.28),
            foregroundColor: AppTheme.primaryOliveDark,
          ),
        );
      }
    }

    if (badges.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: badges,
      ),
    );
  }

  List<String> _parseRecipeSteps(String recipePart) {
    return recipePart
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  String _stripStepNumberPrefix(String stepText) {
    return stepText.replaceFirst(RegExp(r'^\d+\.\s*'), '');
  }

  Widget _buildVisualizedContent(MenuData menu) {
    if (menu.category == '집밥' && menu.infoContent.contains('재료:')) {
      final parts = menu.infoContent.split('\n\n');
      final topPart = parts[0];
      final recipePart = parts.length > 1 ? parts[1] : '';

      final topLines = topPart.split('\n');
      final ingredientsStr = topLines[0].replaceAll('재료:', '').trim();
      final sauceStr = topLines.length > 1
          ? topLines[1].replaceAll('소스:', '').trim()
          : '';

      final ingredients = ingredientsStr
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final sauces = sauceStr.isNotEmpty
          ? sauceStr
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList()
          : <String>[];
      final recipeSteps = _parseRecipeSteps(recipePart);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBackground,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
              boxShadow: AppTheme.softCardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.shopping_basket_outlined,
                      size: 18,
                      color: AppTheme.primaryOlive,
                    ),
                    SizedBox(width: 6),
                    Text(
                      '준비할 재료',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ingredients
                      .map(
                        (e) => Chip(
                          label: Text(
                            e,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          backgroundColor: AppTheme.selectedSurface,
                          side: BorderSide(
                            color: AppTheme.primaryOlive.withValues(alpha: 0.2),
                          ),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      )
                      .toList(),
                ),
                if (sauces.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Icon(
                        Icons.opacity_rounded,
                        size: 18,
                        color: AppTheme.accentGold,
                      ),
                      SizedBox(width: 6),
                      Text(
                        '소스 및 양념',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: sauces
                        .map(
                          (e) => Chip(
                            label: Text(
                              e,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            backgroundColor: AppTheme.accentGold.withValues(
                              alpha: 0.16,
                            ),
                            side: BorderSide(
                              color: AppTheme.accentGold.withValues(
                                alpha: 0.35,
                              ),
                            ),
                            padding: EdgeInsets.zero,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 18,
                color: AppTheme.primaryOliveDark,
              ),
              SizedBox(width: 6),
              Text(
                '단계별 레시피',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < recipeSteps.length; i++)
            Container(
              key: Key('recipe-step-card-$i'),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryOlive,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _stripStepNumberPrefix(recipeSteps[i]),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.55,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    } else if (menu.category == '배달' && menu.sideItems.isNotEmpty) {
      final mealPlan = _deliveryComboService.buildPersonalizedMealPlan(
        menu: menu,
        preferences: _preferences,
        recommendationService: _recommendationService,
      );

      return DeliveryRecommendationSection(
        menu: menu,
        outcome: _lastOutcome,
        mealPlan: mealPlan,
        selectedSideIndices: _selectedSideIndices,
        onToggleSide: _toggleSideItem,
      );
    }

    return Text(
      menu.infoContent,
      style: const TextStyle(
        fontSize: 15,
        height: 1.8,
        color: AppTheme.textSecondary,
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      key: const Key('recommendation-loading-view'),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppTheme.selectedSurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              size: 36,
              color: AppTheme.primaryOlive,
            ),
          ),
          const SizedBox(height: 18),
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppTheme.primaryOlive,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '나에게 맞는 메뉴를 찾고 있어요!',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyRecommendationView() {
    final outcome = _lastOutcome;
    final canRelaxDisliked =
        outcome != null &&
        outcome.dislikedExcludedCount > 0 &&
        !outcome.relaxedDisliked;
    final canRelaxRecent =
        outcome != null &&
        outcome.recentExcludedCount > 0 &&
        !outcome.relaxedRecent;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 46,
            color: AppTheme.primaryOlive,
          ),
          const SizedBox(height: 12),
          const Text(
            '해당 조건에 일치하는 메뉴가 없어요!',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          if (outcome != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '선택 조건 전체 후보: ${outcome.baseCount}개',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '• 알레르기 포함/미확인 제외: ${outcome.allergyExcludedCount}개 (완화 불가)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.allergyRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '• 비선호 재료 포함 제외: ${outcome.dislikedExcludedCount}개',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    '• 최근 7일 내 먹은 메뉴(동일 그룹 포함) 제외: ${outcome.recentExcludedCount}개',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (canRelaxDisliked) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const Key('relax-disliked-button'),
                onPressed: () => _recommendMenu(
                  allowDislikedOverride: true,
                  allowRecentOverride: outcome.relaxedRecent,
                ),
                child: const Text('비선호 재료 조건만 이번 추천에서 완화하기'),
              ),
            ),
          ],
          if (canRelaxRecent) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const Key('relax-recent-button'),
                onPressed: () => _recommendMenu(
                  allowDislikedOverride: outcome.relaxedDisliked,
                  allowRecentOverride: true,
                ),
                child: const Text('최근 7일 식사 제외 조건만 이번 추천에서 완화하기'),
              ),
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _resetSelection,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('처음으로'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryOliveDark,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeBody() {
    return SingleChildScrollView(
      child: ResponsiveContentContainer(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroBanner(),
            const SizedBox(height: 14),
            HomePreferenceSummaryCard(
              preferences: _preferences,
              onTap: _openPreferencesScreen,
            ),
            const SizedBox(height: 18),
            const Text(
              '언제 먹을까요?',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildTimeChoiceCard(
                    cardKey: const Key('time-card-lunch'),
                    icon: Icons.wb_sunny_rounded,
                    iconColor: AppTheme.accentGold,
                    title: '점심',
                    subtitle: '가볍고 든든한 점심 한 끼',
                    isSelected: _selectedTime[0],
                    onTap: () {
                      setState(() {
                        _selectedTime[0] = true;
                        _selectedTime[1] = false;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTimeChoiceCard(
                    cardKey: const Key('time-card-dinner'),
                    icon: Icons.nightlight_round,
                    iconColor: AppTheme.deliveryBlue,
                    title: '저녁',
                    subtitle: '하루를 마무리하는 저녁 식사',
                    isSelected: _selectedTime[1],
                    onTap: () {
                      setState(() {
                        _selectedTime[0] = false;
                        _selectedTime[1] = true;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              '어떻게 먹을까요?',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildCategoryIllustrationCard(
                    cardKey: const Key('category-card-home'),
                    illustration: const HomeCookIllustration(
                      key: Key('category-card-home-illustration'),
                    ),
                    title: '집밥',
                    subtitle: '재료부터 레시피까지',
                    isSelected: _selectedCategory[1],
                    onTap: () {
                      setState(() {
                        _selectedCategory[0] = false;
                        _selectedCategory[1] = true;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildCategoryIllustrationCard(
                    cardKey: const Key('category-card-delivery'),
                    illustration: const DeliveryBagIllustration(
                      key: Key('category-card-delivery-illustration'),
                    ),
                    title: '배달',
                    subtitle: '나에게 맞는 한 끼 조합',
                    isSelected: _selectedCategory[0],
                    onTap: () {
                      setState(() {
                        _selectedCategory[0] = true;
                        _selectedCategory[1] = false;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            HomeRecentMealsCard(
              mealRecords: _mealRecords,
              imagePathForMenuId: _imagePathForMenuId,
              onViewAll: _openCalendarScreen,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              key: const Key('recommend-submit-button'),
              onPressed: _isLoading ? null : () => _recommendMenu(),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text(
                '나만의 한 끼 추천받기',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryOliveDark,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultBody() {
    final menu = _recommendedMenu;

    return SingleChildScrollView(
      child: ResponsiveContentContainer(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.border),
            boxShadow: AppTheme.softCardShadow,
          ),
          child: menu != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: menu.category == '집밥'
                            ? AppTheme.selectedSurface
                            : AppTheme.deliveryBlue.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        menu.category == '집밥' ? '오늘의 집밥 추천' : '오늘의 배달 한 끼 추천',
                        style: TextStyle(
                          fontSize: 13,
                          color: menu.category == '집밥'
                              ? AppTheme.primaryOliveDark
                              : AppTheme.deliveryBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    MenuImageView(
                      imagePath: menu.imagePath,
                      category: menu.category,
                      width: double.infinity,
                      height: 220,
                      borderRadius: 18,
                      imageKey: const Key('recommended-menu-image'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      menu.name,
                      key: const Key('recommended-menu-name'),
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    _buildTopMetaBadges(menu),
                    if (_lastOutcome?.allergyNotice != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        key: const Key('allergy-safety-notice'),
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.allergyRed.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.allergyRed.withValues(alpha: 0.30),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              size: 16,
                              color: AppTheme.allergyRed,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _lastOutcome!.allergyNotice!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: AppTheme.allergyRed,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: _buildVisualizedContent(menu),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : _resetSelection,
                            icon: const Icon(
                              Icons.refresh,
                              color: AppTheme.textSecondary,
                              size: 18,
                            ),
                            label: const Text(
                              '처음으로',
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: const BorderSide(color: AppTheme.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            key: const Key('reroll-menu-button'),
                            onPressed: _isLoading
                                ? null
                                : () => _recommendMenu(),
                            icon: const Icon(Icons.casino_outlined, size: 18),
                            label: const Text(
                              '다른 메뉴',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryOliveDark,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        key: const Key('record-meal-button'),
                        onPressed: _isLoading
                            ? null
                            : _confirmAndSaveMealRecord,
                        icon: const Icon(
                          Icons.edit_calendar_rounded,
                          color: AppTheme.primaryOliveDark,
                          size: 18,
                        ),
                        label: const Text(
                          '식사 기록',
                          style: TextStyle(
                            color: AppTheme.primaryOliveDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: AppTheme.selectedSurface,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : _buildEmptyRecommendationView(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.restaurant_rounded,
              color: AppTheme.primaryOlive,
              size: 22,
            ),
            SizedBox(width: 8),
            Text(
              '뭐 먹지?',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            key: const Key('appbar-calendar-button'),
            icon: const Icon(
              Icons.calendar_month_rounded,
              color: AppTheme.textPrimary,
            ),
            onPressed: _openCalendarScreen,
            tooltip: '식사 기록 캘린더',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? Center(
              child: ResponsiveContentContainer(child: _buildLoadingCard()),
            )
          : (!_hasSearched ? _buildHomeBody() : _buildResultBody()),
    );
  }
}
