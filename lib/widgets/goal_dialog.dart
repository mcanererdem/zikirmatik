import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/theme_model.dart';
import '../models/goal_model.dart';
import '../models/zikr_model.dart';
import '../ui/calm_style.dart';
import '../ui/theme_atmosphere.dart';
import '../utils/dynamic_localization_helper.dart';
import '../utils/localizations.dart';

class GoalDialog extends StatefulWidget {
  final ThemeConfig themeConfig;
  final AppLocalizations localizations;
  final List<Goal> currentGoals;
  final Function(Goal) onGoalSet;
  final List<ZikrModel> availableZikrs;
  final String currentLanguage;

  const GoalDialog({
    super.key,
    required this.themeConfig,
    required this.localizations,
    required this.currentGoals,
    required this.onGoalSet,
    required this.availableZikrs,
    required this.currentLanguage,
  });

  @override
  State<GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<GoalDialog> {
  String _selectedType = 'daily';
  final TextEditingController _targetController = TextEditingController();
  ZikrModel? _selectedZikr;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedZikr = widget.availableZikrs.isNotEmpty ? widget.availableZikrs[0] : null;
    _loadExistingGoal();
  }

  void _loadExistingGoal() {
    final existingGoal = goalForType(widget.currentGoals, _selectedType);
    if (existingGoal != null) {
      _targetController.text = existingGoal.targetCount.toString();
      if (existingGoal.zikrId != null && widget.availableZikrs.isNotEmpty) {
        _selectedZikr = widget.availableZikrs.firstWhere(
          (z) => z.id == existingGoal.zikrId,
          orElse: () => widget.availableZikrs[0],
        );
      }
    } else {
      _targetController.clear();
    }
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleGoals = widget.currentGoals
        .where((g) => !g.isExpired())
        .toList();
    final selectedGoal = goalForType(widget.currentGoals, _selectedType);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: CalmStyle.dialog(widget.themeConfig).copyWith(
            image: ThemeAtmosphere.decoration(widget.themeConfig, context).image,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.localizations.goals,
                style: CalmStyle.title(
                  widget.themeConfig,
                  text: widget.localizations.goals,
                ),
                textAlign: TextAlign.center,
              ),
              ThemeHeaderMotif(theme: widget.themeConfig),
              const SizedBox(height: 6),
              Text(
                widget.localizations.setGoal,
                style: CalmStyle.body(widget.themeConfig, size: 14, alpha: 0.62),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (visibleGoals.isNotEmpty)
                ...visibleGoals.map((goal) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildGoalCard(goal),
                )),
              if (visibleGoals.isNotEmpty) const SizedBox(height: 16),
              _buildTypeSelector(),
              const SizedBox(height: 16),
              if (selectedGoal != null) ...[
                _buildWrittenTarget(selectedGoal),
                const SizedBox(height: 12),
              ],
              if (widget.availableZikrs.isNotEmpty) ...[
                _buildZikrSelector(),
                const SizedBox(height: 16),
              ],
              _buildTargetInput(),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: GoogleFonts.notoSans(
                    color: Colors.redAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              _buildButtons(),
            ],
          ),
        ),
      ),
    );
  }

  String _typeLabel(String type) {
    if (type == 'daily') return widget.localizations.dailyGoal;
    if (type == 'weekly') return widget.localizations.weeklyGoal;
    return widget.localizations.monthlyGoal;
  }

  Widget _buildWrittenTarget(Goal goal) {
    return Container(
      key: const Key('goal-written-target'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: CalmStyle.card(widget.themeConfig, radius: 12),
      child: Column(
        children: [
          Text(
            _typeLabel(goal.type),
            style: GoogleFonts.notoSans(
              color: CalmStyle.muted(widget.themeConfig),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${goal.targetCount}',
            style: GoogleFonts.notoSans(
              color: widget.themeConfig.textColor,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalCard(Goal goal) {
    final zikrName = _zikrNameForGoal(goal);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: CalmStyle.card(widget.themeConfig, radius: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _typeLabel(goal.type),
                  style: GoogleFonts.notoSans(
                    color: widget.themeConfig.textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                if (zikrName != null)
                  Text(
                    zikrName,
                    style: GoogleFonts.notoSans(
                      color: CalmStyle.muted(widget.themeConfig),
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${goal.targetCount}',
                style: GoogleFonts.notoSans(
                  color: widget.themeConfig.textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              Text(
                '${goal.currentProgress}/${goal.targetCount}',
                style: GoogleFonts.notoSans(
                  color: CalmStyle.muted(widget.themeConfig),
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _zikrNameForGoal(Goal goal) {
    if (widget.availableZikrs.isEmpty) return null;
    final zikr = widget.availableZikrs.firstWhere(
      (z) => z.id == goal.zikrId,
      orElse: () => widget.availableZikrs[0],
    );
    return _getZikrName(zikr);
  }

  Widget _buildTypeSelector() {
    return Row(
      children: [
        _buildTypeButton('daily', widget.localizations.dailyGoal),
        const SizedBox(width: 8),
        _buildTypeButton('weekly', widget.localizations.weeklyGoal),
        const SizedBox(width: 8),
        _buildTypeButton('monthly', widget.localizations.monthlyGoal),
      ],
    );
  }

  Widget _buildTypeButton(String type, String label) {
    final isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedType = type;
            _loadExistingGoal();
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? widget.themeConfig.accentColor.withValues(alpha: 0.16)
                : CalmStyle.surface(widget.themeConfig),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? widget.themeConfig.accentColor
                  : CalmStyle.border(widget.themeConfig),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSans(
              color: widget.themeConfig.textColor,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildZikrSelector() {
    return DropdownButtonFormField<ZikrModel>(
      initialValue: _selectedZikr,
      dropdownColor: widget.themeConfig.backgroundColor,
      decoration: InputDecoration(
        filled: true,
        fillColor: CalmStyle.surface(widget.themeConfig),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: CalmStyle.border(widget.themeConfig)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: CalmStyle.border(widget.themeConfig)),
        ),
      ),
      items: widget.availableZikrs.map((zikr) {
        return DropdownMenuItem(
          value: zikr,
          child: Text(
            _getZikrName(zikr),
            style: GoogleFonts.notoSans(color: widget.themeConfig.textColor),
          ),
        );
      }).toList(),
      onChanged: (zikr) => setState(() => _selectedZikr = zikr),
    );
  }

  String _getZikrName(ZikrModel zikr) {
    return zikr.getNameForLanguage(widget.currentLanguage);
  }

  Widget _buildTargetInput() {
    return TextField(
      key: const Key('goal-target-field'),
      controller: _targetController,
      keyboardType: TextInputType.number,
      maxLength: 6,
      style: GoogleFonts.notoSans(color: widget.themeConfig.textColor, fontSize: 18),
      decoration: InputDecoration(
        hintText: widget.localizations.enterTarget,
        hintStyle: GoogleFonts.notoSans(color: CalmStyle.muted(widget.themeConfig)),
        filled: true,
        fillColor: CalmStyle.surface(widget.themeConfig),
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: CalmStyle.border(widget.themeConfig)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: CalmStyle.border(widget.themeConfig)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: widget.themeConfig.accentColor,
            width: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildButtons() {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              widget.localizations.cancel,
              style: GoogleFonts.notoSans(color: CalmStyle.muted(widget.themeConfig)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Material(
            color: widget.themeConfig.buttonGradient.colors.first,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: _saveGoal,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  widget.localizations.save,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.notoSans(
                    color: CalmStyle.onButton(widget.themeConfig),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _saveGoal() {
    final target = int.tryParse(_targetController.text);
    if (target == null || target <= 0 || _selectedZikr == null) {
      setState(() {
        _errorText = DynamicLocalizationHelper.getText({
          'tr': 'Hedef 1 veya daha büyük olmalı.',
          'en': 'Enter a target of at least 1.',
          'ar': 'أدخل هدفًا لا يقل عن 1.',
          'id': 'Masukkan target minimal 1.',
          'ur': 'کم از کم 1 کا ہدف درج کریں۔',
          'bn': 'কমপক্ষে ১ এর একটি লক্ষ্য লিখুন।',
          'ms': 'Masukkan sasaran sekurang-kurangnya 1.',
          'fa': 'هدفی دست‌کم ۱ وارد کنید.',
          'fr': 'Saisissez un objectif d\'au moins 1.',
          'zh': '请输入至少为 1 的目标。',
          'ja': '1以上の目標を入力してください。',
          'ru': 'Введите цель не меньше 1.',
          'de': 'Gib ein Ziel von mindestens 1 ein.',
          'sw': 'Weka lengo la angalau 1.',
          'ha': 'Shigar da manufa ta aƙalla 1.',
        });
      });
      return;
    }
    setState(() => _errorText = null);

    final existing = goalForType(widget.currentGoals, _selectedType);
    final reuseOpenGoal = existing != null && !existing.isCompleted;

    final goal = Goal(
      id: reuseOpenGoal
          ? existing.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      type: _selectedType,
      targetCount: target,
      startDate: reuseOpenGoal ? existing.startDate : DateTime.now(),
      currentProgress: reuseOpenGoal ? existing.currentProgress : 0,
      zikrId: _selectedZikr!.id,
    );

    widget.onGoalSet(goal);
    Navigator.pop(context);
  }
}
