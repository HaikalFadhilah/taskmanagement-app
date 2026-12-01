import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AvatarStack extends StatelessWidget {
  final List<String> avatars;
  final double size;
  final int maxVisible;

  const AvatarStack({
    super.key,
    required this.avatars,
    this.size = 28,
    this.maxVisible = 2,
  });

  @override
  Widget build(BuildContext context) {
    final visible = avatars.take(maxVisible).toList();
    final extra = avatars.length - visible.length;
    final overlap = size * 0.35;
    final width = visible.isEmpty ? 0.0 : size + (visible.length - 1) * (size - overlap) + (extra > 0 ? (size - overlap) : 0);

    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        children: [
          for (int i = 0; i < visible.length; i++)
            Positioned(
              left: i * (size - overlap),
              child: _avatar(visible[i]),
            ),
          if (extra > 0)
            Positioned(
              left: visible.length * (size - overlap),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$extra',
                  style: TextStyle(
                    fontSize: size * 0.32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _avatar(String src) {
    ImageProvider provider;
    if (src.startsWith('assets/')) {
      provider = AssetImage(src);
    } else {
      provider = NetworkImage(src);
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        image: DecorationImage(image: provider, fit: BoxFit.cover),
      ),
    );
  }
}
