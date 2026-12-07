import 'package:clinicflow/features/prescriptions_uploads/screens/write_prescription_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/file_launcher.dart';
import '../controller/cubit/consultation_cubit.dart';
import '../controller/cubit/consultation_state.dart';
import '../data/models/patient.dart';
import '../widgets/consultation_tabs.dart';
import '../widgets/create_prescription_button.dart';
import '../widgets/document_tile.dart';
import '../widgets/patient_header_card.dart';
import '../widgets/section_header.dart';

class ActiveConsultationScreen extends StatelessWidget {
  const ActiveConsultationScreen({super.key, required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ConsultationCubit(patient)..loadRecords(),
      child: const _ConsultationView(),
    );
  }
}

class _ConsultationView extends StatelessWidget {
  const _ConsultationView();

  @override
  Widget build(BuildContext context) {
    final patient = context.read<ConsultationCubit>().state.patient;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              title: patient.isActiveConsultation
                  ? 'Active Consultation'
                  : 'Patient Record',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  children: [
                    _QueueRow(patient: patient),
                    const SizedBox(height: 12),
                    PatientHeaderCard(patient: patient),
                    const SizedBox(height: 16),
                    BlocBuilder<ConsultationCubit, ConsultationState>(
                      builder: (context, state) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ConsultationTabs(
                              selected: state.tab,
                              onChanged: context
                                  .read<ConsultationCubit>()
                                  .selectTab,
                            ),
                            const SizedBox(height: 20),

                            if (state.status == ConsultationStatus.initial ||
                                state.status == ConsultationStatus.loading)
                              const Center(child: CircularProgressIndicator())
                            else if (state.status == ConsultationStatus.failure)
                              Center(
                                child: Column(
                                  children: [
                                    Text(
                                      state.errorMessage ??
                                          'Unable to load medical records',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.bodySmall,
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        context
                                            .read<ConsultationCubit>()
                                            .loadRecords();
                                      },
                                      child: const Text('Try Again'),
                                    ),
                                  ],
                                ),
                              )
                            else if (state.tab == ConsultationTab.prescriptions)
                              _PrescriptionsTab(
                                patientId: patient.id,
                                prescriptions: state.prescriptions,
                                labReports: state.labReports,
                              )
                            else
                              _LabTestsTab(labReports: state.labReports),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: CreatePrescriptionButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          WritePrescriptionScreen(patientId: patient.id),
                    ),
                  );
                  if (context.mounted) {
                    context.read<ConsultationCubit>().loadRecords();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 4.h, 16.w, 4.h),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
            color: AppColors.textPrimary,
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: Image.asset(
              AppAssets.clinicFlowLogo,
              width: 34.r,
              height: 34.r,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            title,
            style: AppTextStyles.titleLarge.copyWith(fontSize: 16.sp),
          ),
        ],
      ),
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              Icon(
                Icons.arrow_back_rounded,
                size: 16.sp,
                color: AppColors.primaryMedium,
              ),
              SizedBox(width: 4.w),
              Text(
                'Queue',
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryMedium,
                ),
              ),
            ],
          ),
        ),
        if (patient.isActiveConsultation)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.surfaceGrayBlue),
            ),
            child: Row(
              children: [
                Container(
                  width: 7.r,
                  height: 7.r,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 6.w),
                Text(
                  (patient.consultationRoom?.trim().isNotEmpty ?? false)
                      ? 'IN CONSULTATION: ${patient.consultationRoom!.toUpperCase()}'
                      : 'IN CONSULTATION',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 9.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryMedium,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PrescriptionsTab extends StatelessWidget {
  const _PrescriptionsTab({
    required this.patientId,
    required this.prescriptions,
    required this.labReports,
  });

  final String patientId;
  final List<Prescription> prescriptions;
  final List<LabReport> labReports;

  String _prescriptionSubtitle(Prescription p) {
    final medsText = p.medications.isNotEmpty
        ? p.medications.join(', ')
        : (p.notes?.trim() ?? '');
    final dateText = DateFormatter.date(p.date);
    if (medsText.isEmpty) return dateText;
    return p.medications.length > 1
        ? '${p.medications.length} medications • $medsText'
        : '$dateText • $medsText';
  }

  @override
  Widget build(BuildContext context) {
    final recentLabs = labReports.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Active & Past Medications',
          trailing: '${prescriptions.length} on file',
        ),
        if (prescriptions.isEmpty)
          const _EmptyHint('No prescriptions on file')
        else
          for (final p in prescriptions)
            DocumentTile(
              icon: Icons.medication_outlined,
              iconColor: AppColors.primaryMedium,
              iconBackground: AppColors.roleSwitcherBg,
              title: p.title,
              subtitle: _prescriptionSubtitle(p),
              trailing: Icon(
                Icons.edit_outlined,
                size: 18.sp,
                color: AppColors.primaryMedium,
              ),
              onTap: () async {
                final updated = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WritePrescriptionScreen(
                      patientId: patientId,
                      recordId: p.id,
                      initialMedications: p.medications,
                    ),
                  ),
                );
                if (updated == true && context.mounted) {
                  context.read<ConsultationCubit>().loadRecords();
                }
              },
            ),
        SizedBox(height: 10.h),
        const SectionHeader(title: 'Recent Lab Reports'),
        if (recentLabs.isEmpty)
          const _EmptyHint('No lab reports yet')
        else
          for (final l in recentLabs) _LabTile(report: l),
      ],
    );
  }
}

class _LabTestsTab extends StatelessWidget {
  const _LabTestsTab({required this.labReports});

  final List<LabReport> labReports;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Lab Reports (PDFs)',
          trailing: '${labReports.length} on file',
        ),
        if (labReports.isEmpty)
          const _EmptyHint('No lab reports on file')
        else
          for (final l in labReports) _LabTile(report: l),
      ],
    );
  }
}

class _LabTile extends StatelessWidget {
  const _LabTile({required this.report});

  final LabReport report;

  @override
  Widget build(BuildContext context) {
    final hasFile =
        report.fileUrl != null && report.fileUrl!.trim().isNotEmpty;

    return DocumentTile(
      icon: Icons.description_outlined,
      iconColor: AppColors.error,
      iconBackground: AppColors.surfaceGrayBlue,
      title: report.title,
      subtitle:
          '${DateFormatter.monthShort(report.date)} ${report.date.day}, ${report.date.year}',
      onTap: () => FileLauncher.openUrl(context, report.fileUrl),
      trailing: Icon(
        hasFile ? Icons.open_in_new_rounded : Icons.attach_file_outlined,
        size: 18.sp,
        color: hasFile ? AppColors.primaryMedium : AppColors.textMuted,
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Center(
        child: Text(
          text,
          style: AppTextStyles.bodySmall.copyWith(fontSize: 12.sp),
        ),
      ),
    );
  }
}
