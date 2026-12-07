import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/profile_avatar_image.dart';
import '../controller/cubit/prescription_cubit.dart';
import '../controller/cubit/prescription_state.dart';

class WritePrescriptionScreen extends StatelessWidget {
  final String patientId;
  final String? recordId;
  final List<String>? initialMedications;

  const WritePrescriptionScreen({
    super.key,
    required this.patientId,
    this.recordId,
    this.initialMedications,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PrescriptionCubit(
        patientId: patientId,
        doctorId: FirebaseAuth.instance.currentUser!.uid,
        recordId: recordId,
        initialMedications: initialMedications,
      ),
      child: const _WritePrescriptionView(),
    );
  }
}

class _WritePrescriptionView extends StatefulWidget {
  const _WritePrescriptionView();

  @override
  State<_WritePrescriptionView> createState() => _WritePrescriptionViewState();
}

class _WritePrescriptionViewState extends State<_WritePrescriptionView> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  final List<String> _suggestions = [
    'as needed',
    'twice daily',
    'before meals',
  ];

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _addDraftMedication() {
    if (_controller.text.trim().isEmpty) return;
    context.read<PrescriptionCubit>().addMedications(_controller.text);
    _controller.clear();
  }

  Future<void> _savePrescription() async {
    final cubit = context.read<PrescriptionCubit>();
    if (cubit.state.isSaving) return;

    try {
      final saved = await cubit.savePrescription(_controller.text);
      if (!mounted) return;

      if (!saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least one medication')),
        );
        return;
      }

      _controller.clear();
      _focusNode.unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cubit.isEditMode
                ? 'Prescription updated'
                : 'Prescription sent to patient',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cubit.isEditMode
                ? 'Failed to update prescription'
                : 'Failed to send prescription',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final cubit = context.read<PrescriptionCubit>();
    if (cubit.state.isSaving || !cubit.isEditMode) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Prescription'),
          content: const Text(
            'Are you sure you want to delete this prescription?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await cubit.deletePrescription();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Prescription deleted')));
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete prescription')),
      );
    }
  }

  void _addSuggestion(String text) {
    final currentText = _controller.text;
    final newText = (currentText.isEmpty || currentText.endsWith(' '))
        ? currentText + text
        : '$currentText $text';

    _controller.text = newText;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: newText.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = context.read<PrescriptionCubit>().isEditMode;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: _buildAppBar(isEditMode),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Column(
          children: [
            _buildPatientInfo(),
            Expanded(child: _buildPad()),
            _buildSendButton(isEditMode),
            if (isEditMode && !_focusNode.hasFocus) _buildDeleteButton(),
            if (_focusNode.hasFocus) _buildSuggestions(),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isEditMode) {
    return AppBar(
      centerTitle: false,
      titleSpacing: 0,
      leading: IconButton(
        onPressed: () {
          Navigator.pop(context);
        },
        icon: const Icon(Icons.arrow_back),
      ),
      title: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              AppAssets.clinicFlowLogo,
              width: 34,
              height: 34,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            isEditMode ? 'Edit Prescription' : 'Write Prescription',
            style: AppTextStyles.headlineSmall,
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: BlocBuilder<PrescriptionCubit, PrescriptionState>(
            builder: (context, state) {
              return ProfileAvatarImage(
                imageUrl: state.doctorPhotoUrl,
                fullName: state.doctorName,
                width: 36,
                height: 36,
                fontSize: 13,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPatientInfo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: BlocBuilder<PrescriptionCubit, PrescriptionState>(
        builder: (context, state) {
          return Row(
            children: [
              Stack(
                children: [
                  ProfileAvatarImage(
                    imageUrl: state.patientPhotoUrl,
                    fullName: state.patientName,
                    width: 44,
                    height: 44,
                    fontSize: 15,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: AppColors.primaryMedium,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.scaffoldBackground,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(state.patientName, style: AppTextStyles.titleLarge),
                      const SizedBox(width: 6),
                      Text(
                        '(${state.patientAge})',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 14,
                        color: AppColors.primaryMedium,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        state.patientBloodGroup.isNotEmpty
                            ? 'Active Record • Blood ${state.patientBloodGroup}'
                            : 'Active Record',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primaryMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPad() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceGrayBlue),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.edit_note,
                size: 18,
                color: AppColors.primaryMedium,
              ),
              const SizedBox(width: 6),
              Text(
                'PRESCRIPTION PAD',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.primaryMedium,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              BlocBuilder<PrescriptionCubit, PrescriptionState>(
                builder: (context, state) {
                  return Text(state.doctorName, style: AppTextStyles.bodySmall);
                },
              ),
            ],
          ),
          const Divider(color: AppColors.surfaceGrayBlue),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _focusNode.requestFocus();
              },
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BlocBuilder<PrescriptionCubit, PrescriptionState>(
                      builder: (context, state) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (
                              int i = 0;
                              i < state.draftMedications.length;
                              i++
                            )
                              _buildDraftItem(
                                index: i,
                                text: state.draftMedications[i],
                              ),
                          ],
                        );
                      },
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(right: 10),
                          child: CircleAvatar(
                            radius: 3,
                            backgroundColor: AppColors.primaryMedium,
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            autofocus: false,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            textCapitalization: TextCapitalization.sentences,
                            cursorColor: AppColors.primaryMedium,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: AppColors.primaryMedium,
                            ),
                            decoration: InputDecoration(
                              hintText:
                                  'Write medication, dose and frequency...',
                              hintStyle: AppTextStyles.bodyLarge.copyWith(
                                color: AppColors.textMuted,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _addDraftMedication,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.roleSwitcherBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.add_rounded,
                                  size: 16,
                                  color: AppColors.primaryMedium,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  'Add',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primaryMedium,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDraftItem({required int index, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.surfaceGrayBlue)),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.roleSwitcherBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${index + 1}',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryMedium,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
          IconButton(
            onPressed: () {
              context.read<PrescriptionCubit>().removeMedication(index);
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColors.error,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendButton(bool isEditMode) {
    return BlocBuilder<PrescriptionCubit, PrescriptionState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: GestureDetector(
            onTap: state.isSaving ? null : _savePrescription,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                gradient: AppGradients.primaryButtonGradient,
                borderRadius: BorderRadius.circular(30),
              ),
              child: state.isSaving
                  ? const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.surfaceWhite,
                        ),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isEditMode
                              ? Icons.check_circle_outline
                              : Icons.send_outlined,
                          size: 20,
                          color: AppColors.surfaceWhite,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          isEditMode
                              ? 'Save Changes'
                              : 'Send Prescription to Patient',
                          style: AppTextStyles.buttonText,
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDeleteButton() {
    return BlocBuilder<PrescriptionCubit, PrescriptionState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: state.isSaving ? null : _confirmDelete,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(
                  color: AppColors.error.withValues(alpha: 0.35),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(
                'Delete Prescription',
                style: AppTextStyles.buttonText.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSuggestions() {
    return Container(
      width: double.infinity,
      color: AppColors.roleSwitcherBg,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        children: [
          for (final suggestion in _suggestions)
            ActionChip(
              label: Text(suggestion, style: AppTextStyles.bodySmall),
              backgroundColor: AppColors.surfaceWhite,
              side: BorderSide.none,
              onPressed: () {
                _addSuggestion(suggestion);
              },
            ),
        ],
      ),
    );
  }
}
