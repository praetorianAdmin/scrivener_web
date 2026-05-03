import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/completed_controller.dart';
import '../../../../../Utils/Constant/colors.dart';
import '../Widget/signing_header.dart';
import '../Widget/pdf_document_viewer.dart';
import '../Widget/signing_sidebar.dart';
import '../Widget/sidebar_popovers.dart';
import '../Widget/signing_footer.dart';

class CompletedDocumentView extends GetView<CompletedController> {
  const CompletedDocumentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SigningHeader(controller: controller, readOnly: true),
          Expanded(
            child: Stack(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildDocumentArea(context)),
                    if (context.width > 900)
                      SigningSidebar(controller: controller),
                  ],
                ),
                if (context.width > 900) _buildPopoverOverlay(),
              ],
            ),
          ),
          const SigningFooter(),
        ],
      ),
    );
  }

  Widget _buildDocumentArea(BuildContext context) {
    return Container(
      key: controller.documentAreaKey,
      color: AppColors.backgroundLight,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.error.value.isNotEmpty) {
          return _buildErrorState(context);
        }

        return PdfDocumentViewer(controller: controller, readOnly: true);
      }),
    );
  }

  Widget _buildPopoverOverlay() {
    return Obx(() {
      if (controller.activePopover.value.isEmpty) {
        return const SizedBox.shrink();
      }

      Widget popover;
      switch (controller.activePopover.value) {
        case 'search':
          popover = SearchPopover(
            onClose: () => controller.activePopover.value = '',
          );
          break;
        case 'thumbnails':
          popover = ThumbnailsPopover(
            onClose: () => controller.activePopover.value = '',
          );
          break;
        case 'download':
          popover = DownloadPopover(
            onClose: () => controller.activePopover.value = '',
          );
          break;
        default:
          popover = const SizedBox.shrink();
      }

      return Positioned(
        top: 0,
        bottom: 0,
        right: 80, // Sidebar width
        child: popover,
      );
    });
  }

  Widget _buildErrorState(BuildContext context) {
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
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => controller.onInit(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
