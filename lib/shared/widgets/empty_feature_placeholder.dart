import 'package:flutter/material.dart';
import '../../core/theme/apptheme.dart';

class EmptyFeaturePlaceholder extends StatelessWidget {
  final String pageName;

  const EmptyFeaturePlaceholder({
    super.key,
    required this.pageName,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emoji sedih sesuai request
            const Text(
              '😢',
              style: TextStyle(fontSize: 56),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada isi nya',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Konten untuk halaman $pageName akan diisi di sini.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}