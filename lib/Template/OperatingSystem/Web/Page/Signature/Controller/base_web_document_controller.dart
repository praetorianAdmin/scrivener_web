import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdfx/pdfx.dart';

abstract class BaseWebDocumentController extends GetxController {
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;
  final RxString activePopover = ''.obs;
  final RxDouble zoomLevel = 1.0.obs;
  
  final List<PdfDocument> pdfDocuments = [];
  final List<PdfController> pdfControllers = [];
  final ScrollController scrollController = ScrollController();
  final TransformationController transformationController = TransformationController();
  final GlobalKey documentAreaKey = GlobalKey(debugLabel: 'documentArea');

  // For header/sidebar tracking
  final RxnString documentName = RxnString();

  void togglePopover(String popoverName) {
    if (activePopover.value == popoverName) {
      activePopover.value = '';
    } else {
      activePopover.value = popoverName;
    }
  }

  void zoomIn() {
    final double nextZoom = (zoomLevel.value + 0.25).clamp(1.0, 3.0);
    _updateZoom(nextZoom);
  }

  void zoomOut() {
    final double nextZoom = (zoomLevel.value - 0.25).clamp(1.0, 3.0);
    _updateZoom(nextZoom);
  }

  void _updateZoom(double value) {
    zoomLevel.value = value;
    transformationController.value = Matrix4.identity()
      ..scaleByDouble(value, value, value, 1.0);
  }

  void onInteractionUpdate(ScaleUpdateDetails details) {
    final double currentScale = transformationController.value.getMaxScaleOnAxis();
    if ((currentScale - zoomLevel.value).abs() > 0.01) {
      zoomLevel.value = currentScale;
    }
  }

  void jumpToPage(int pageNumber) {
    if (scrollController.hasClients) {
      const double estimatedPageHeight = 1050.0;
      final double targetOffset = (pageNumber - 1) * estimatedPageHeight;
      scrollController.animateTo(
        targetOffset.clamp(0.0, scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> downloadDocument();
}
