import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../controller/cubit/prescription_cubit.dart';
import '../../records/data/models/patient.dart';
import '../../records/widgets/patient_avatar.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/cubit/prescription_state.dart';

class WritePrescriptionScreen extends StatelessWidget {
  const WritePrescriptionScreen({super.key, required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PrescriptionCubit(),
      child: _WritePrescriptionView(patient: patient),
    );
  }
}

class _WritePrescriptionView extends StatefulWidget {
  const _WritePrescriptionView({required this.patient});

  final Patient patient;

  @override
  State<_WritePrescriptionView> createState() => _WritePrescriptionViewState();
}

class _WritePrescriptionViewState extends State<_WritePrescriptionView> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  // الاقتراحات
  final List<String> _suggestions = [
    'as needed',
    'twice daily',
    'before meals',
  ];

  @override
  void initState() {
    super.initState();

    // تحديث الشاشة عند ظهور أو اختفاء الكيبورد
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

  // إرسال الروشتة
  void _addToDraft() {
    // لو الخانة فاضية مفيش حاجة تتبعت
    if (_controller.text.trim().isEmpty) {
      return;
    }

    // الكيوبت هو اللي بيقسم السطور وبيضيفها للقائمة
    context.read<PrescriptionCubit>().addToDraft(_controller.text);

    _controller.clear();

    _focusNode.unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Added to this draft only. Nothing has been sent.'),
      ),
    );
  }

  // إضافة اقتراح إلى النص
  void _addSuggestion(String text) {
    String currentText = _controller.text;
    String newText;

    if (currentText.isEmpty || currentText.endsWith(' ')) {
      newText = currentText + text;
    } else {
      newText = '$currentText $text';
    }

    _controller.text = newText;

    // وضع مؤشر الكتابة في نهاية النص
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: newText.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,

      appBar: _buildAppBar(),

      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // لما ادوس بره مكان كتابة الروشتات هيقفل الكيبورد
        onTap: () {
          FocusScope.of(context).unfocus();
        },

        child: Column(
          children: [
            _buildPatientInfo(),

            Expanded(child: _buildPad()),

            _buildDraftButton(),

            // إظهار الاقتراحات عند فتح الكيبورد
            if (_focusNode.hasFocus) _buildSuggestions(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      // backgroundColor: AppColors.surfaceWhite,
      //surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleSpacing: 0,

      leading: IconButton(
        tooltip: 'Back',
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

          Text('Write Prescription', style: AppTextStyles.headlineSmall),
        ],
      ),

      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),

          child: CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.roleSwitcherBg,
            backgroundImage: AssetImage(AppAssets.doctorJaneAvatar),
          ),
        ),
      ],
    );
  }

  //
  Widget _buildPatientInfo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          PatientAvatar(patient: widget.patient, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.patient.name,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '(${widget.patient.age} yrs)',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Draft only - not delivered',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ],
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
          // عنوان مساحة الروشتة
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

              Text('Dr. Jane Smith', style: AppTextStyles.bodySmall),
            ],
          ),

          const Divider(color: AppColors.surfaceGrayBlue),

          // مساحة كتابة الروشته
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
                    // عرض الأدوية اللي تم إرسالها (من الكيوبت)
                    BlocBuilder<PrescriptionCubit, PrescriptionState>(
                      builder: (context, state) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (String item in state.draftItems)
                              _buildDraftItem(item),
                          ],
                        );
                      },
                    ),

                    // خانة كتابة الدوا
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 14, right: 10),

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

  // شكل الدوا بعد إرساله
  Widget _buildDraftItem(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),

      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.surfaceGrayBlue)),
      ),

      child: Row(
        children: [
          const CircleAvatar(
            radius: 3,
            backgroundColor: AppColors.primaryMedium,
          ),

          const SizedBox(width: 10),

          Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),

          const Icon(
            Icons.check_circle_outline,
            size: 20,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }

  // الارسال
  Widget _buildDraftButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),

      child: GestureDetector(
        onTap: _addToDraft,

        child: Container(
          height: 52,

          decoration: BoxDecoration(
            gradient: AppGradients.primaryButtonGradient,
            borderRadius: BorderRadius.circular(30),
          ),

          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              const Icon(
                Icons.send_outlined,
                size: 20,
                color: AppColors.surfaceWhite,
              ),

              const SizedBox(width: 10),

              Text('Add to Draft', style: AppTextStyles.buttonText),
            ],
          ),
        ),
      ),
    );
  }

  // الاقتراحات اللي ممكن تتكتب على طول في الروشتات
  Widget _buildSuggestions() {
    return Container(
      width: double.infinity,

      color: AppColors.roleSwitcherBg,

      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

      child: Wrap(
        spacing: 8,

        children: [
          for (String suggestion in _suggestions)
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
