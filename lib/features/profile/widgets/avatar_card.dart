import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

class AvatarCard extends StatelessWidget {
  const AvatarCard({
    super.key,
    required this.name,
    required this.initials,
    this.photoUrl,
    this.onChangePhoto,
  });

  final String name;
  final String initials;
  final String? photoUrl;

  final VoidCallback? onChangePhoto;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SizedBox(
              width: 128,
              height: 128,
              child: Stack(
                children: [
                  Center(
                    child: photoUrl != null && photoUrl!.isNotEmpty
                        ? ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: photoUrl!,
                              width: 112,
                              height: 112,
                              fit: BoxFit.cover,
                              placeholder: (_, _) => const SizedBox(
                                width: 112,
                                height: 112,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                              errorWidget: (_, _, _) => _fallbackAvatar(),
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.tonal,
                                width: 4,
                              ),
                            ),
                            child: _fallbackAvatar(),
                          ),
                  ),
                  const Positioned(
                    right: 2,
                    bottom: 6,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primary,
                      child: Icon(
                        Icons.photo_camera,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const SizedBox(height: 16),
          TonalButton(
            label: 'Змінити фото',
            icon: Icons.upload,
            expanded: true,
            onPressed: onChangePhoto,
          ),
          const SizedBox(height: 8),
          const Text(
            'Формати JPG/PNG до 5 МБ',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _fallbackAvatar() {
    return CircleAvatar(
      radius: 56,
      backgroundColor: AppColors.tonal,
      child: Text(
        initials,
        style: const TextStyle(fontSize: 40, color: AppColors.primary),
      ),
    );
  }
}
