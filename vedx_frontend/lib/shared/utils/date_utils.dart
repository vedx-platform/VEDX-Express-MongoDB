import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  /// Formats a [DateTime] as `"d MMM, yyyy"` (e.g., `"5 Jan, 2025"`).
  static String formatDate(DateTime date, {String format = 'dd MMM, yyyy'}) {
    return DateFormat(format).format(date);
  }

  /// Formats a [TimeOfDay] as `"h:mm a"` (e.g., `"10:30 AM"`).
  static String formatTime(DateTime time, {String format = 'hh:mm a'}) {
    return DateFormat(format).format(time);
  }

  /// Formats a [TimeOfDay] as `"h:mm a"` (e.g., `"10:30 AM"`).
  static String formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    return DateFormat.jm().format(dt);
  }

  /// Formats a [TimeOfDay] as 24-hour `"HH:mm"` (e.g., `"14:30"`).
  static String? formatTimeOfDay24h(TimeOfDay? tod) {
    if (tod == null) return null;
    return '${tod.hour.toString().padLeft(2, '0')}:${tod.minute.toString().padLeft(2, '0')}';
  }

  /// Parses a 24-hour `"HH:mm"` string to [TimeOfDay].
  static TimeOfDay? parse24hTime(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return null;
    final parts = timeStr.split(':');
    if (parts.length >= 2) {
      return TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 0,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    }
    return null;
  }

  static DateTime? tryParse(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      return DateTime.parse(dateStr);
    } catch (_) {
      return null;
    }
  }

  /// Example: 5 March, 2024
  static String formatDateFull(DateTime date) {
    return DateFormat("d MMMM, yyyy").format(date);
  }

  /// Example: 5 Mar, 24
  static String formatDateShort(DateTime date) {
    return DateFormat("d MMM, yy").format(date);
  }

  /// Example: 5 March 2024 at 2:45 PM
  static String formatWithTime(DateTime date) {
    final datePart = DateFormat("d MMMM yyyy").format(date);
    final timePart = DateFormat("h:mm a").format(date);
    return "$datePart at $timePart";
  }

  static String dayAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return "Today";
    } else if (difference.inDays == 1) {
      return "Yesterday";
    } else if (difference.inDays < 7) {
      return "${difference.inDays}d ago";
    } else if (difference.inDays < 30) {
      return "${difference.inDays ~/ 7}w ago";
    } else {
      return "${difference.inDays ~/ 30}mo ago";
    }
  }

  static String timeAgo(DateTime date) {
    final Duration diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) return "just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes} min ago";
    if (diff.inHours < 24) return "${diff.inHours} hr ago";
    if (diff.inDays < 7) {
      return "${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago";
    }
    return DateFormat('dd MMM yyyy').format(date);
  }

  static bool isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }
}
