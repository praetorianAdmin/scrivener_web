import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pdfx/pdfx.dart';
import '../../../../../Utils/Constant/colors.dart';
import '../Controller/signing_controller.dart';

class ThumbnailsPopover extends StatelessWidget {
  final VoidCallback onClose;
  const ThumbnailsPopover({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SigningController>();
    return _PopoverContainer(
      title: 'Document Pages',
      onClose: onClose,
      child: Obx(() {
        final isLoading = controller.isLoading.value;
        if (isLoading || controller.pdfDocuments.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: controller.pdfDocuments.length,
          itemBuilder: (context, docIndex) {
            final doc = controller.pdfDocuments[docIndex];
            final docMetadata = controller.session.value?.documents[docIndex];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Text(
                    docMetadata?.documentName ?? 'Document ${docIndex + 1}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: 0.7,
                  ),
                  itemCount: doc.pagesCount,
                  itemBuilder: (context, pageIndex) {
                    return InkWell(
                      onTap: () {
                        // jumpToPage logic needs to be global index or we update jumpToPage
                        _jumpToDocPage(controller, docIndex, pageIndex);
                      },
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.borderLight),
                                boxShadow: const [
                                  BoxShadow(color: Colors.black12, blurRadius: 2),
                                ],
                              ),
                              child: PdfThumbnail(pageIndex: pageIndex, document: doc),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '${pageIndex + 1}',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.primary,
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                SizedBox(height: 24.h),
              ],
            );
          },
        );
      }),
    );
  }

  void _jumpToDocPage(SigningController controller, int docIndex, int pageIndex) {
    // Estimate target offset
    double targetOffset = 0;
    const double estimatedPageHeight = 1050.0;
    const double headerHeight = 150.0;

    for (int i = 0; i < docIndex; i++) {
      targetOffset += headerHeight;
      targetOffset += controller.pdfDocuments[i].pagesCount * estimatedPageHeight;
    }
    targetOffset += headerHeight;
    targetOffset += pageIndex * estimatedPageHeight;

    controller.scrollController.animateTo(
      targetOffset.clamp(0.0, controller.scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }
}

class PdfThumbnail extends StatelessWidget {
  final int pageIndex;
  final PdfDocument document;

  const PdfThumbnail({
    super.key,
    required this.pageIndex,
    required this.document,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PdfPageImage?>(
      future: _renderPage(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData) {
          return Image.memory(snapshot.data!.bytes);
        }
        return const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
    );
  }

  Future<PdfPageImage?> _renderPage() async {
    final page = await document.getPage(pageIndex + 1);
    final pageImage = await page.render(
      width: page.width / 4,
      height: page.height / 4,
    );
    await page.close();
    return pageImage;
  }
}

class DownloadPopover extends StatelessWidget {
  final VoidCallback onClose;
  const DownloadPopover({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SigningController>();
    return _PopoverContainer(
      title: 'Download',
      onClose: onClose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOption(context, 'Combined PDF', controller),
          _buildOption(context, 'Separate PDFs', controller),
        ],
      ),
    );
  }

  Widget _buildOption(BuildContext context, String label, SigningController controller) {
    return InkWell(
      onTap: () {
        onClose();
        controller.downloadDocument();
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        child: Row(
          children: [
            Icon(
              Icons.file_download_outlined,
              size: 18.sp,
              color: AppColors.primary,
            ),
            SizedBox(width: 12.w),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class SearchPopover extends StatelessWidget {
  final VoidCallback onClose;
  const SearchPopover({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SigningController>();
    return _PopoverContainer(
      title: 'Find',
      onClose: onClose,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: TextField(
              onChanged: (val) => controller.searchText(val),
              decoration: InputDecoration(
                hintText: 'Find in Document',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isSearching.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.searchResults.isEmpty &&
                  controller.searchQuery.isNotEmpty) {
                return Center(
                  child: Text(
                    'No results for "${controller.searchQuery.value}"',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                );
              }
              return ListView.builder(
                itemCount: controller.searchResults.length,
                itemBuilder: (context, index) {
                  final pageNum = controller.searchResults[index];
                  return ListTile(
                    leading: Icon(
                      Icons.description,
                      size: 20.sp,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      'Result on Page $pageNum',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    onTap: () {
                      controller.jumpToPage(pageNum);
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _PopoverContainer extends StatelessWidget {
  final String title;
  final VoidCallback onClose;
  final Widget child;

  const _PopoverContainer({
    required this.title,
    required this.onClose,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.horizontal(left: Radius.circular(8.r)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(-2, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                InkWell(
                  onTap: onClose,
                  child: Icon(
                    Icons.close,
                    size: 18.sp,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}
