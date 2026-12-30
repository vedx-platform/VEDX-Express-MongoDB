// lib/app/modules/onboarding/onboarding_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/core/constants/asset_paths.dart';

class OnboardingController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;
  final List<Map<String, String>> onboardingData = [
    {
      "image": AppAssetPaths.onboarding1,
      "title": "Welcome to VEDX",
      "description":
          "Experience a modern, unified education platform designed to connect students, teachers, parents, and institutions across India like never before.",
    },
    {
      "image": AppAssetPaths.onboarding2,
      "title": "The Digital Backbone of Indian Education",
      "description":
          "VEDX brings schools, colleges, and institutes onto one connected ecosystem, making learning, management, and communication simpler and more efficient for everyone.",
    },
    {
      "image": AppAssetPaths.onboarding3,
      "title": "One Login. Every Role. Every Institution.",
      "description":
          "Use a single account to access all your organizations and roles—student, teacher, parent, or admin. Switch effortlessly and stay organized in a unified experience.",
    },
    {
      "image": AppAssetPaths.onboarding4,
      "title": "Everything You Need, Fully Unified",
      "description":
          "Access academics, attendance, homework, communication, fees, transport, library, social learning, events, and more—seamlessly integrated into one powerful platform.",
    },
    {
      "image": AppAssetPaths.onboarding5,
      "title": "AI-Powered. Future-Ready.",
      "description":
          "Unlock smarter insights with AI-driven predictions, automated reminders, personalized suggestions, and intelligent tools that enhance learning and simplify daily tasks.",
    },
    {
      "image": AppAssetPaths.onboarding1,
      "title": "Get Started With Us!",
      "description":
          "Join the VEDX ecosystem and experience the future of education. Log in or register to connect with your institution and begin your journey.",
    },
  ];

  void nextPage() {
    if (currentPage.value < onboardingData.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Get.offNamed(AppRoutes.auth.login); // Navigate to Login page
    }
  }

  void previousPage() {
    if (currentPage.value > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void skipOnboarding() {
    pageController.jumpToPage(onboardingData.length - 1);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
