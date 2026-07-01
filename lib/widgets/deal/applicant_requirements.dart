import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../utils/misc.dart';
import '../expandable_label_body_text.dart';

/// Shared applicant requirement fields for deal create/edit and detail display.
class ApplicantRequirementsData {
  const ApplicantRequirementsData({
    this.requiredGender,
    this.minAge,
    this.maxAge,
    this.requirementNote,
  });

  final int? requiredGender;
  final int? minAge;
  final int? maxAge;
  final String? requirementNote;

  factory ApplicantRequirementsData.fromOrder(Order order) {
    return ApplicantRequirementsData(
      requiredGender: order.requiredGender,
      minAge: order.minAge,
      maxAge: order.maxAge,
      requirementNote: order.applicantRequirement,
    );
  }

  bool get hasAny =>
      requiredGender != null ||
          minAge != null ||
          maxAge != null ||
          (requirementNote?.trim().isNotEmpty ?? false);

  /// Both ends optional; invalid only when both set and min > max.
  bool get isAgeRangeValid {
    if (minAge == null || maxAge == null) return true;
    return minAge! <= maxAge!;
  }

  /// 发布方是否设置了任意申请者筛选条件。
  bool get hasRequirements =>
      requiredGender != null || minAge != null || maxAge != null;

  /// 当前用户是否满足性别、年龄要求（未设置的条件视为通过）。
  bool matchesApplicant({int? genderId, String? dob}) {
    if (!hasRequirements) return true;

    if (requiredGender != null) {
      if (genderId == null || genderId != requiredGender) {
        return false;
      }
    }

    if (minAge != null || maxAge != null) {
      if (dob == null || dob.isEmpty) return false;
      final age = calculateAge(DateTime.parse(dob));
      if (minAge != null && age < minAge!) return false;
      if (maxAge != null && age > maxAge!) return false;
    }

    return true;
  }

  /// 当前用户是否满足性别、年龄要求（未设置的条件视为通过）。
  bool matchesUser(User user) {
    return matchesApplicant(genderId: user.title?.id, dob: user.dob);
  }

  /// 申请时不匹配则返回提示文案；匹配或未设要求时返回 null。
  String? mismatchWarningForApplicant(L10n l10n, User user) {
    if (!hasRequirements || matchesUser(user)) return null;
    return l10n.applicantRequirementsApplyMismatch;
  }

  /// 发布方查看申请列表时，申请者不匹配则返回提示文案。
  String? publisherMismatchLabel(L10n l10n, {int? genderId, String? dob}) {
    if (!hasRequirements || matchesApplicant(genderId: genderId, dob: dob)) {
      return null;
    }
    return l10n.applicantRequirementsNotMet;
  }

  /// 发布方申请列表筛选：全部 / 符合要求 / 未符合要求。
  bool passesRequirementFilter(
      ApplicantRequirementFilter filter, {
        int? genderId,
        String? dob,
      }) {
    final meets = matchesApplicant(genderId: genderId, dob: dob);
    switch (filter) {
      case ApplicantRequirementFilter.all:
        return true;
      case ApplicantRequirementFilter.meets:
        return meets;
      case ApplicantRequirementFilter.notMeets:
        return hasRequirements && !meets;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      if (requiredGender != null) 'required_gender': requiredGender,
      if (minAge != null) 'min_age': minAge,
      if (maxAge != null) 'max_age': maxAge,
      if (requirementNote != null && requirementNote!.trim().isNotEmpty)
        'applicant_requirement': requirementNote!.trim(),
    };
  }
}

class ApplicantRequirementsForm extends StatefulWidget {
  const ApplicantRequirementsForm({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final ApplicantRequirementsData initial;
  final ValueChanged<ApplicantRequirementsData> onChanged;

  @override
  State<ApplicantRequirementsForm> createState() =>
      ApplicantRequirementsFormState();
}

class ApplicantRequirementsFormState extends State<ApplicantRequirementsForm> {
  static const _chipSelectedBg = Color(0xFFFFEBF0);
  static const _chipUnselectedBg = Color(0xFFF5F5F5);

  int? _gender;
  final _minAgeController = TextEditingController();
  final _maxAgeController = TextEditingController();
  final _noteController = TextEditingController();
  final _formFieldKey = GlobalKey<FormFieldState<String>>();
  bool _expanded = false;

  /// 提交校验失败等场景下由父级调用，展开表单。
  void expandIfCollapsed() {
    if (!_expanded && mounted) {
      setState(() => _expanded = true);
    }
  }

  @override
  void initState() {
    super.initState();
    _applyInitial(widget.initial);
    if (widget.initial.hasAny) {
      _expanded = true;
    }
  }

  @override
  void didUpdateWidget(covariant ApplicantRequirementsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initial != widget.initial) {
      _applyInitial(widget.initial);
    }
  }

  void _applyInitial(ApplicantRequirementsData data) {
    _gender = data.requiredGender;
    _minAgeController.text = data.minAge?.toString() ?? '';
    _maxAgeController.text = data.maxAge?.toString() ?? '';
    _noteController.text = data.requirementNote ?? '';
  }

  void _emit() {
    widget.onChanged(
      ApplicantRequirementsData(
        requiredGender: _gender,
        minAge: int.tryParse(_minAgeController.text.trim()),
        maxAge: int.tryParse(_maxAgeController.text.trim()),
        requirementNote: _noteController.text,
      ),
    );
    _formFieldKey.currentState?.validate();
  }

  String? _validateAgeRange(L10n l10n) {
    final min = int.tryParse(_minAgeController.text.trim());
    final max = int.tryParse(_maxAgeController.text.trim());
    if (min != null && max != null && min > max) {
      return l10n.applicantRequirementsAgeRangeInvalid;
    }
    return null;
  }

  @override
  void dispose() {
    _minAgeController.dispose();
    _maxAgeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.applicantRequirements,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.applicantRequirementsOptionalHint,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.35,
                          color: AppColor.paragraph,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 22,
                  color: AppColor.paragraph,
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: _expanded
              ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                l10n.gender,
                style: TextStyle(fontSize: 14, color: AppColor.title),
              ),
              const SizedBox(height: 8),
              _genderChips(l10n),
              const SizedBox(height: 16),
              Text(
                l10n.ageTitle,
                style: TextStyle(fontSize: 14, color: AppColor.title),
              ),
              const SizedBox(height: 8),
              FormField<String>(
                key: _formFieldKey,
                validator: (_) => _validateAgeRange(l10n),
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _minAgeController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => _emit(),
                              decoration: InputDecoration(
                                hintText: l10n.applicantRequirementsAgeMin,
                                suffixText: l10n.age,
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding:
                                const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '—',
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextFormField(
                              controller: _maxAgeController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => _emit(),
                              decoration: InputDecoration(
                                hintText: l10n.applicantRequirementsAgeMax,
                                suffixText: l10n.age,
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding:
                                const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (state.hasError) ...[
                        const SizedBox(height: 6),
                        Text(
                          state.errorText!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Text(
                l10n.applicantRequirementsNote,
                style: TextStyle(fontSize: 14, color: AppColor.title),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _noteController,
                maxLength: 500,
                maxLines: 4,
                minLines: 3,
                keyboardType: TextInputType.multiline,
                onChanged: (_) => _emit(),
                decoration: OlDealInputDecoration(
                  hintText: l10n.applicantRequirementsNoteHint,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 10,
                  ),
                ),
              ),
            ],
          )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _genderChips(L10n l10n) {
    return Row(
      children: [
        Expanded(
          child: _chipButton(
            label: l10n.searchFilterAny,
            selected: _gender == null,
            onTap: () {
              setState(() => _gender = null);
              _emit();
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _chipButton(
            label: l10n.male,
            selected: _gender == 1,
            onTap: () {
              setState(() => _gender = 1);
              _emit();
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _chipButton(
            label: l10n.female,
            selected: _gender == 2,
            onTap: () {
              setState(() => _gender = 2);
              _emit();
            },
          ),
        ),
      ],
    );
  }

  Widget _chipButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? _chipSelectedBg : _chipUnselectedBg,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: selected ? AppColor.title : AppColor.paragraph,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class ApplicantRequirementsDisplay extends StatelessWidget {
  const ApplicantRequirementsDisplay({
    super.key,
    required this.data,
  });

  static const _boxBg = Color(0xFFFFF8DD);
  static const _boxBorder = Color(0xFFFFE082);
  static const _titleColor = Color(0xFF5D4037);
  static const _bodyColor = Color(0xFF6D4C41);

  final ApplicantRequirementsData data;

  static String genderLabel(L10n l10n, int? gender) {
    switch (gender) {
      case 1:
        return l10n.male;
      case 2:
        return l10n.female;
      default:
        return l10n.searchFilterAny;
    }
  }

  static String ageLabel(L10n l10n, int? minAge, int? maxAge) {
    if (minAge == null && maxAge == null) {
      return l10n.searchFilterAny;
    }
    if (minAge != null && maxAge != null) {
      return l10n.applicantRequirementsAgeRange(minAge, maxAge);
    }
    if (minAge != null) {
      return l10n.applicantRequirementsAgeMinOnly(minAge);
    }
    return l10n.applicantRequirementsAgeMaxOnly(maxAge!);
  }

  @override
  Widget build(BuildContext context) {
    if (!data.hasAny) {
      return const SizedBox.shrink();
    }

    final l10n = L10n.of(context)!;
    final note = data.requirementNote?.trim();
    final showGender = data.requiredGender != null;
    final showAge = data.minAge != null || data.maxAge != null;
    final showNote = note != null && note.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: _boxBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _boxBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.applicantRequirements,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _titleColor,
              ),
            ),
            const SizedBox(height: 6),
            if (showGender || showAge) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showGender)
                    _inlineLine(
                      l10n.gender,
                      genderLabel(l10n, data.requiredGender),
                    ),
                  if (showGender && showAge) const SizedBox(width: 16),
                  if (showAge)
                    _inlineLine(
                      l10n.ageTitle,
                      ageLabel(l10n, data.minAge, data.maxAge),
                    ),
                ],
              ),
              if (showNote) const SizedBox(height: 6),
            ],
            if (showNote)
              ExpandableLabelBodyText(
                label: '${l10n.applicantRequirementsNote}：',
                body: note,
                maxCollapsedLines: 2,
                labelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _titleColor,
                ),
                bodyStyle: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                  color: _bodyColor,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _inlineLine(String label, String value) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label：',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _titleColor,
            ),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: _bodyColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// 发布方申请列表：按申请者要求筛选。
enum ApplicantRequirementFilter {
  all,
  meets,
  notMeets;

  String localizedName(L10n l10n) {
    switch (this) {
      case ApplicantRequirementFilter.all:
        return l10n.all;
      case ApplicantRequirementFilter.meets:
        return l10n.applicantRequirementsMet;
      case ApplicantRequirementFilter.notMeets:
        return l10n.applicantRequirementsNotMet;
    }
  }
}
