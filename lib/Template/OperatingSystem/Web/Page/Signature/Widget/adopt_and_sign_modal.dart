import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:signature/signature.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../Commons/Styles/style.dart';
import '../../../../../Utils/Constant/colors.dart';
import '../../../../../Utils/Constant/enum.dart';
import 'AdoptAndSign/draw_signature_tab.dart';
import 'AdoptAndSign/signature_preview_frame.dart';
import 'AdoptAndSign/upload_signature_tab.dart';

class AdoptAndSignModal extends StatefulWidget {
  final String initialName;
  final SignatureFieldType fieldType;
  final Function(Uint8List? signature, String name) onAdopt;

  const AdoptAndSignModal({
    super.key,
    required this.initialName,
    required this.fieldType,
    required this.onAdopt,
  });

  @override
  State<AdoptAndSignModal> createState() => _AdoptAndSignModalState();
}

class _AdoptAndSignModalState extends State<AdoptAndSignModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _nameController;
  late SignatureController _signatureController;
  final GlobalKey _previewKey = GlobalKey();
  bool _showStyles = false;
  String _selectedFont = 'DancingScript';
  Uint8List? _uploadedBytes;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _nameController = TextEditingController(text: widget.initialName);
    _signatureController = SignatureController(
      penStrokeWidth: 1.5,
      penColor: Colors.black,
      exportBackgroundColor: Colors.transparent,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = context.width <= 900;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 24.w,
        vertical: isMobile ? 32 : 24.h,
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Main Content
            Container(
              width: isMobile ? context.width - 24 : 600.w,
              decoration: AppStyle.card(radius: _showStyles ? 0 : 8.r).copyWith(
                borderRadius: _showStyles
                    ? BorderRadius.horizontal(left: Radius.circular(8.r))
                    : BorderRadius.circular(8.r),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 10),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.all(isMobile ? 16 : 24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 1,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildFieldLabel('Full Name'),
                                    SizedBox(height: 6.h),
                                    _buildTextField(
                                      controller: _nameController,
                                      hintText: 'Full Name',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 24.h),
                          _buildTabs(),
                          SizedBox(
                            height: 200.h,
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                _buildStyleTab(),
                                DrawSignatureTab(
                                  signatureController: _signatureController,
                                ),
                                UploadSignatureTab(
                                  onFileSelected: (bytes) {
                                    setState(() {
                                      _uploadedBytes = bytes;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'By selecting Adopt and Sign, I agree that the signature will be the electronic representation of my signature for all purposes when I (or my agent) use it on documents, including legally binding contracts.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 9.sp,
                                ),
                          ),
                          SizedBox(height: 16.h),
                          Row(
                            children: [
                              ValueListenableBuilder<TextEditingValue>(
                                valueListenable: _nameController,
                                builder: (context, nameVal, _) {
                                  final bool isEnabled =
                                      nameVal.text.isNotEmpty;
                                  return ElevatedButton(
                                    onPressed: isEnabled ? _handleAdopt : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 24.w,
                                        vertical: 16.h,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          4.r,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      'Adopt and Sign',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(color: Colors.white),
                                    ),
                                  );
                                },
                              ),
                              SizedBox(width: 16.w),
                              TextButton(
                                onPressed: () => Get.back(),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24.w,
                                    vertical: 16.h,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                ),
                                child: Text(
                                  'Cancel',
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Style Panel
            if (_showStyles)
              Container(
                width: 300.w,
                decoration: AppStyle.card(radius: 0).copyWith(
                  borderRadius: BorderRadius.horizontal(
                    right: Radius.circular(8.r),
                  ),
                  border: const Border(
                    left: BorderSide(color: AppColors.borderLight),
                  ),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 10),
                  ],
                ),
                child: _buildStyleSelector(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderLight)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Adopt Your Signature',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          InkWell(
            onTap: () => Get.back(),
            child: Icon(
              Icons.close,
              color: AppColors.textSecondary,
              size: 20.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.error),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        isDense: true,
        hintText: hintText,
        hintStyle: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.textHint),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.r),
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.r),
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.r),
          borderSide: BorderSide(color: AppColors.primary, width: 1),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.borderLight, width: 2),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
        unselectedLabelStyle: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
        tabs: const [
          Tab(text: 'SELECT STYLE'),
          Tab(text: 'DRAW'),
          Tab(text: 'UPLOAD'),
        ],
      ),
    );
  }

  Widget _buildStyleTab() {
    return Column(
      children: [
        SizedBox(height: 16.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PREVIEW',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
            ),
            InkWell(
              onTap: () {
                setState(() {
                  _showStyles = !_showStyles;
                });
              },
              child: Text(
                'Change Style',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: AppStyle.card(radius: 8.r),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _nameController,
            builder: (context, nameValue, child) {
              return SignaturePreviewFrame(
                name: nameValue.text,
                font: _selectedFont,
                fieldType: widget.fieldType,
                captureKey: _previewKey,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStyleSelector() {
    final List<String> mockFonts = [
      'DancingScript',
      'GreatVibes',
      'Pacifico',
      'Satisfy',
      'Kameron',
      'DancingScript', // repeating some for list length
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.all(16.w),
            itemCount: mockFonts.length,
            separatorBuilder: (context, index) => SizedBox(height: 16.h),
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedFont = mockFonts[index];
                    _showStyles = false;
                  });
                },
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: AppStyle.card(radius: 8.r).copyWith(
                    border: Border.all(
                      color: _selectedFont == mockFonts[index]
                          ? AppColors.primary
                          : AppColors.borderLight,
                    ),
                  ),
                  child: SignaturePreviewFrame(
                    name: _nameController.text,
                    font: mockFonts[index],
                    fieldType: widget.fieldType,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _pointsToSvgPath(List<Point> points) {
    if (points.isEmpty) return '';

    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (var point in points) {
      if (point.offset.dx < minX) minX = point.offset.dx;
      if (point.offset.dy < minY) minY = point.offset.dy;
      if (point.offset.dx > maxX) maxX = point.offset.dx;
      if (point.offset.dy > maxY) maxY = point.offset.dy;
    }

    final width = maxX - minX;
    final height = maxY - minY;
    final maxDim = width > height ? width : height;
    final scale = maxDim == 0 ? 1.0 : 1000 / maxDim;
    final normalizedHeight = height * scale;
    // Convert points to normalized coordinates first to avoid recalculating
    final List<Offset> normPoints = points.map((p) {
      final nx = (p.offset.dx - minX) * scale;
      final ny = normalizedHeight - (p.offset.dy - minY) * scale;
      return Offset(nx, ny);
    }).toList();

    final buffer = StringBuffer();
    
    // Group into strokes
    List<List<Offset>> strokes = [];
    List<Offset> currentStroke = [];

    for (var i = 0; i < points.length; i++) {
      if (i == 0 || points[i].type == PointType.tap) {
        if (currentStroke.isNotEmpty) {
          strokes.add(currentStroke);
        }
        currentStroke = [normPoints[i]];
      } else {
        currentStroke.add(normPoints[i]);
      }
    }
    if (currentStroke.isNotEmpty) {
      strokes.add(currentStroke);
    }

    // Generate smooth SVG paths
    for (var stroke in strokes) {
      if (stroke.isEmpty) continue;
      
      final start = stroke[0];
      buffer.write('M ${start.dx.toStringAsFixed(2)} ${start.dy.toStringAsFixed(2)} ');
      
      if (stroke.length == 1) {
        buffer.write('L ${start.dx.toStringAsFixed(2)} ${start.dy.toStringAsFixed(2)} ');
        continue;
      }
      if (stroke.length == 2) {
        final end = stroke[1];
        buffer.write('L ${end.dx.toStringAsFixed(2)} ${end.dy.toStringAsFixed(2)} ');
        continue;
      }

      for (int j = 1; j < stroke.length - 1; j++) {
        final cx = stroke[j].dx;
        final cy = stroke[j].dy;
        final nx = stroke[j + 1].dx;
        final ny = stroke[j + 1].dy;
        final midX = (cx + nx) / 2;
        final midY = (cy + ny) / 2;
        
        buffer.write('Q ${cx.toStringAsFixed(2)} ${cy.toStringAsFixed(2)} ${midX.toStringAsFixed(2)} ${midY.toStringAsFixed(2)} ');
      }
      
      final last = stroke.last;
      buffer.write('L ${last.dx.toStringAsFixed(2)} ${last.dy.toStringAsFixed(2)} ');
    }

    return buffer.toString().trim();
  }

  Future<void> _handleAdopt() async {
    Uint8List? signatureBytes;

    if (_tabController.index == 0) {
      // 1. SELECT STYLE: Capture the RepaintBoundary
      try {
        RenderRepaintBoundary? boundary =
            _previewKey.currentContext?.findRenderObject()
                as RenderRepaintBoundary?;
        if (boundary != null) {
          var image = await boundary.toImage(pixelRatio: 3.0);
          var byteData = await image.toByteData(format: ImageByteFormat.png);
          signatureBytes = byteData?.buffer.asUint8List();
        }
      } catch (e) {
        debugPrint('Error capturing style signature: $e');
      }
    } else if (_tabController.index == 1) {
      // 2. DRAW: Get path data from controller
      if (_signatureController.isNotEmpty) {
        final pathData = _pointsToSvgPath(_signatureController.points);
        // Default black since web Draw tab uses black
        final colorHex = Colors.black.value.toRadixString(16).padLeft(8, '0');
        signatureBytes = Uint8List.fromList(utf8.encode('[PATH]C:$colorHex:$pathData'));
      }
    } else {
      // 3. UPLOAD: Use the bytes provided by UploadSignatureTab
      signatureBytes = _uploadedBytes;
    }

    widget.onAdopt(signatureBytes, _nameController.text);
  }
}
