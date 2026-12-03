import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/profile_avatar_image.dart';
import '../cubit/edit_patient_cubit.dart';

class EditPatientScreen extends StatelessWidget {
  const EditPatientScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditPatientCubit()..loadPatientData(),
      child: BlocConsumer<EditPatientCubit, EditPatientState>(
        listener: (context, state) {
          if (state is EditPatientSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Changes saved successfully!')),
            );
            Navigator.pop(context);
          } else if (state is EditPatientErrorState) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final cubit = context.read<EditPatientCubit>();
          final isLoading = state is EditPatientLoadingState;

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            appBar: AppBar(
              backgroundColor: AppColors.scaffoldBackground,
              elevation: 0,
              automaticallyImplyLeading: false,
              title: Padding(
                padding: EdgeInsets.only(left: 4.w),
                child: Row(
                  children: [
                    Container(
                      width: 32.r,
                      height: 32.r,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        image: const DecorationImage(
                          image: AssetImage(AppAssets.logo),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Edit Personal Info',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                Padding(
                  padding: EdgeInsets.only(right: 16.w),
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(16.r),
                    child: ProfileAvatarImage(
                      imageFile: cubit.pickedImage,
                      imageUrl: cubit.currentPhotoUrl,
                      fullName: cubit.fullNameController.text,
                      width: 32.r,
                      height: 32.r,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Form(
                  key: cubit.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Stack(
                          children: [
                            ProfileAvatarImage(
                              imageFile: cubit.pickedImage,
                              imageUrl: cubit.currentPhotoUrl,
                              fullName: cubit.fullNameController.text,
                              width: 100.r,
                              height: 100.r,
                              fontSize: 32.sp,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: InkWell(
                                onTap: isLoading
                                    ? null
                                    : () => context
                                          .read<EditPatientCubit>()
                                          .pickImage(),
                                borderRadius: BorderRadius.circular(20.r),
                                child: Container(
                                  padding: EdgeInsets.all(6.r),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryDark,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.surfaceWhite,
                                      width: 2.w,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.camera_alt,
                                    color: AppColors.surfaceWhite,
                                    size: 16.sp,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24.h),
                      Text(
                        'FULL NAME *',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      TextFormField(
                        controller: cubit.fullNameController,
                        validator: (value) => AppValidators.validateRequired(
                          value,
                          fieldName: 'Full name',
                        ),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.person_outline,
                            size: 20.sp,
                            color: AppColors.textSecondary,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'DATE OF BIRTH *',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      TextFormField(
                        controller: cubit.dateOfBirthController,
                        readOnly: true,
                        onTap: () => cubit.pickDateOfBirth(context),
                        validator: (value) => AppValidators.validateRequired(
                          value,
                          fieldName: 'Date of birth',
                        ),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.cake_outlined,
                            size: 20.sp,
                            color: AppColors.textSecondary,
                          ),
                          suffixIcon: Icon(
                            Icons.calendar_today_outlined,
                            size: 18.sp,
                            color: AppColors.textSecondary,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'PHONE NUMBER *',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      TextFormField(
                        controller: cubit.phoneNumberController,
                        keyboardType: TextInputType.phone,
                        validator: AppValidators.validatePhone,
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                            size: 20.sp,
                            color: AppColors.textSecondary,
                          ),
                          suffixText: 'Verified',
                          suffixStyle: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.success,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'BLOOD GROUP (OPTIONAL)',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${cubit.selectedBloodGroup} (${cubit.selectedBloodGroup.endsWith('-') ? 'Negative' : 'Positive'})',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primaryMedium,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10.h,
                          crossAxisSpacing: 10.w,
                          childAspectRatio: 2.3,
                        ),
                        itemCount: EditPatientCubit.bloodGroups.length,
                        itemBuilder: (context, index) {
                          final group = EditPatientCubit.bloodGroups[index];
                          final isSelected = cubit.selectedBloodGroup == group;

                          return InkWell(
                            onTap: () => cubit.changeBloodGroup(group),
                            borderRadius: BorderRadius.circular(24.r),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryMedium
                                    : AppColors.surfaceWhite,
                                borderRadius: BorderRadius.circular(24.r),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryMedium
                                      : AppColors.surfaceGrayBlue,
                                  width: 1.w,
                                ),
                              ),
                              child: Text(
                                group,
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: isSelected
                                      ? AppColors.surfaceWhite
                                      : AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 24.h),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryMedium,
                          minimumSize: Size(double.infinity, 52.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        onPressed: isLoading ? null : cubit.savePatientData,
                        child: isLoading
                            ? SizedBox(
                                width: 22.r,
                                height: 22.r,
                                child: const CircularProgressIndicator(
                                  color: AppColors.surfaceWhite,
                                  strokeWidth: 2,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.save,
                                    color: AppColors.surfaceWhite,
                                    size: 18.sp,
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    'Save Changes',
                                    style: AppTextStyles.buttonText.copyWith(
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      SizedBox(height: 12.h),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Cancel',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
