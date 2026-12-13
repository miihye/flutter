import 'package:flutter/material.dart';

import '../models/user_preferences.dart';
import '../theme/app_theme.dart';

class PreferencesScreen extends StatefulWidget {
  final UserPreferences initialPreferences;
  final Future<void> Function(UserPreferences) onSave;

  const PreferencesScreen({
    super.key,
    required this.initialPreferences,
    required this.onSave,
  });

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  late List<String> _disliked;
  late List<String> _allergies;

  final TextEditingController _dislikedController = TextEditingController();
  final TextEditingController _allergyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _disliked = List<String>.from(
      widget.initialPreferences.dislikedIngredients,
    );
    _allergies = List<String>.from(widget.initialPreferences.allergies);
  }

  @override
  void dispose() {
    _dislikedController.dispose();
    _allergyController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleItem(List<String> targetList, String item) {
    setState(() {
      if (targetList.contains(item)) {
        targetList.remove(item);
      } else {
        targetList.add(item);
      }
    });
  }

  void _addCustomItem({
    required TextEditingController controller,
    required List<String> targetList,
    required String label,
  }) {
    final trimmed = controller.text.trim();
    if (trimmed.isEmpty) {
      _showMessage('$label 이름을 입력해주세요.');
      return;
    }

    final isDuplicate = targetList.any(
      (e) => e.toLowerCase() == trimmed.toLowerCase(),
    );
    if (isDuplicate) {
      _showMessage('이미 등록된 $label입니다: $trimmed');
      return;
    }

    setState(() {
      targetList.add(trimmed);
      controller.clear();
    });
  }

  Future<void> _saveAndClose() async {
    final updated = UserPreferences(
      dislikedIngredients: _disliked,
      allergies: _allergies,
    );
    await widget.onSave(updated);
    if (!mounted) return;
    Navigator.of(context).pop(updated);
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required List<String> presets,
    required List<String> selectedItems,
    required TextEditingController controller,
    required Key inputKey,
    required Key addButtonKey,
    required String inputHint,
    required String itemLabel,
    String? warningBoxText,
  }) {
    final customItems = selectedItems
        .where((item) => !presets.contains(item))
        .toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${selectedItems.length}개 등록',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppTheme.textSecondary,
            ),
          ),
          if (warningBoxText != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.allergyRed.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppTheme.allergyRed.withValues(alpha: 0.25),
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
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      warningBoxText,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.allergyRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets.map((preset) {
              final isSelected = selectedItems.contains(preset);
              return FilterChip(
                label: Text(
                  preset,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? accentColor : AppTheme.textPrimary,
                  ),
                ),
                selected: isSelected,
                onSelected: (_) => _toggleItem(selectedItems, preset),
                selectedColor: accentColor.withValues(alpha: 0.14),
                backgroundColor: AppTheme.background,
                checkmarkColor: accentColor,
                side: BorderSide(
                  color: isSelected ? accentColor : Colors.black12,
                  width: isSelected ? 1.4 : 1.0,
                ),
              );
            }).toList(),
          ),
          if (customItems.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              '직접 추가한 항목',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: customItems.map((item) {
                return InputChip(
                  label: Text(
                    item,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  selected: true,
                  selectedColor: accentColor.withValues(alpha: 0.14),
                  deleteIconColor: accentColor,
                  onDeleted: () {
                    setState(() {
                      selectedItems.remove(item);
                    });
                  },
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: inputKey,
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: inputHint,
                    isDense: true,
                    filled: true,
                    fillColor: AppTheme.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.black12),
                    ),
                  ),
                  onSubmitted: (_) => _addCustomItem(
                    controller: controller,
                    targetList: selectedItems,
                    label: itemLabel,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                key: addButtonKey,
                onPressed: () => _addCustomItem(
                  controller: controller,
                  targetList: selectedItems,
                  label: itemLabel,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  '추가',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '나의 음식 취향 설정',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: ResponsiveContentContainer(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionCard(
                title: '싫어하는 재료',
                subtitle: '선택한 재료가 포함된 메뉴와 배달 사이드는 일반 추천에서 제외됩니다.',
                icon: Icons.block_rounded,
                accentColor: AppTheme.primaryOrange,
                presets: UserPreferences.presetDislikedIngredients,
                selectedItems: _disliked,
                controller: _dislikedController,
                inputKey: const Key('disliked-custom-input'),
                addButtonKey: const Key('disliked-custom-add-button'),
                inputHint: '예: 민트초코, 고사리',
                itemLabel: '비선호 재료',
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                title: '알레르기 재료',
                subtitle: '알레르기 포함 확인 메뉴와 성분 정보가 확인되지 않은 메뉴를 일반 추천에서 제외합니다.',
                icon: Icons.health_and_safety_outlined,
                accentColor: AppTheme.allergyRed,
                presets: UserPreferences.presetAllergies,
                selectedItems: _allergies,
                controller: _allergyController,
                inputKey: const Key('allergy-custom-input'),
                addButtonKey: const Key('allergy-custom-add-button'),
                inputHint: '예: 복숭아, 메밀',
                itemLabel: '알레르기 재료',
                warningBoxText: '레시피상 미포함 상태가 실제 섭취 안전을 보장하지 않습니다. 알레르기 조건은 자동/수동으로 완화되지 않으며, 시판 양념과 매장별 교차접촉 여부를 반드시 확인하세요.',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('save-preferences-button'),
                  onPressed: _saveAndClose,
                  icon: const Icon(Icons.check_circle_outline, size: 20),
                  label: const Text(
                    '취향 설정 저장하기',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
