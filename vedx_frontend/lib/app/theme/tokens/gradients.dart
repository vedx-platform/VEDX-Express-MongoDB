import 'package:flutter/material.dart';

class AppGradients {
  // Private constructor to prevent instantiation
  AppGradients._();

  // ========== LIGHT GRADIENTS (10) ==========

  /// Rose Gold - Luxurious metallic rose
  static const LinearGradient roseGold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD4AF37), Color(0xFFE8C37D), Color(0xFFBF8F2A)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Gold Leaf - Premium warm gold shimmer
  static const SweepGradient goldLeaf = SweepGradient(
    center: Alignment.center,
    colors: [Color(0xFFF9D423), Color(0xFFFF4E50), Color(0xFFF9D423)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Cosmic Pop - Vibrant cosmic blend
  static const LinearGradient cosmicPop = LinearGradient(
    colors: [Color(0xFFe81cff), Color(0xFF40c9ff)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Sunrise - Warm golden sunrise
  static const LinearGradient sunrise = LinearGradient(
    colors: [Color(0xFFf6d365), Color(0xFFfda085)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Coral Dream - Soft coral to peach
  static const LinearGradient coralDream = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF9A9E), Color(0xFFFAD0C4)],
  );

  /// Sunset Glow - Vibrant sunset orange
  static const RadialGradient sunsetGlow = RadialGradient(
    center: Alignment.topRight,
    radius: 2.0,
    colors: [Color(0xFFFF512F), Color(0xFFF09819)],
  );

  /// Golden Hour - Rich golden hour glow
  static const RadialGradient goldenHour = RadialGradient(
    center: Alignment.center,
    radius: 1.8,
    colors: [Color(0xFFFFD200), Color(0xFFF7971E)],
  );

  /// Peach Blossom - Soft warm peach
  static const LinearGradient peachBlossom = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFDAB9), Color(0xFFFFB88C), Color(0xFFFF9A76)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Fresh Green - Vibrant natural green
  static const LinearGradient freshGreen = LinearGradient(
    colors: [Color(0xFF56ab2f), Color(0xFFA8E063)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Digital Dream - Modern vibrant tech gradient
  static const LinearGradient digitalDream = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C63FF), Color(0xFF3F3D9E), Color(0xFF1A1A4E)],
    stops: [0.0, 0.5, 1.0],
  );

  // ========== DARK GRADIENTS (10 - Different Color Families) ==========

  /// Midnight Blue - Deep rich blue (Blue family)
  static const LinearGradient midnightBlue = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF3B82F6)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Forest Canopy - Deep rich green (Green family)
  static const LinearGradient forestCanopy = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B3D0B), Color(0xFF1B5E20), Color(0xFF2E7D32)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Terracotta - Warm earthy terracotta (Orange/Red family)
  static const LinearGradient terracotta = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE2725B), Color(0xFFC0392B), Color(0xFF922B21)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Bronze Age - Metallic bronze (Brown/Gold family)
  static const LinearGradient bronzeAge = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5C2D1A), Color(0xFF8B4513), Color(0xFFCD7F32)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Velvet Night - Deep purple (Purple family)
  static const LinearGradient velvetNight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A0A2E), Color(0xFF2D1B69), Color(0xFF4A1942)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Burgundy Velvet - Rich red wine (Red family)
  static const LinearGradient burgundyVelvet = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2D0000), Color(0xFF4A0000), Color(0xFF800000)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Deep Ocean - Teal/Cyan (Teal family)
  static const LinearGradient deepOcean = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Noir Classic - Sophisticated dark (Charcoal family)
  static const LinearGradient noirClassic = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A0A0A), Color(0xFF1A1A2E), Color(0xFF2D2D44)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Indigo Night - Deep indigo (Indigo family)
  static const LinearGradient indigoNight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A0533), Color(0xFF2B1B4D), Color(0xFF4B2B7A)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Dark Amber - Rich amber (Amber family)
  static const LinearGradient darkAmber = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF134e5e), Color(0xFF71b280)],
    stops: [0.0, 1.0],
  );

  // ========== MATURE GRADIENTS (10 - Premium Sophisticated) ==========

  /// Royal Plum - Luxurious plum
  static const LinearGradient royalPlum = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2c1a4d), Color(0xFF4a1942), Color(0xFF6B2D5B)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Stormy Sky - Sophisticated blue-grey
  static const LinearGradient stormySky = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2C3E50), Color(0xFF4CA1AF), Color(0xFF2C3E50)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Vintage Wine - Mature wine red
  static const LinearGradient vintageWine = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1F1C18), Color(0xFF6B1A2A), Color(0xFF8E0E00)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Autumn Ember - Warm autumn tones
  static const LinearGradient autumnEmber = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD1913C), Color(0xFFFFD194), Color(0xFFD1913C)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Carbon Fiber - Premium industrial
  static const LinearGradient carbonFiber = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF232526), Color(0xFF414345), Color(0xFF232526)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Grapefruit - Mature pink-orange
  static const LinearGradient grapefruit = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE55D87), Color(0xFF5FC3E4)],
  );

  /// Mint Chocolate - Sophisticated green-brown
  static const LinearGradient mintChocolate = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF235487), Color(0xFF56D4DD)],
  );

  /// Digital Purple - Premium tech purple
  static const LinearGradient digitalPurple = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A1A4E), Color(0xFF3F3D9E), Color(0xFF6C63FF)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Ocean Depths - Sophisticated blue
  static const LinearGradient oceanDepths = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A2980), Color(0xFF26D0CE)],
  );

  /// Arctic Blue - Mature cool blue
  static const LinearGradient arcticBlue = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2C3E50), Color(0xFF3498DB)],
  );

  // ========== UTILITY METHODS ==========

  /// Get all light gradients as a list
  static List<Gradient> get lightGradients => [
    roseGold,
    goldLeaf,
    cosmicPop,
    sunrise,
    coralDream,
    sunsetGlow,
    goldenHour,
    peachBlossom,
    freshGreen,
    digitalDream,
  ];

  /// Get all dark gradients as a list
  static List<Gradient> get darkGradients => [
    midnightBlue,
    forestCanopy,
    terracotta,
    bronzeAge,
    velvetNight,
    burgundyVelvet,
    deepOcean,
    noirClassic,
    indigoNight,
    darkAmber,
  ];

  /// Get all mature gradients as a list
  static List<Gradient> get matureGradients => [
    royalPlum,
    stormySky,
    vintageWine,
    autumnEmber,
    carbonFiber,
    grapefruit,
    mintChocolate,
    digitalPurple,
    oceanDepths,
    arcticBlue,
  ];

  /// Get all gradients combined
  static List<Gradient> get allGradients => [
    ...lightGradients,
    ...darkGradients,
    ...matureGradients,
  ];

  /// Get gradient by index with safety (cycles through all)
  static Gradient getGradientByIndex(int index) {
    final gradients = allGradients;
    return gradients[index % gradients.length];
  }

  /// Get random gradient from all
  static Gradient get randomGradient {
    final gradients = allGradients;
    return gradients[DateTime.now().millisecondsSinceEpoch % gradients.length];
  }

  /// Get random light gradient
  static Gradient get randomLightGradient {
    final gradients = lightGradients;
    return gradients[DateTime.now().millisecondsSinceEpoch % gradients.length];
  }

  /// Get random dark gradient
  static Gradient get randomDarkGradient {
    final gradients = darkGradients;
    return gradients[DateTime.now().millisecondsSinceEpoch % gradients.length];
  }

  /// Get random mature gradient
  static Gradient get randomMatureGradient {
    final gradients = matureGradients;
    return gradients[DateTime.now().millisecondsSinceEpoch % gradients.length];
  }

  /// Get dominant color from gradient (useful for shadows)
  static Color getDominantColor(Gradient gradient) {
    if (gradient is LinearGradient) {
      return gradient.colors.first;
    } else if (gradient is RadialGradient) {
      return gradient.colors.first;
    } else if (gradient is SweepGradient) {
      return gradient.colors.first;
    }
    return Colors.grey;
  }

  /// Get shadow color for a gradient
  static Color getShadowColor(Gradient gradient, {double opacity = 0.3}) {
    final color = getDominantColor(gradient);
    return color.withValues(alpha: opacity);
  }

  /// Check if gradient is light (by checking first color brightness)
  static bool isLightGradient(Gradient gradient) {
    final color = getDominantColor(gradient);

    // Using standard luminance formula
    final luminance = 0.299 * color.r + 0.587 * color.g + 0.114 * color.b;

    return luminance > 0.5;
  }
}
