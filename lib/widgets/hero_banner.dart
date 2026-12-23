import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'book_spines.dart';

/// Banner sapaan berlatar kayu dengan rak buku di bagian bawah.
class HeroBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final EdgeInsetsGeometry margin;

  const HeroBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.margin = const EdgeInsets.fromLTRB(16, 8, 16, 8),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.woodDark, AppColors.wood],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.serif,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cream,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Color(0xCCFBF6EC)),
                ),
              ],
            ),
          ),
          const BookSpines(scale: 0.55),
        ],
      ),
    );
  }
}
