import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pdfx/pdfx.dart';
import '../Controller/completed_controller.dart';
import '../../../../../Utils/Constant/colors.dart';

class CompletedDocumentView extends GetView<CompletedController> {
  const CompletedDocumentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: _buildAppBar(context),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.error.isNotEmpty) {
          return _buildErrorState();
        }

        return _buildDocumentBody(context);
      }),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      title: Padding(
        padding: EdgeInsets.only(left: 24.w),
        child: Row(
          children: [
            const Icon(Icons.description, color: AppColors.primary),
            SizedBox(width: 12.w),
            Obx(
              () => Text(
                controller.documentName.value ?? 'Completed Document',
                style: TextStyle(
                  color: const Color(0xFF141C23),
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 32.w),
          child: ElevatedButton.icon(
            onPressed: controller.downloadDocument,
            icon: const Icon(Icons.download_rounded, size: 20),
            label: const Text('Download PDF'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            controller.error.value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Please contact the document sender if this issue persists.',
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentBody(BuildContext context) {
    return Column(
      children: [
        // Status Alert
        Container(
          width: double.infinity,
          color: const Color(0xFFE7F3FF),
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle,
                color: Color(0xFF279EFF),
                size: 18,
              ),
              SizedBox(width: 8.w),
              Text(
                'This document is fully signed and completed.',
                style: TextStyle(
                  color: const Color(0xFF0056B3),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // PDF Viewer Area
        Expanded(
          child: Center(
            child: Container(
              width: 850.w,
              margin: EdgeInsets.symmetric(vertical: 24.h),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: PdfView(
                controller: controller.pdfController!,
                scrollDirection: Axis.vertical,
                builders: PdfViewBuilders<DefaultBuilderOptions>(
                  options: const DefaultBuilderOptions(),
                  documentLoaderBuilder: (_) =>
                      const Center(child: CircularProgressIndicator()),
                  pageLoaderBuilder: (_) =>
                      const Center(child: CircularProgressIndicator()),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
