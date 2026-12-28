import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/app_theme.dart';

/// Foto profil wali santri (ilustrasi `profile_wali.svg`) dalam
/// lingkaran berbingkai emerald — dipakai di navbar dan kartu
/// profil Pengaturan agar orangnya selalu sama.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.size = 40});

  /// Diameter luar lingkaran (termasuk bingkai).
  final double size;

  static const _asset = 'assets/images/profile_wali.svg';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.softSage,
        border: Border.all(color: AppColors.emerald, width: 2),
      ),
      child: ClipOval(
        child: SvgPicture.asset(
          _asset,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
