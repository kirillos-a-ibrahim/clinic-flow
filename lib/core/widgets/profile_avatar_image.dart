import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ProfileAvatarImage extends StatelessWidget {
  final String? imageUrl;
  final File? imageFile;
  final String? fullName;
  final String? fallbackAsset;
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final double? fontSize;

  const ProfileAvatarImage({
    super.key,
    required this.imageUrl,
    this.imageFile,
    this.fullName,
    this.fallbackAsset,
    required this.width,
    required this.height,
    this.borderRadius,
    this.fontSize,
  });

  static String initialsFromName(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  Widget _buildInitialsFallback() {
    return Container(
      width: width,
      height: height,
      color: AppColors.primary.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Text(
        initialsFromName(fullName),
        style: TextStyle(
          fontSize: fontSize ?? (width * 0.36),
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';
    final Widget fallback = fallbackAsset != null
        ? Image.asset(
            fallbackAsset!,
            width: width,
            height: height,
            fit: BoxFit.cover,
          )
        : _buildInitialsFallback();

    final Widget content;
    if (imageFile != null) {
      content = Image(
        image: FileImage(imageFile!),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (url.startsWith('http')) {
      content = Image(
        image: NetworkImage(url),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (url.isNotEmpty) {
      content = Image.asset(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else {
      content = fallback;
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return ClipOval(child: content);
  }
}
