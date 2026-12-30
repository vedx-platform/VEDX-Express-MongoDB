import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

/// Preset avatar sizes with corresponding dimensions, font sizes, and icon sizes.
enum AppAvatarSize {
  xs(
    diameter: 32,
    fontSize: 12,
    iconSize: 16,
    actionIconSize: 10,
    actionPadding: 3,
  ),
  sm(
    diameter: 40,
    fontSize: 14,
    iconSize: 20,
    actionIconSize: 12,
    actionPadding: 4,
  ),
  md(
    diameter: 48,
    fontSize: 16,
    iconSize: 24,
    actionIconSize: 14,
    actionPadding: 5,
  ),
  lg(
    diameter: 56,
    fontSize: 18,
    iconSize: 28,
    actionIconSize: 16,
    actionPadding: 6,
  ),
  xl(
    diameter: 72,
    fontSize: 24,
    iconSize: 36,
    actionIconSize: 14,
    actionPadding: 6,
  ),
  xxl(
    diameter: 88,
    fontSize: 28,
    iconSize: 44,
    actionIconSize: 16,
    actionPadding: 6,
  );

  const AppAvatarSize({
    required this.diameter,
    required this.fontSize,
    required this.iconSize,
    required this.actionIconSize,
    required this.actionPadding,
  });

  final double diameter;
  final double fontSize;
  final double iconSize;
  final double actionIconSize;
  final double actionPadding;
}

/// A highly configurable avatar widget supporting:
/// - Network images (raster + SVG)
/// - Asset images (raster + SVG)
/// - Local files
/// - Icons
/// - Text initials
/// - Custom widgets
/// - Loading / fallback states
/// - Fullscreen viewer with pinch-to-zoom
/// - Hero animations
/// - Action badge
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.source,
    this.fallback,
    this.size = AppAvatarSize.md,
    this.isCircular = true,
    this.borderRadius,
    this.color,
    this.borderWidth = 0,
    this.hasShadow = false,
    this.isLoading = false,
    this.onTap,
    this.actionIcon,
    this.onActionTap,
    this.enableFullScreen = false,
    this.heroTag,
  });

  /// Dynamic source: [Widget], [IconData], [File], or [String] (URL, asset path, SVG path, or initials text).
  final dynamic source;

  /// Dynamic fallback content used when [source] is null or fails to load.
  final dynamic fallback;

  final AppAvatarSize size;
  final bool isCircular;
  final BorderRadiusGeometry? borderRadius;
  final Color? color;
  final double borderWidth;
  final bool hasShadow;
  final bool isLoading;
  final VoidCallback? onTap;
  final IconData? actionIcon;
  final VoidCallback? onActionTap;
  final bool enableFullScreen;
  final String? heroTag;

  // ---------------------------------------------------------------------------
  // THEME HELPERS
  // ---------------------------------------------------------------------------

  Color _bg(BuildContext context) {
    final baseColor = color ?? AppColors.primary(context);
    final surfaceColor = AppColors.surface(context);
    return Color.alphaBlend(baseColor.withValues(alpha: 0.12), surfaceColor);
  }

  Color _fgColor(BuildContext context) => color ?? AppColors.primary(context);

  BorderRadiusGeometry get _resolvedRadius =>
      isCircular ? BorderRadius.zero : (borderRadius ?? AppRadius.sm);

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final avatarWidget = _buildAvatarWidget(context);
    final heroWrapped = heroTag != null
        ? Hero(tag: heroTag!, child: avatarWidget)
        : avatarWidget;

    final tapAction =
        onTap ??
        (enableFullScreen && _resolveImageProvider(source) != null
            ? () => _showFullScreenImage(context, heroTag ?? '', source)
            : null);

    return GestureDetector(
      onTap: tapAction,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          heroWrapped,
          if (actionIcon != null) _buildActionBadge(context),
        ],
      ),
    );
  }

  Widget _buildAvatarWidget(BuildContext context) {
    final child = _buildAvatarChild(context);
    final radius = _resolvedRadius;

    return Container(
      width: size.diameter,
      height: size.diameter,
      decoration: BoxDecoration(
        color: _bg(context),
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircular ? null : radius,
        border: borderWidth > 0
            ? Border.all(
                color: AppColors.outlineVariant(context),
                width: borderWidth,
              )
            : null,
        boxShadow: hasShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: isCircular
          ? ClipOval(child: child)
          : ClipRRect(borderRadius: radius, child: child),
    );
  }

  Widget _buildActionBadge(BuildContext context) {
    return Positioned(
      right: -2,
      bottom: -2,
      child: GestureDetector(
        onTap: onActionTap,
        child: Container(
          padding: EdgeInsets.all(size.actionPadding),
          decoration: BoxDecoration(
            color: AppColors.primary(context),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.surface(context), width: 2),
          ),
          child: Icon(
            actionIcon,
            color: Colors.white,
            size: size.actionIconSize,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // AVATAR CHILD RESOLUTION
  // ---------------------------------------------------------------------------

  Widget _buildAvatarChild(BuildContext context) {
    if (isLoading) return _buildLoading(context);

    if (source != null) {
      final widget = _renderDynamic(context, source);
      if (widget != null) return widget;
    }

    return _renderFallback(context);
  }

  Widget _renderFallback(BuildContext context, {bool isFallback = false}) {
    if (!isFallback && fallback != null) {
      final widget = _renderDynamic(context, fallback, isFallback: true);
      if (widget != null) return widget;
    }
    return _buildDefaultFallback(context);
  }

  // ---------------------------------------------------------------------------
  // DYNAMIC CONTENT RENDERER
  // ---------------------------------------------------------------------------

  Widget? _renderDynamic(
    BuildContext context,
    dynamic content, {
    bool isFallback = false,
  }) {
    if (content is Widget) return content;

    if (content is IconData) {
      return Center(
        child: Icon(content, size: size.iconSize, color: _fgColor(context)),
      );
    }

    if (content is File) {
      return _fileImage(context, content, isFallback: isFallback);
    }

    if (content is String) {
      return _stringContent(context, content, isFallback: isFallback);
    }

    return null;
  }

  Widget _stringContent(
    BuildContext context,
    String raw, {
    bool isFallback = false,
  }) {
    final s = raw.trim();
    if (s.isEmpty) return const SizedBox.shrink();

    if (_isNetworkUrl(s)) {
      return _networkImage(context, s, isFallback: isFallback);
    }

    if (_isSvgPath(s)) {
      return _svgAsset(context, s, isFallback: isFallback);
    }

    if (_isAssetImage(s)) {
      return _assetImage(context, s, isFallback: isFallback);
    }

    return _initialsText(context, s);
  }

  Widget _fileImage(
    BuildContext context,
    File file, {
    bool isFallback = false,
  }) {
    return Image.file(
      file,
      width: size.diameter,
      height: size.diameter,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) =>
          _renderFallback(context, isFallback: isFallback),
    );
  }

  Widget _networkImage(
    BuildContext context,
    String url, {
    bool isFallback = false,
  }) {
    if (_isSvgPath(url)) {
      return SvgPicture.network(
        url,
        width: size.diameter,
        height: size.diameter,
        fit: BoxFit.cover,
        placeholderBuilder: (_) => _buildLoading(context),
        errorBuilder: (_, _, _) =>
            _renderFallback(context, isFallback: isFallback),
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      width: size.diameter,
      height: size.diameter,
      fit: BoxFit.cover,
      placeholder: (_, _) => _buildLoading(context),
      errorWidget: (_, _, _) =>
          _renderFallback(context, isFallback: isFallback),
    );
  }

  Widget _svgAsset(
    BuildContext context,
    String path, {
    bool isFallback = false,
  }) {
    return SvgPicture.asset(
      path,
      width: size.diameter,
      height: size.diameter,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) =>
          _renderFallback(context, isFallback: isFallback),
    );
  }

  Widget _assetImage(
    BuildContext context,
    String path, {
    bool isFallback = false,
  }) {
    return Image.asset(
      path,
      width: size.diameter,
      height: size.diameter,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) =>
          _renderFallback(context, isFallback: isFallback),
    );
  }

  Widget _initialsText(BuildContext context, String text) {
    return Container(
      alignment: Alignment.center,
      color: Colors.transparent,
      child: Text(
        _formatInitials(text),
        style: TextStyle(
          fontSize: size.fontSize,
          fontWeight: FontWeight.w600,
          color: _fgColor(context),
        ),
      ),
    );
  }

  Widget _buildDefaultFallback(BuildContext context) {
    return Center(
      child: Icon(
        Icons.person_rounded,
        size: size.iconSize,
        color: _fgColor(context),
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size.diameter * 0.4,
        width: size.diameter * 0.4,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(_fgColor(context)),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SOURCE TYPE DETECTION
  // ---------------------------------------------------------------------------

  bool _isNetworkUrl(String s) =>
      s.startsWith('http://') || s.startsWith('https://');

  bool _isSvgPath(String s) => s.toLowerCase().endsWith('.svg');

  bool _isAssetImage(String s) {
    final lower = s.toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.webp') ||
        s.startsWith('assets/');
  }

  ImageProvider? _resolveImageProvider(dynamic src) {
    if (src is File) return FileImage(src);
    if (src is String) {
      final s = src.trim();
      if (_isNetworkUrl(s)) return CachedNetworkImageProvider(s);
      if (_isAssetImage(s)) return AssetImage(s);
    }
    return null;
  }

  String _formatInitials(String str) {
    final trimmed = str.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.length <= 2 && !trimmed.contains(' ')) {
      return trimmed.toUpperCase();
    }

    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length > 1) {
      final first = parts.first.isNotEmpty ? parts.first[0] : '';
      final last = parts.last.isNotEmpty ? parts.last[0] : '';
      return '$first$last'.toUpperCase();
    }

    return trimmed[0].toUpperCase();
  }

  // ---------------------------------------------------------------------------
  // FULLSCREEN VIEWER
  // ---------------------------------------------------------------------------

  void _showFullScreenImage(BuildContext context, String heroTag, dynamic src) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black,
        pageBuilder: (context, animation, _) {
          return FadeTransition(
            opacity: animation,
            child: _FullScreenImagePage(
              heroTag: heroTag,
              source: src,
              title: fallback is String ? fallback as String : null,
              contentBuilder: _buildFullScreenContent,
              fallbackBuilder: _buildFullScreenFallback,
            ),
          );
        },
      ),
    );
  }

  Widget _buildFullScreenContent(BuildContext context, dynamic src) {
    if (src is String) {
      final s = src.trim();
      if (_isNetworkUrl(s)) {
        if (_isSvgPath(s)) {
          return SvgPicture.network(
            s,
            fit: BoxFit.contain,
            placeholderBuilder: (_) => const _WhiteLoader(),
          );
        }
        return CachedNetworkImage(
          imageUrl: s,
          fit: BoxFit.contain,
          placeholder: (_, _) => const _WhiteLoader(),
          errorWidget: (_, _, _) => _buildFullScreenFallback(context),
        );
      }
      if (_isSvgPath(s)) {
        return SvgPicture.asset(s, fit: BoxFit.contain);
      }
    }

    final provider = _resolveImageProvider(src);
    if (provider == null) return _buildFullScreenFallback(context);

    return Image(
      image: provider,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => _buildFullScreenFallback(context),
    );
  }

  Widget _buildFullScreenFallback(BuildContext context) {
    final child =
        _renderDynamic(context, fallback) ?? _buildDefaultFallback(context);
    final radius = borderRadius ?? AppRadius.md;

    return Center(
      child: Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          color: _bg(context),
          shape: BoxShape.rectangle,
          borderRadius: radius,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Center(child: child),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// FULLSCREEN PAGE (extracted for clarity)
// -----------------------------------------------------------------------------

class _FullScreenImagePage extends StatelessWidget {
  const _FullScreenImagePage({
    required this.heroTag,
    required this.source,
    required this.title,
    required this.contentBuilder,
    required this.fallbackBuilder,
  });

  final String heroTag;
  final dynamic source;
  final String? title;
  final Widget Function(BuildContext, dynamic) contentBuilder;
  final Widget Function(BuildContext) fallbackBuilder;

  @override
  Widget build(BuildContext context) {
    final content = contentBuilder(context, source);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: title != null
            ? Text(title!, style: const TextStyle(color: Colors.white))
            : null,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: heroTag.isNotEmpty
              ? Hero(tag: heroTag, child: content)
              : content,
        ),
      ),
    );
  }
}

class _WhiteLoader extends StatelessWidget {
  const _WhiteLoader();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    );
  }
}
