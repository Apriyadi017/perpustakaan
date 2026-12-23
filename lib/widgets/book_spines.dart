import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class _Spine {
  final double w;
  final double h;
  final Color color;
  const _Spine(this.w, this.h, this.color);
}

/// Hiasan deretan punggung buku di atas rak kayu.
class BookSpines extends StatelessWidget {
  final double scale;
  const BookSpines({super.key, this.scale = 1});

  static const _spines = [
    _Spine(18, 58, Color(0xFF7B3F2E)),
    _Spine(14, 70, Color(0xFF2F5D50)),
    _Spine(20, 52, Color(0xFFC8963E)),
    _Spine(16, 64, Color(0xFF3E4A6B)),
    _Spine(22, 74, Color(0xFF8A5A2B)),
    _Spine(14, 56, Color(0xFF6D2E46)),
    _Spine(18, 68, Color(0xFF4A5D23)),
    _Spine(16, 50, Color(0xFF7B3F2E)),
    _Spine(20, 72, Color(0xFF2F5D50)),
    _Spine(14, 60, Color(0xFFC8963E)),
    _Spine(18, 66, Color(0xFF3E4A6B)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: _spines
                .map((s) => Container(
                      width: s.w * scale,
                      height: s.h * scale,
                      margin: EdgeInsets.only(right: 3 * scale),
                      decoration: BoxDecoration(
                        color: s.color,
                        borderRadius: BorderRadius.vertical(
                            top: Radius.circular(3 * scale)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.only(top: 8 * scale),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: s.w * scale * 0.6,
                            height: 3 * scale,
                            color: const Color(0x66FFFFFF),
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
        Container(
          width: double.infinity,
          height: 8 * scale,
          color: AppColors.woodDark,
        ),
      ],
    );
  }
}
