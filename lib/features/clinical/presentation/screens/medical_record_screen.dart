import 'dart:io';
import '../../../../core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tele_care/features/clinical/presentation/cubit/medical_record_cubit.dart';
import 'package:tele_care/features/clinical/presentation/cubit/medical_record_state.dart';
import 'package:tele_care/features/clinical/data/models/medical_record_model.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../../repositories/storage_repository.dart';
import '../../../../core/utils/pdf_generator.dart';

class MedicalRecordScreen extends StatefulWidget {
  final String patientId;
  final String doctorId;
  final String patientName;
  final String specialization;
  final bool isDoctor;

  const MedicalRecordScreen({
    super.key,
    required this.patientId,
    required this.doctorId,
    required this.patientName,
    required this.specialization,
    required this.isDoctor,
  });

  @override
  State<MedicalRecordScreen> createState() => _MedicalRecordScreenState();
}

class _MedicalRecordScreenState extends State<MedicalRecordScreen> {
  @override
  void initState() {
    super.initState();
    context.read<MedicalRecordCubit>().loadMedicalRecord(widget.patientId, widget.doctorId);
  }

  bool get _isDermatology => widget.specialization.toLowerCase().contains('جلد') || 
                            widget.specialization.toLowerCase().contains('dermato');
  
  bool get _isObstetrics => widget.specialization.toLowerCase().contains('نساء') || 
                           widget.specialization.toLowerCase().contains('obstetic');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      appBar: CustomAppBar(
        title: context.tr('medical_file'),
        actions: [
          if (widget.isDoctor && _isObstetrics)
            IconButton(
              icon: const Icon(Icons.settings, color: AppColors.surface),
              onPressed: () => _showMetadataDialog(context),
            ),
        ],
      ),
      body: BlocBuilder<MedicalRecordCubit, MedicalRecordState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final record = state.currentRecord;

          if (record == null) {
            return _buildEmptyState();
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_isObstetrics) _buildObstetricsSummary(record),
              if (_isDermatology) _buildDermatologyGallery(record),
              const SizedBox(height: 24),
              _buildTimeline(record),
            ],
          );
        },
      ),
      floatingActionButton: widget.isDoctor
          ? FloatingActionButton.extended(
              onPressed: () => _showAddVisitDialog(context),
              label: Text(context.tr('add_visit')),
              icon: const Icon(Icons.add),
              backgroundColor: AppColors.primary,
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medical_information_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            context.tr('no_data'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (widget.isDoctor) ...[
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _isObstetrics ? _showMetadataDialog(context) : _initializeRecord(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(_isObstetrics ? context.tr('pregnancy_tracking') : context.tr('confirm')),
            ),
          ],
        ],
      ),
    );
  }

  void _initializeRecord() {
    context.read<MedicalRecordCubit>().createOrUpdateRecord(
      patientId: widget.patientId,
      doctorId: widget.doctorId,
      specialization: widget.specialization,
      metadata: {},
    );
  }

  Widget _buildObstetricsSummary(MedicalRecord record) {
    final metadata = record.metadata;
    final lmpStr = metadata['lmp'] ?? '';
    final eddStr = metadata['edd'] ?? '';
    
    int week = 0;
    if (lmpStr.isNotEmpty) {
      try {
        final lmpDate = DateTime.parse(lmpStr);
        week = (DateTime.now().difference(lmpDate).inDays / 7).floor();
      } catch (_) {}
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.patientName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${context.tr('pregnancy_week')} $week",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildSummaryItem(Icons.calendar_today, context.tr('lmp'), lmpStr),
              const SizedBox(width: 24),
              _buildSummaryItem(Icons.child_care, context.tr('edd'), eddStr),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDermatologyGallery(MedicalRecord record) {
    final allImages = record.visits
        .expand((v) => v.attachments)
        .toList();

    if (allImages.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('before_after'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: allImages.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsetsDirectional.only(end: 12),
                width: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: NetworkImage(allImages[index]),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(IconData icon, String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.surface70, size: 14),
              const SizedBox(width: 6),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value.isEmpty ? '--' : value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(MedicalRecord record) {
    final visits = record.visits.reversed.toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('visit_details'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        ...visits.map((visit) => _buildVisitCard(visit)),
      ],
    );
  }

  Widget _buildVisitCard(MedicalVisit visit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('yyyy-MM-dd').format(visit.date),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                IconButton(
                  icon: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.primary, size: 20),
                  onPressed: () => PdfGenerator.generatePrescriptionPdf(
                    patientName: widget.patientName,
                    doctorName: "Dr. Doctor",
                    specialization: widget.specialization,
                    visit: visit,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Wrap(
              spacing: 8,
              children: [
                if (visit.vitals['weight'] != null && visit.vitals['weight'].toString().isNotEmpty)
                  _buildVitalTag(Icons.monitor_weight_outlined, "${visit.vitals['weight']} kg"),
                if (visit.vitals['bp'] != null && visit.vitals['bp'].toString().isNotEmpty)
                  _buildVitalTag(Icons.favorite_outline, visit.vitals['bp']),
              ],
            ),
            if (visit.products.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                context.tr('products_prescribed'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: visit.products.map<Widget>((p) => _buildProductTag(p)).toList(),
              ),
            ],
            if (visit.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                visit.notes,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (visit.attachments.isNotEmpty) ...[
               const SizedBox(height: 12),
               SizedBox(
                 height: 80,
                 child: ListView.builder(
                   scrollDirection: Axis.horizontal,
                   itemCount: visit.attachments.length,
                   itemBuilder: (context, index) => Container(
                     margin: const EdgeInsetsDirectional.only(end: 8),
                     width: 80,
                     decoration: BoxDecoration(
                       borderRadius: BorderRadius.circular(8),
                       image: DecorationImage(image: NetworkImage(visit.attachments[index]), fit: BoxFit.cover),
                     ),
                   ),
                 ),
               ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVitalTag(IconData icon, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(value, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildProductTag(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Text(name, style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
    );
  }

  void _showMetadataDialog(BuildContext context) {
    final record = context.read<MedicalRecordCubit>().state.currentRecord;
    final lmpController = TextEditingController(text: record?.metadata['lmp'] ?? '');
    final eddController = TextEditingController(text: record?.metadata['edd'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('pregnancy_tracking')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: lmpController,
              label: context.tr('lmp'),
              hintText: 'YYYY-MM-DD',
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: eddController,
              label: context.tr('edd'),
              hintText: 'YYYY-MM-DD',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('cancel'), style: TextStyle(color: AppColors.textSecondary)),
          ),
          SizedBox(
            width: 120,
            child: AppButton(
              label: context.tr('confirm'),
              height: 44,
              onPressed: () {
                context.read<MedicalRecordCubit>().createOrUpdateRecord(
                  patientId: widget.patientId,
                  doctorId: widget.doctorId,
                  specialization: widget.specialization,
                  metadata: {
                    'lmp': lmpController.text,
                    'edd': eddController.text,
                  },
                );
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAddVisitDialog(BuildContext context) {
    final notesController = TextEditingController();
    final weightController = TextEditingController();
    final bpController = TextEditingController();
    final productController = TextEditingController();
    List<String> currentProducts = [];
    List<File> pendingImages = [];
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(context.tr('add_visit')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_isDermatology) ...[
                  AppTextField(
                    controller: weightController, 
                    label: context.tr('weight'), 
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.monitor_weight_outlined,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: bpController, 
                    label: context.tr('bp'),
                    prefixIcon: Icons.speed,
                  ),
                  const SizedBox(height: 12),
                ],
                AppTextField(
                  controller: notesController, 
                  label: context.tr('notes'), 
                  maxLines: 3,
                  prefixIcon: Icons.note_alt_outlined,
                ),
                const SizedBox(height: 16),
                
                // Products Section
                Text(context.tr('products_prescribed'), style: Theme.of(context).textTheme.bodyMedium),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: productController, 
                        hintText: context.tr('product_name'),
                        prefixIcon: Icons.medical_services_outlined,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, color: AppColors.surface),
                        onPressed: () {
                          if (productController.text.isNotEmpty) {
                            setDialogState(() {
                              currentProducts.add(productController.text);
                              productController.clear();
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 4,
                  children: currentProducts.map((p) => Chip(
                    label: Text(p, style: Theme.of(context).textTheme.bodySmall),
                    onDeleted: () => setDialogState(() => currentProducts.remove(p)),
                  )).toList(),
                ),
                
                const SizedBox(height: 16),
                // Images Section
                Text(context.tr('before_after'), style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add_a_photo, color: AppColors.primary),
                      onPressed: () async {
                        final picker = ImagePicker();
                        final image = await picker.pickImage(source: ImageSource.gallery);
                        if (image != null) {
                          setDialogState(() => pendingImages.add(File(image.path)));
                        }
                      },
                    ),
                    Expanded(
                      child: SizedBox(
                        height: 60,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: pendingImages.length,
                          itemBuilder: (context, index) => Stack(
                            children: [
                              Container(
                                margin: const EdgeInsetsDirectional.only(end: 8),
                                width: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  image: DecorationImage(image: FileImage(pendingImages[index]), fit: BoxFit.cover),
                                ),
                              ),
                              Positioned(
                                top: 0, right: 0,
                                child: GestureDetector(
                                  onTap: () => setDialogState(() => pendingImages.removeAt(index)),
                                  child: Container(color: AppColors.textPrimary54, child: const Icon(Icons.close, color: AppColors.surface, size: 16)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: Text(context.tr('cancel'), style: TextStyle(color: AppColors.textSecondary)),
            ),
            SizedBox(
              width: 120,
              child: AppButton(
                label: context.tr('confirm'),
                height: 44,
                isLoading: isSaving,
                onPressed: () async {
                  setDialogState(() => isSaving = true);
                  try {
                    final cubit = context.read<MedicalRecordCubit>();
                    final storage = context.read<StorageRepository>();
                    
                    // 1. Upload images to Firebase Storage
                    List<String> imageUrls = [];
                    for (var file in pendingImages) {
                      final url = await storage.uploadFile(file: file, bucketName: 'medical_attachments');
                      imageUrls.add(url);
                    }

                    // 2. Add visit
                    final visit = MedicalVisit(
                      date: DateTime.now(),
                      notes: notesController.text,
                      vitals: {
                        'weight': weightController.text,
                        'bp': bpController.text,
                      },
                      products: currentProducts,
                      attachments: imageUrls,
                    );
                    
                    await cubit.addVisit(visit);
                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    setDialogState(() => isSaving = false);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("${context.tr('upload_failed')}: $e"), 
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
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
