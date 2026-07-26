import 'package:expend/constants/colors.dart';
import 'package:expend/model/category.model.dart';
import 'package:expend/repositories/category.repository.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:expend/widgets/textfield.dart';
import 'package:expend/widgets/button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddCategorySheet extends StatefulWidget {
  final String type; // 'income' or 'expense'
  final VoidCallback onAdded;
  final Category? category; // Nullable category for edit mode

  const AddCategorySheet({
    super.key,
    required this.type,
    required this.onAdded,
    this.category,
  });

  @override
  State<AddCategorySheet> createState() => _AddCategorySheetState();
}

class _AddCategorySheetState extends State<AddCategorySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  int _selectedIconIndex = 0;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.category?.title ?? '');
    _descController = TextEditingController(text: widget.category?.description ?? '');
    
    if (widget.category != null) {
      final index = FinanceIcon.values.indexWhere((e) => e.name == widget.category!.icon);
      if (index != -1) {
        _selectedIconIndex = index;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final category = Category(
        id: widget.category?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        icon: FinanceIcon.values[_selectedIconIndex].name,
        type: widget.type,
        isDefault: widget.category?.isDefault ?? false,
      );
      await CategoryRepository.instance.saveCategory(category);
      widget.onAdded();
    }
  }

  void _showIconSelectionSheet() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColor.CARD_BACKGROUND_COLOR,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Select Category Icon',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: FinanceIcon.values.asMap().entries.map((entry) {
                      final index = entry.key;
                      final financeIcon = entry.value;
                      final isSelected = index == _selectedIconIndex;

                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _selectedIconIndex = index;
                          });
                          Navigator.pop(context);
                        },
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF2A2E3D)
                                : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF4FA0F9)
                                  : Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                          child: Center(
                            child: financeIcon.svg(
                              width: 18,
                              height: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.category != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppColor.CARD_BACKGROUND_COLOR,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isEditMode ? 'Edit Category' : 'Create New Category',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _titleController,
                            label: 'Category Name',
                            hint: 'e.g. Subscriptions',
                            validator: (val) => val == null || val.trim().isEmpty
                                ? 'Name is required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: _showIconSelectionSheet,
                          child: Container(
                            height: 54,
                            width: 54,
                            decoration: BoxDecoration(
                              color: AppColor.CARD_BACKGROUND_COLOR,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.05),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: FinanceIcon.values[_selectedIconIndex].svg(
                              width: 18,
                              height: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _descController,
                      label: 'Description',
                      hint: 'e.g. Netflix, Spotify etc.',
                      validator: (val) => val == null || val.trim().isEmpty
                          ? 'Description is required'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      onPressed: _submit,
                      text: isEditMode ? 'Save Changes' : 'Add Category',
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
