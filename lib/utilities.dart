import 'dart:math';

import 'package:flint/strings.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';

class Utilities {
  /// Adds thousand separator
  static final numberFormatter = NumberFormat.decimalPattern('ko_KR');
  static final countFormatter = NumberFormat.compact();
  static final dateFormatSingleLine = DateFormat("MMM d yyyy");
  static final dateFormatMultiLine = DateFormat("MMM d\nyyyy");
  static final dateTimeFormatMultiLine = DateFormat("yy.MM.dd\nHH:mm");
  static final dateTimeFormatter = DateFormat("yy.MM.dd  HH:mm");
  static final dateFormatter = DateFormat("yy.MM.dd");
  static final chatDividerFormatter = DateFormat("MMMMd");
  static final groupByDateFormatter = DateFormat("yyyy.MM.dd");
  static final feedbackDateFormatter = DateFormat("yMMMMd");

  static String formatBytes(int bytes, {int decimals = 2}) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];
    var i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  /// Convert fetched hex string to Color widget
  static Color hexToColor(String hex) {
    hex = hex.toUpperCase().replaceAll('#', '');
    hex = hex.toUpperCase().replaceAll('0XFF', '');
    hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  static String dateTimeString(int milliseconds) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    return dateTimeFormatter.format(dateTime);
  }

  static String dateString(int milliseconds) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    return dateFormatter.format(dateTime);
  }

  static String groupingDateFromMilliseconds(int milliseconds) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);

    if (dateTime.isToday) {
      return Strings.today;
    } else if (dateTime.isYesterday) {
      return Strings.aDayAgo;
    } else if (dateTime.isDayBeforeYesterday) {
      return Strings.twoDaysAgo;
    } else {
      return groupByDateFormatter.format(dateTime);
    }
  }

  static String timeStampFromMilliseconds(int milliseconds) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    final diff = DateTime.now().difference(dateTime);

    if (diff.inDays > 28) {
      return dateFormatMultiLine.format(dateTime);
    } else if ((diff.inDays / 7).floor() > 0 && (diff.inDays / 7).floor() < 5) {
      return '${(diff.inDays / 7).floor()}w';
    } else if (diff.inDays > 0) {
      return '${diff.inDays}d';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m';
    } else if (diff.inSeconds > 30) {
      return '${diff.inSeconds}s';
    } else {
      return Strings.now;
    }
  }

  static String timeStampFromMillisecondsKor(int milliseconds) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    final diff = DateTime.now().difference(dateTime);

    if (diff.inDays > 28) {
      return chatDividerFormatter.format(dateTime);
    } else if ((diff.inDays / 7).floor() > 0 && (diff.inDays / 7).floor() < 5) {
      return '${(diff.inDays / 7).floor()}주 전';
    } else if (diff.inDays > 0) {
      return '${diff.inDays}일 전';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}시간 전';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}분 전';
    } else if (diff.inSeconds > 30) {
      return '${diff.inSeconds}초 전';
    } else {
      return Strings.now;
    }
  }

  static String ageFromBirthdate(String? birthdate) {
    if (birthdate == null) return '';
    if (birthdate.length == 8) {
      final year = int.parse(birthdate.substring(0, 4));
      final month = int.parse(birthdate.substring(4, 6));
      final day = int.parse(birthdate.substring(6, 8));

      final birthDate = DateTime(year, month, day);
      final today = DateTime.now();

      int age = today.year - birthDate.year;
      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }
      age++;
      return age.toString();
    } else {
      return '';
    }
  }

  static String implicitAgeFromBirthdate(String? birthdate) {
    if (birthdate == null) return '';
    if (birthdate.length == 8) {
      final year = int.parse(birthdate.substring(0, 4));
      final month = int.parse(birthdate.substring(4, 6));
      final day = int.parse(birthdate.substring(6, 8));

      final birthDate = DateTime(year, month, day);
      final today = DateTime.now();

      int age = today.year - birthDate.year;
      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }
      age++;
      age -= age % 10;
      return '$age대';
    } else {
      return '';
    }
  }

  static Future<String> get appVersion async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  static Future<String> get buildNumber async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.buildNumber;
  }

  static Future<bool> shouldUpdate(String minVersion) async {
    final currentVersion = await appVersion;
    final int currentVersionInt = int.parse(currentVersion.replaceAll('.', ''));
    final int minVersionInt = int.parse(minVersion.replaceAll('.', ''));
    debugPrint(
        'Parsed currentVersion : $currentVersionInt | Parsed minVersion  : $minVersionInt');
    return currentVersionInt < minVersionInt;
  }

  /// 0 ... 9999
  static int get randomId {
    return Random().nextInt(10000);
  }
}

extension DateUtils on DateTime {
  bool get isToday {
    final now = DateTime.now();
    return now.day == day && now.month == month && now.year == year;
  }

  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return yesterday.day == day &&
        yesterday.month == month &&
        yesterday.year == year;
  }

  bool get isDayBeforeYesterday {
    final dayBeforeYesterday = DateTime.now().subtract(const Duration(days: 2));
    return dayBeforeYesterday.day == day &&
        dayBeforeYesterday.month == month &&
        dayBeforeYesterday.year == year;
  }
}
