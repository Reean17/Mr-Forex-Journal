import 'dart:io';

import 'package:flutter/material.dart';

/// Thumbnail gambar dari path lokal. Menampilkan placeholder bila gagal.
class ImageThumbnail extends StatelessWidget {
  final String path;
  final double size;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  const ImageThumbnail({
    super.key,
    required this.path,
    this.size = 90,
    this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    return Stack(
      children: [
        GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: file.existsSync()
                ? Image.file(
                    file,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder(context),
                  )
                : _placeholder(context),
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(2),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  Widget _placeholder(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      color: scheme.surfaceContainerHighest,
      child: Icon(Icons.broken_image_outlined,
          color: scheme.onSurfaceVariant),
    );
  }
}

/// Menampilkan gambar ukuran penuh dalam dialog.
void showImagePreview(BuildContext context, String path) {
  final file = File(path);
  if (!file.existsSync()) return;
  showDialog(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(12),
      child: InteractiveViewer(
        child: Image.file(file),
      ),
    ),
  );
}
