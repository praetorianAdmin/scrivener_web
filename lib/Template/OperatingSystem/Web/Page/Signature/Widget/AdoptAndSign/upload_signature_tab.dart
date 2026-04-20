import 'dart:typed_data';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../Utils/Constant/colors.dart';
import 'dashed_rect_painter.dart';

class UploadSignatureTab extends StatefulWidget {
  final Function(Uint8List bytes) onFileSelected;

  const UploadSignatureTab({super.key, required this.onFileSelected});

  @override
  State<UploadSignatureTab> createState() => _UploadSignatureTabState();
}

class _UploadSignatureTabState extends State<UploadSignatureTab> {
  Uint8List? _previewBytes;
  bool _isPicking = false;

  void _pickFile() {
    if (_isPicking) return;
    _isPicking = true;

    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = 'image/*';

    input.addEventListener(
      'change',
      ((web.Event event) {
        final web.FileList? files = input.files;
        if (files != null && files.length > 0) {
          final web.File file = files.item(0)!;
          final reader = web.FileReader();

          reader.addEventListener(
            'load',
            ((web.Event e) {
              final result = reader.result;
              if (result != null) {
                // In package:web, reader.result for readAsArrayBuffer is a JSArrayBuffer.
                final Uint8List bytes = (result as JSArrayBuffer).toDart
                    .asUint8List();
                setState(() {
                  _previewBytes = bytes;
                });
                widget.onFileSelected(bytes);
              }
            }).toJS,
          );

          reader.readAsArrayBuffer(file);
        }
        _isPicking = false;
      }).toJS,
    );

    input.click();

    // Reset picking state after some time in case they cancel
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _isPicking = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 24.h),
      width: double.infinity,
      child: InkWell(
        onTap: _pickFile,
        child: CustomPaint(
          painter: DashedRectPainter(
            color: AppColors.borderLight,
            strokeWidth: 2,
            gap: 5,
          ),
          child: _previewBytes != null
              ? _buildPreview()
              : _buildPlaceholder(context),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Image.memory(_previewBytes!, fit: BoxFit.contain),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: CircleAvatar(
            backgroundColor: Colors.white.withValues(alpha: 0.8),
            radius: 12.r,
            child: IconButton(
              icon: Icon(Icons.close, size: 14.sp, color: Colors.red),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                setState(() {
                  _previewBytes = null;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.cloud_upload_outlined,
          size: 48.sp,
          color: AppColors.textSecondary,
        ),
        SizedBox(height: 16.h),
        ElevatedButton(
          onPressed: _pickFile,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.borderLight),
            shadowColor: Colors.transparent,
          ),
          child: Text(
            'UPLOAD YOUR SIGNATURE',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
