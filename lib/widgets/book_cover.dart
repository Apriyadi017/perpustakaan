import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Sampul buku sederhana. Warnanya ditentukan dari judul, jadi tiap buku
/// selalu punya warna yang sama.
class BookCover extends StatelessWidget {
  final String title;
  final double width;
  final double height;

  const BookCover({
    super.key,
    required this.title,
    this.width = 44,
    this.height = 60,
  });

  static const _colors = [
    Color(0xFF7B3F2E),
    Color(0xFF2F5D50),
    Color(0xFF8A5A2B),
    Color(0xFF3E4A6B),
    Color(0xFF6D2E46),
    Color(0xFF4A5D23),
  ];

  @override
  Widget build(BuildContext context) {
    final sum = title.codeUnits.fold<int>(0, (a, b) => a + b);
    final color = _colors[sum % _colors.length];
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(4),
          right: Radius.circular(10),
        ),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 4, offset: Offset(1, 2)),
        ],
      ),
      child: Stack(
        children: [
          // punggung buku
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: width * 0.14,
            child: Container(color: const Color(0x33000000)),
          ),
          Center(
            child: Icon(
              Icons.auto_stories,
              size: width * 0.45,
              color: AppColors.cream.withAlpha(230),
            ),
          ),
        ],
      ),
    );
  }
}
