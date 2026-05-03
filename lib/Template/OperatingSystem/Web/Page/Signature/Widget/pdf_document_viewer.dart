import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdfx/pdfx.dart';

import '../../../../../Utils/Constant/colors.dart';
import '../Controller/base_web_document_controller.dart';
import '../Controller/signing_controller.dart';
import 'signature_field_guest_overlay.dart';

class PdfDocumentViewer extends StatelessWidget {
  final BaseWebDocumentController controller;
  final bool readOnly;

  const PdfDocumentViewer({
    super.key,
    required this.controller,
    this.readOnly = false,
  });

  // Maps global index to (docIndex, isHeader, pageIndex)
  _IndexMap _mapGlobalIndex(int index) {
    int currentGlobal = 0;
    for (int d = 0; d < controller.pdfDocuments.length; d++) {
      // Header item
      if (index == currentGlobal) {
        return _IndexMap(docIndex: d, isHeader: true, pageIndex: -1);
      }
      currentGlobal++;

      // Pages
      final docPages = controller.pdfDocuments[d].pagesCount;
      if (index < currentGlobal + docPages) {
        return _IndexMap(
          docIndex: d,
          isHeader: false,
          pageIndex: index - currentGlobal,
        );
      }
      currentGlobal += docPages;
    }
    return _IndexMap(docIndex: 0, isHeader: true, pageIndex: -1);
  }

  int get _totalItemCount {
    int total = 0;
    for (var doc in controller.pdfDocuments) {
      total += 1; // Header
      total += doc.pagesCount;
    }
    return total + (readOnly ? 0 : 1); // +1 for Finish Button if not read-only
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = context.width > 900;
    return GestureDetector(
      onTap: () {
        if (controller is SigningController) {
          (controller as SigningController).activeFieldActionFieldId.value =
              null;
        }
      },
      child: InteractiveViewer(
        transformationController: controller.transformationController,
        onInteractionUpdate: controller.onInteractionUpdate,
        minScale: 1.0,
        maxScale: 3.0,
        scaleEnabled: !isDesktop,
        child: ListView.builder(
          controller: controller.scrollController,
          padding: EdgeInsets.symmetric(
            vertical: context.width <= 900 ? 10 : 40,
            horizontal: context.width <= 900 ? 50 : 80,
          ),
          itemCount: _totalItemCount,
          itemBuilder: (context, index) {
            if (!readOnly && index == _totalItemCount - 1) {
              return _buildBottomFinishButton(context);
            }

            final map = _mapGlobalIndex(index);
            final doc = controller.pdfDocuments[map.docIndex];

            String? docName;
            String? docId;

            if (controller is SigningController) {
              final sc = controller as SigningController;
              final docMetadata = sc.session.value?.documents[map.docIndex];
              docName = docMetadata?.documentName;
              docId = docMetadata?.documentId;
            } else {
              docName = controller.documentName.value;
              docId = 'doc_${map.docIndex}';
            }

            if (map.isHeader) {
              return _DocumentHeader(
                title: docName ?? 'Document',
                docIndex: map.docIndex + 1,
                totalDocs: controller.pdfDocuments.length,
              );
            }

            return _PdfPageWebWidget(
              document: doc,
              documentId: docId ?? 'doc_${map.docIndex}',
              pageIndex: map.pageIndex + 1,
              controller: controller,
              readOnly: readOnly,
            );
          },
        ),
      ),
    );
  }

  Widget _buildBottomFinishButton(BuildContext context) {
    if (controller is! SigningController) return const SizedBox.shrink();
    final sc = controller as SigningController;

    return Obx(() {
      // Guarantee GetX tracking
      final int _ = sc.fields.length;
      final bool allDone =
          sc.fields.isNotEmpty && sc.fields.every((f) => f.value != null);
      if (!allDone) return const SizedBox(height: 100);

      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        alignment: Alignment.topCenter,
        child: ElevatedButton(
          key: sc.bottomFinishButtonKey,
          onPressed: sc.finishSigning,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          child: const Text(
            'Finish',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      );
    });
  }
}

class _IndexMap {
  final int docIndex;
  final bool isHeader;
  final int pageIndex;
  _IndexMap({
    required this.docIndex,
    required this.isHeader,
    required this.pageIndex,
  });
}

class _DocumentHeader extends StatelessWidget {
  final String title;
  final int docIndex;
  final int totalDocs;

  const _DocumentHeader({
    required this.title,
    required this.docIndex,
    required this.totalDocs,
  });

  @override
  Widget build(BuildContext context) {
    if (totalDocs <= 1) return const SizedBox.shrink();

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 850),
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Document $docIndex of $totalDocs',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Divider(height: 32, thickness: 1),
          ],
        ),
      ),
    );
  }
}

class _PdfPageWebWidget extends StatefulWidget {
  final PdfDocument document;
  final String documentId;
  final int pageIndex;
  final BaseWebDocumentController controller;
  final bool readOnly;

  const _PdfPageWebWidget({
    required this.document,
    required this.documentId,
    required this.pageIndex,
    required this.controller,
    this.readOnly = false,
  });

  @override
  State<_PdfPageWebWidget> createState() => _PdfPageWebWidgetState();
}

class _PdfPageWebWidgetState extends State<_PdfPageWebWidget> {
  Uint8List? _imageBytes;
  Size? _pageSize;

  @override
  void initState() {
    super.initState();
    _renderPage();
  }

  Future<void> _renderPage() async {
    final page = await widget.document.getPage(widget.pageIndex);
    final pageImage = await page.render(
      width: page.width * 2,
      height: page.height * 2,
      format: PdfPageImageFormat.png,
    );

    if (mounted) {
      setState(() {
        _imageBytes = pageImage?.bytes;
        _pageSize = Size(page.width, page.height);
      });
    }
    await page.close();
  }

  @override
  Widget build(BuildContext context) {
    if (_imageBytes == null) {
      return Center(
        child: Container(
          width: 850,
          height: 800,
          margin: const EdgeInsets.only(bottom: 20),
          decoration: const BoxDecoration(color: Colors.white),
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxAllowedWidth = context.width <= 900
            ? double.infinity
            : 850.0;
        final double displayW = constraints.maxWidth > maxAllowedWidth
            ? maxAllowedWidth
            : constraints.maxWidth;
        final double displayH =
            displayW * (_pageSize!.height / _pageSize!.width);

        return Center(
          child: Container(
            margin: const EdgeInsets.only(bottom: 24),
            width: displayW,
            height: displayH,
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
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Image.memory(_imageBytes!, fit: BoxFit.fill),
                ),
                if (!widget.readOnly && widget.controller is SigningController)
                  Obx(() {
                    final sc = widget.controller as SigningController;
                    final pageFields = sc.fields
                        .where(
                          (f) =>
                              f.documentId == widget.documentId &&
                              f.page == widget.pageIndex - 1,
                        )
                        .toList();

                    return Stack(
                      children: [
                        ...pageFields.map(
                          (field) => SignatureFieldGuestOverlay(
                            field: field,
                            pageWidth: displayW,
                            pageHeight: displayH,
                            fieldKey: sc.fieldKeys[field.fieldId],
                            isActive: sc.activeFieldId.value == field.fieldId,
                            hasStarted: sc.hasStarted.value,
                            onTap: () => sc.onFieldTap(field),
                          ),
                        ),
                      ],
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}
