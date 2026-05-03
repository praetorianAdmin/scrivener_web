import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdfx/pdfx.dart';
import '../Provider/document_provider.dart';
import '../../../../../Utils/Constant/app_config.dart';
import 'base_web_document_controller.dart';

class CompletedController extends BaseWebDocumentController {
  final RxnString requestId = RxnString();

  late DocumentProvider _documentProvider;

  @override
  void onInit() {
    super.onInit();
    _documentProvider = DocumentProvider(baseUrl: AppConfig.apiBaseUrl);
    _extractRequestId();
    _loadCompletedDocument();
  }

  void _extractRequestId() {
    requestId.value = Get.parameters['requestId'];
  }

  @override
  void onClose() {
    for (var doc in pdfDocuments) {
      doc.close();
    }
    for (var ctrl in pdfControllers) {
      ctrl.dispose();
    }
    scrollController.dispose();
    transformationController.dispose();
    super.onClose();
  }

  Future<void> _loadCompletedDocument() async {
    if (requestId.value == null) {
      error.value = 'No request ID provided.';
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;

      // 1. Fetch metadata
      final details = await _documentProvider.getCompletedRequestDetails(
        requestId.value!,
      );
      documentName.value = details['data']['documentName'];

      // 2. Fetch PDF bytes
      final bytes = await _documentProvider.getCompletedDocumentBytes(
        requestId.value!,
      );

      // 3. Initialize PDF Controller
      pdfDocuments.clear();
      pdfControllers.clear();

      final ctrl = PdfController(document: PdfDocument.openData(bytes));
      pdfControllers.add(ctrl);
      pdfDocuments.add(await ctrl.document);

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      error.value = 'Failed to load completed document: $e';
    }
  }

  Future<void> downloadDocument() async {
    if (requestId.value == null || documentName.value == null) return;

    try {
      final bytes = await _documentProvider.getCompletedDocumentBytes(
        requestId.value!,
      );

      final blob = web.Blob(
        [bytes.toJS].toJS,
        web.BlobPropertyBag(type: 'application/pdf'),
      );
      final url = web.URL.createObjectURL(blob);
      final anchor = web.HTMLAnchorElement()
        ..href = url
        ..download = "${documentName.value}.pdf";
      anchor.click();
      web.URL.revokeObjectURL(url);

      Get.snackbar(
        'Success',
        'Document downloaded successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to download document: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
