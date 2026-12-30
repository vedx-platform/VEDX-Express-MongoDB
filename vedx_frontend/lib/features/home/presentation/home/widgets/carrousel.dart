import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class AppCarouselSliderWithIndicator extends StatefulWidget {
  /// Supports:
  /// - Asset image path
  /// - Network image URL
  /// - SVG asset path
  /// - SVG network URL
  const AppCarouselSliderWithIndicator({super.key, required this.images});

  final List<String> images;

  @override
  State<AppCarouselSliderWithIndicator> createState() =>
      _AppCarouselSliderWithIndicatorState();
}

class _AppCarouselSliderWithIndicatorState
    extends State<AppCarouselSliderWithIndicator> {
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  // ------------------------------------------------------------
  // IMAGE BUILDER
  // ------------------------------------------------------------
  Widget _buildImage(String source) {
    final bool isNetwork = source.startsWith('http');
    final bool isSvg = source.toLowerCase().endsWith('.svg');

    return ClipRRect(
      borderRadius: AppRadius.md,
      child: SizedBox(
        width: double.infinity,
        height: Get.height * 0.25,
        child: isSvg
            ? _buildSvg(source, isNetwork)
            : _buildRasterImage(source, isNetwork),
      ),
    );
  }

  Widget _buildSvg(String source, bool isNetwork) {
    return isNetwork
        ? SvgPicture.network(
            source,
            fit: BoxFit.cover,
            placeholderBuilder: (_) => _loading(),
          )
        : SvgPicture.asset(source, fit: BoxFit.cover);
  }

  Widget _buildRasterImage(String source, bool isNetwork) {
    return isNetwork
        ? CachedNetworkImage(
            imageUrl: source,
            fit: BoxFit.cover,
            placeholder: (_, _) => _loading(),
            errorWidget: (_, _, _) => _error(),
          )
        : Image.asset(source, fit: BoxFit.cover);
  }

  Widget _loading() =>
      const Center(child: CircularProgressIndicator(strokeWidth: 2));

  Widget _error() => const Center(child: Icon(Icons.broken_image, size: 40));

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          margin: EdgeInsets.zero,
          elevation: 4,
          color: AppColors.surface(context),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
          child: CarouselSlider(
            carouselController: _carouselController,
            options: CarouselOptions(
              height: Get.height * 0.20,
              viewportFraction: 1,
              autoPlay: true,
              enableInfiniteScroll: true,
              autoPlayInterval: const Duration(seconds: 3),
              autoPlayAnimationDuration: const Duration(milliseconds: 900),
              pauseAutoPlayOnTouch: true,
            ),
            items: widget.images.map((img) => _buildImage(img)).toList(),
          ),
        ),

        // const SizedBox(height: 10),
        //
        // /// ✅ Smooth Page Indicator
        // AnimatedSmoothIndicator(
        //   activeIndex: _currentIndex,
        //   count: widget.images.length,
        //   effect: WormEffect(
        //     dotHeight: 7,
        //     dotWidth: 7,
        //     spacing: 6,
        //     activeDotColor: AppColors.white,
        //     dotColor: AppColors.white.withOpacity(0.25),
        //   ),
        //   onDotClicked: (index) {
        //     _carouselController.animateToPage(index);
        //   },
        // ),
      ],
    );
  }
}
