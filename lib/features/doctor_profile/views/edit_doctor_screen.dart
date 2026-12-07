import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/profile_avatar_image.dart';
import '../cubit/edit_doctor_cubit.dart';

class EditDoctorScreen extends StatelessWidget {
  const EditDoctorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditDoctorCubit()..loadDoctorData(),
      child: BlocConsumer<EditDoctorCubit, EditDoctorState>(
        listener: (context, state) {
          if (state is EditDoctorSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Doctor profile updated successfully!'),
              ),
            );
            Navigator.pop(context);
          } else if (state is EditDoctorErrorState) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final cubit = context.read<EditDoctorCubit>();
          final isLoading = state is EditDoctorLoadingState;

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
                      fullName: cubit.nameAndTitleController.text,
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
                      Container(
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: AppColors.roleSwitcherBg,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: AppColors.surfaceGrayBlue,
                            width: 1.w,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8.r),
                              decoration: const BoxDecoration(
                                color: AppColors.surfaceGrayBlue,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.verified_user_outlined,
                                color: AppColors.primaryMedium,
                                size: 18.sp,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Verified Practitioner',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    'Changes are updated across the patient discovery network',
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_back_ios_new,
                              size: 14.sp,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Center(
                        child: Stack(
                          children: [
                            ProfileAvatarImage(
                              imageFile: cubit.pickedImage,
                              imageUrl: cubit.currentPhotoUrl,
                              fullName: cubit.nameAndTitleController.text,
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
                                          .read<EditDoctorCubit>()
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
                        'FULL NAME & TITLE *',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      TextFormField(
                        controller: cubit.nameAndTitleController,
                        validator: (value) => AppValidators.validateRequired(
                          value,
                          fieldName: 'Full name & title',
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
                        'MEDICAL SPECIALTY *',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      TextFormField(
                        controller: cubit.specialtyController,
                        validator: (value) => AppValidators.validateRequired(
                          value,
                          fieldName: 'Medical specialty',
                        ),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.medical_services_outlined,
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'CLINICAL EXPERIENCE *',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Years in Practice',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      TextFormField(
                        controller: cubit.experienceController,
                        keyboardType: TextInputType.number,
                        validator: (value) => AppValidators.validateRequired(
                          value,
                          fieldName: 'Clinical experience',
                        ),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.military_tech_outlined,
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
                        'PHONE NUMBER *',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      TextFormField(
                        controller: cubit.phoneController,
                        keyboardType: TextInputType.phone,
                        validator: AppValidators.validatePhone,
                        decoration: InputDecoration(
                          hintText: 'e.g. 01000000000',
                          hintStyle: AppTextStyles.caption,
                          prefixIcon: Icon(
                            Icons.phone_outlined,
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
                      SizedBox(height: 28.h),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryMedium,
                          elevation: 0,
                          minimumSize: Size(double.infinity, 52.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        onPressed: isLoading ? null : cubit.saveDoctorData,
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
                                    Icons.check_circle_outline,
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
