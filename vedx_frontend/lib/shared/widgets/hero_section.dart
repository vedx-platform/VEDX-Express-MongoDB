import 'dart:async';

import 'package:flutter/material.dart';

class AppHeroSection extends StatefulWidget {
  final List<String> backgroundImageUrls;
  final String? logoUrl;
  final String titleText;
  final Widget? titleWidget;
  final double height;
  final Duration autoScrollInterval;
  final Curve scrollCurve;
  final bool showLogo;
  final bool showTitle;
  final double logoSize;
  final BoxFit backgroundFit;
  final Alignment logoAlignment;
  final EdgeInsets contentPadding;

  const AppHeroSection({
    super.key,
    required this.backgroundImageUrls,
    this.logoUrl,
    required this.titleText,
    this.titleWidget,
    this.height = 300.0,
    this.autoScrollInterval = const Duration(seconds: 5),
    this.scrollCurve = Curves.easeInOut,
    this.showLogo = true,
    this.showTitle = true,
    this.logoSize = 100.0,
    this.backgroundFit = BoxFit.cover,
    this.logoAlignment = Alignment.bottomLeft,
    this.contentPadding = const EdgeInsets.all(20.0),
  });

  @override
  State<AppHeroSection> createState() => _AppHeroSectionState();
}

class _AppHeroSectionState extends State<AppHeroSection>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _currentPage = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);

    // Start auto-scrolling if there are multiple images
    if (widget.backgroundImageUrls.length > 1) {
      _startAutoScroll();
    }
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(widget.autoScrollInterval, (_) {
      if (_pageController.hasClients) {
        final nextPage = (_currentPage + 1) % widget.backgroundImageUrls.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 800),
          curve: widget.scrollCurve,
        );
      }
    });
  }

  void _stopAutoScroll() {
    if (_timer.isActive) {
      _timer.cancel();
    }
  }

  @override
  void dispose() {
    _stopAutoScroll();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          // Background Images Carousel
          _buildBackgroundCarousel(),

          // Content
          Positioned.fill(
            child: Padding(
              padding: widget.contentPadding,
              child: Align(
                alignment: widget.logoAlignment,
                child: _buildContent(theme),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundCarousel() {
    return PageView.builder(
      controller: _pageController,
      itemCount: widget.backgroundImageUrls.length,
      onPageChanged: (index) {
        setState(() {
          _currentPage = index;
        });
      },
      itemBuilder: (context, index) {
        final imageUrl = widget.backgroundImageUrls[index];

        return Image.network(
          imageUrl,
          fit: widget.backgroundFit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(child: CircularProgressIndicator());
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[900],
              child: Icon(
                Icons.image_not_supported,
                size: 60,
                color: Colors.grey[600],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildContent(ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Logo
        if (widget.showLogo && widget.logoUrl != null) _buildLogo(),

        // Spacer between logo and title
        if (widget.showLogo && widget.logoUrl != null)
          const SizedBox(width: 20.0),

        // Title Content
        Expanded(child: _buildTitleContent(theme)),
      ],
    );
  }

  Widget _buildLogo() {
    return Container(
      width: widget.logoSize,
      height: widget.logoSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 10.0,
            offset: const Offset(0, 4.0),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.network(
          widget.logoUrl!,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[200],
              child: Icon(
                Icons.business,
                size: widget.logoSize * 0.4,
                color: Colors.grey,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTitleContent(ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title Text
        if (widget.showTitle)
          Text(
            widget.titleText,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.8),
                  blurRadius: 6.0,
                  offset: const Offset(0, 2.0),
                ),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

        // Custom Title Widget
        if (widget.titleWidget != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: widget.titleWidget!,
          ),
      ],
    );
  }
}

// Example usage:
