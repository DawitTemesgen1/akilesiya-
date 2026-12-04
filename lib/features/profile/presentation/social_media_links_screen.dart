import 'dart:developer' as developer;

import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SocialMediaUrlLauncher {
  static Future<void> launch(BuildContext context, String? url) async {
    if (url == null || url.isEmpty) return;
    try {
      if (!await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        throw 'Could not launch $url';
      }
    } catch (e) {
      developer.log('Error launching URL: $e', name: 'SocialMediaUrl');
    }
  }
}

class SocialMediaUrl extends StatelessWidget {
  const SocialMediaUrl({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;

    final items = [
      (
        url: 'https://youtube.com/@akilesiya',
        icon: FontAwesomeIcons.youtube,
        color: const Color(0xFFDC2626),
      ),
      (
        url: 'https://facebook.com/akilesiya',
        icon: FontAwesomeIcons.facebook,
        color: const Color(0xFF2563EB),
      ),
      (
        url: 'https://instagram.com/akilesiya',
        icon: FontAwesomeIcons.instagram,
        color: const Color(0xFFC026D3),
      ),
      (
        url: 'https://t.me/akilesiya',
        icon: FontAwesomeIcons.telegram,
        color: const Color(0xFF0284C7),
      ),
      (
        url: 'https://tiktok.com/@akilesiya',
        icon: FontAwesomeIcons.tiktok,
        color: textPrimary,
      ),
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: items
          .map(
            (item) => InkWell(
              borderRadius: BorderRadius.circular(13),
              onTap: () => SocialMediaUrlLauncher.launch(context, item.url),
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: border),
                ),
                alignment: Alignment.center,
                child: FaIcon(item.icon, color: item.color, size: 20),
              ),
            ),
          )
          .toList(),
    );
  }
}
