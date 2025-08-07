import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../services/feed_service.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flint/constants.dart' as Constants;

import '../services/remote_config_service.dart';


class HomePageController extends GetxController {
  static HomePageController get to => Get.find();
  static const String noticeIdListKey = 'noticeIdList';
  static const String revivalNoticeInfoKey = 'revivalNoticeInfo';
  static const int chunkSize = 10;
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  final showBadge = false.obs;  /// HOT TIME badge on TALK
  bool _allowRefresh = true;
  Timer? _refreshTimer;
  Timer? _badgeTimer;
  Notice? notice;


  // Notice
  void showNoticePopupIfNeeded() {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchNoticeList(token, null, 0, chunkSize).then((httpResponse) {
      _logger.i(httpResponse);
      final noticeToShow = httpResponse.data.content.firstWhereOrNull((notice) => notice.popup || notice.revivalPopup);
      if (noticeToShow != null && _shouldShowNotice(noticeToShow)) {
        notice = noticeToShow;
        update();
        if (!notice!.revivalPopup) {
          _saveToNoticeRecord(noticeToShow);
        }
      }
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchNoticeList', obj: obj);
    });
  }

  /// Save notice id not to show again
  void _saveToNoticeRecord(Notice notice) {
    final box = GetStorage();
    final List<dynamic>? noticeIdList = box.read(noticeIdListKey);
    if (noticeIdList == null) {
      box.write(noticeIdListKey, [notice.id]);
    } else {
      noticeIdList.insert(0, notice.id);
      if (noticeIdList.length > 10) noticeIdList.removeLast();
      box.write(noticeIdListKey, noticeIdList);
    }
  }

  void onTapNoMoreToday(int id) {
    notice = null;
    update();

    final box = GetStorage();
    final map = {
      'id' : id,
      'time' : DateTime.now().millisecondsSinceEpoch
    };
    box.write(revivalNoticeInfoKey, jsonEncode(map));
  }

  bool _hasPassedOneDay(int id) {
    final box = GetStorage();
    final revivalNoticeInfoEncoded = box.read(revivalNoticeInfoKey);
    if (revivalNoticeInfoEncoded == null) return true;

    final Map revivalNoticeInfo = jsonDecode(revivalNoticeInfoEncoded);
    final int savedNoticeId = revivalNoticeInfo['id'];
    if (savedNoticeId != id) return true;

    final int milliseconds = revivalNoticeInfo['time'];
    final savedDateTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    return !savedDateTime.isSameDate(DateTime.now());
  }

  bool _shouldShowNotice(Notice notice) {
    if (notice.revivalPopup) {
      return _hasPassedOneDay(notice.id);
    } else {
      final List<dynamic>? noticeIdList = GetStorage().read(noticeIdListKey);
      if (noticeIdList == null) {
        return true;
      } else {
        return !noticeIdList.contains(notice.id);
      }
    }
  }


  // ETC
  Future<void> refreshFeeds() async {
    if (!_allowRefresh) return;
    _allowRefresh = false;
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(seconds: 3), () {
      _allowRefresh = true;
    });
    FeedService.to.reset();
    await FeedService.to.fetchQuestions(page: 0);
    FeedService.to.refreshCounter.value++;
  }

  void launchUpdatePage() async {
    final urlString = Platform.isAndroid ? Constants.marketUrl : Constants.appStoreUrl;
    final url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  void onInit() {
    super.onInit();

    _badgeTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) {
        final badgeOn = RemoteConfigService.to.remoteConfig.getBool(Constants.badgeOnKey);
        if (!badgeOn) return;
        final now = DateTime.now();
        final startAtHour = RemoteConfigService.to.remoteConfig.getInt(Constants.badgeStartAt);
        final endAtHour = RemoteConfigService.to.remoteConfig.getInt(Constants.badgeEndAt);
        final startAt = DateTime(now.year, now.month, now.day, startAtHour);
        DateTime endAt = DateTime(now.year, now.month, now.day, endAtHour);
        if (endAt.isBefore(startAt)) {
          endAt = DateTime(now.year, now.month, now.day + 1, endAtHour);
        }
        showBadge.value = now.isAfter(startAt) && now.isBefore(endAt);
      },
    );
  }
}

extension DateOnlyCompare on DateTime {
  bool isSameDate(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}