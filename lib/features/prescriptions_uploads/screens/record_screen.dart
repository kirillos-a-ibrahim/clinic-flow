import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/file_launcher.dart';
import '../../../core/widgets/profile_avatar_image.dart';
import '../../patient_home/widgets/patient_nav_bar.dart';
import '../controller/cubit/record_state.dart';
import '../controller/cubit/record_cubit.dart';

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});

  Future<void> _uploadLab(BuildContext context) async {
    final cubit = context.read<RecordsCubit>();
    if (cubit.state.isUploading) return;

    PlatformFile? file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (file == null || file.path == null) {
      return;
    }

    if (!context.mounted) return;

    try {
      await cubit.uploadRecord(
        file: File(file.path!),
        title: file.name,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lab file uploaded')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to upload lab file')),
      );
    }
  }

  // عدد الروشتات
  int _prescriptionsCount(List<RecordItem> records) {
    int count = 0;
    for (RecordItem item in records) {
      if (item.isPrescription) {
        count++;
      }
    }
    return count;
  }

  // الملفات الموجوده في كل خانه
  List<RecordItem> _filteredRecords(RecordsState state) {
    if (state.selectedCategory == 0) {
      return state.records;
    }

    List<RecordItem> list = [];
    for (RecordItem item in state.records) {
      if (state.selectedCategory == 1 && item.isPrescription) {
        list.add(item);
      }
      if (state.selectedCategory == 2 && !item.isPrescription) {
        list.add(item);
      }
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecordsCubit(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: SafeArea(
              child: BlocBuilder<RecordsCubit, RecordsState>(
                builder: (context, state) {
                  List<RecordItem> items = _filteredRecords(state);

                  return Column(
                    children: [
                      apbar(context),
                      categoriesTitle(),
                      categories(state, context),
                      const SizedBox(height: 12),
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.primaryMedium,
                          onRefresh: () => context
                              .read<RecordsCubit>()
                              .loadRecords(showLoader: false),
                          child: state.isLoading
                              ? const Center(
                                  child: CircularProgressIndicator(),
                                )
                              : state.errorMessage != null && items.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 60,
                                  ),
                                  children: [
                                    Column(
                                      children: [
                                        Text(
                                          state.errorMessage!,
                                          textAlign: TextAlign.center,
                                          style: AppTextStyles.bodyMedium
                                              .copyWith(color: AppColors.error),
                                        ),
                                        const SizedBox(height: 8),
                                        TextButton(
                                          onPressed: () => context
                                              .read<RecordsCubit>()
                                              .loadRecords(),
                                          child: const Text('Try Again'),
                                        ),
                                      ],
                                    ),
                                  ],
                                )
                              : items.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 60,
                                  ),
                                  children: [
                                    Column(
                                      children: [
                                        const Icon(
                                          Icons.folder_open_outlined,
                                          size: 48,
                                          color: AppColors.textMuted,
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'No records found',
                                          style: AppTextStyles.titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Your prescriptions and uploaded lab results will appear here.',
                                          textAlign: TextAlign.center,
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ],
                                )
                              : ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    4,
                                    16,
                                    90,
                                  ),
                                  children: [
                                    for (RecordItem item in items)
                                      recordcard(item, context),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            floatingActionButton: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: uploadButton(context),
            ),

            bottomNavigationBar: PatientNavBar(
              currentIndex: 2,
              onTap: (index) {
                if (index == 0) {
                  Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.patientHome,
                  );
                } else if (index == 1) {
                  Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.confirmedAppointment,
                  );
                } else if (index == 3) {
                  Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.patientProfile,
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }

  // الهيدر (اللوجو + الإشعارات + الصورة)
  PreferredSizeWidget apbar(BuildContext context) {
    return AppBar(
      centerTitle: false,
      titleSpacing: 16,
      toolbarHeight: 64,
      automaticallyImplyLeading: false, // يلغي سهم الرجوع التلقائي
      // backgroundColor: AppColors.surfaceWhite,
      title: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              AppAssets.clinicFlowLogo,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(width: 10),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ClinicFlow', style: AppTextStyles.bodySmall),
              Text('Records', style: AppTextStyles.headlineSmall),
            ],
          ),
        ],
      ),

      actions: [
        // جرس الإشعارات مع النقطة الحمراء
        GestureDetector(
          onTap: () =>
              Navigator.pushNamed(context, AppRoutes.patientNotifications),
          child: Stack(
            children: [
              const Icon(
                Icons.notifications_none,
                size: 28,
                color: AppColors.textPrimary,
              ),

              Positioned(
                top: 2,
                right: 3,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 14),

        GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.patientProfile),
          child: BlocBuilder<RecordsCubit, RecordsState>(
            builder: (context, state) {
              return ProfileAvatarImage(
                imageUrl: state.patientPhotoUrl,
                fullName: state.patientName,
                width: 40,
                height: 40,
                fontSize: 14,
              );
            },
          ),
        ),

        const SizedBox(width: 16),
      ],
    );
  }

  Widget categoriesTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),

      child: Row(
        children: [
          Text('Categories', style: AppTextStyles.titleLarge),
          const Spacer(),
          Text('Tap to filter', style: AppTextStyles.caption),
        ],
      ),
    );
  }

  // الخانات
  Widget categories(RecordsState state, BuildContext context) {
    return SizedBox(
      height: 56,

      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),

        children: [
          filter(0, 'All Files', Icons.folder, state, context),

          filter(
            1,
            'Doctor Prescriptions (${_prescriptionsCount(state.records)})',
            Icons.assignment_outlined,
            state,
            context,
          ),

          filter(2, 'Patient Labs', Icons.biotech_outlined, state, context),
        ],
      ),
    );
  }

  Widget filter(
    int index,
    String label,
    IconData icon,
    RecordsState state,
    BuildContext context,
  ) {
    bool isSelected = state.selectedCategory == index;

    return Padding(
      padding: const EdgeInsets.only(right: 8),

      child: GestureDetector(
        onTap: () {
          context.read<RecordsCubit>().changeCategory(index);
        },

        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),

          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryMedium
                : AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(20),
          ),

          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? AppColors.surfaceWhite
                    : AppColors.textPrimary,
              ),

              const SizedBox(width: 6),

              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.surfaceWhite
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // شكل كل ملف متسجل
  Widget recordcard(RecordItem item, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        children: [
          // أيقونة نوع الملف
          Container(
            width: 46,
            height: 46,

            decoration: BoxDecoration(
              color: item.isPrescription
                  ? const Color(0xFFEDE9FE)
                  : AppColors.primaryMint.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(
              item.isPrescription
                  ? Icons.assignment_outlined
                  : Icons.biotech_outlined,
              color: item.isPrescription
                  ? const Color(0xFF7C3AED)
                  : AppColors.primaryMedium,
            ),
          ),

          const SizedBox(width: 12),

          // الاسم والتاريخ
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleLarge.copyWith(fontSize: 15),
                      ),
                    ),

                    // علامة NEW
                    if (item.isNew) ...[
                      const SizedBox(width: 6),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),

                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),

                        child: Text(
                          'NEW',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 4),

                Text(item.date, style: AppTextStyles.bodySmall),
                if (item.notes != null && item.notes!.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.notes!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 8),

          if (!item.isPrescription || (item.fileUrl?.trim().isNotEmpty ?? false))
            GestureDetector(
              onTap: () => FileLauncher.openUrl(context, item.fileUrl),
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.roleSwitcherBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.file_download_outlined,
                  size: 20,
                  color: AppColors.primaryMedium,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget uploadButton(BuildContext context) {
    final isUploading = context.watch<RecordsCubit>().state.isUploading;

    return FloatingActionButton.extended(
      onPressed: isUploading ? null : () => _uploadLab(context),
      backgroundColor: AppColors.primaryMedium,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      icon: isUploading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.surfaceWhite,
              ),
            )
          : const Icon(
              Icons.add_circle_outline,
              color: AppColors.surfaceWhite,
            ),
      label: Text(
        isUploading ? 'Uploading...' : 'Upload Lab',
        style: AppTextStyles.buttonText,
      ),
    );
  }
}
