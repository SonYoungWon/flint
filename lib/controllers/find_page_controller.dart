import "package:collection/collection.dart";
// packages
import 'package:dio/dio.dart';
import 'package:flint/constants.dart' as Constants;
// services
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/event_service.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/utilities.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../services/iap_service.dart';
import '../views/shared_widgets.dart';

// Uppercased for the unity to server
enum TopBannerIntent {
  /// Launch web view
  WEBVIEW,

  /// Let's get certificate!
  CERTIFY,

  /// Let's post a question!
  POST,

  /// Shows tutorial
  TUTORIAL,
}

enum RecommendType {
  active,
  nearby,
  authorized,
  tagMatching,
  newMember,
  hotMember,
}

class FindPageController extends GetxController {
  static FindPageController get to => Get.find();
  static const int chunkSize = 20;
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  List<FindPageBanner> banners = [];
  List<FlintUser> hotPicks = [];
  List<PastHotPicks> pastHotPicks = [];
  List<List<PastHotPicks>> pastHotPicks2d = [];
  int _currentPage = 0;
  int _nextPage = 0;

  // Banners
  Future<void> fetchBanners() async {
    _retrofitClient.fetchBanners().then((httpResponse) async {
      _logger.i(httpResponse);
      banners.clear();
      banners = await _findValidBanners(httpResponse.data);
      for (final banner in banners) {
        banner.image = Constants.s3UrlPrefix + banner.image;
      }
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchBanners', obj: obj);
    });
  }

  /// 1. Remove banners that has no minVersion value
  /// 2. Filter banners that have newer minVersion value than current app version
  /// 3. Sort by orderLis
  /// Edit version string before comparison : 1.0.0 -> 10.0, 1.4 -> 14
  Future<List<FindPageBanner>> _findValidBanners(
      List<FindPageBanner> banners) async {
    final appVersionString = await Utilities.appVersion;
    final appVersionStringEdited = appVersionString.replaceFirst('.', '');
    final appVersion = double.parse(appVersionStringEdited);
    final validBanners = banners
        .where((banner) =>
            double.parse(banner.minVersion.replaceFirst('.', '')) <= appVersion)
        .toList();
    validBanners.sort((a, b) => a.listOrder.compareTo(b.listOrder));
    return validBanners;
  }

  // HotPicks
  Future<void> fetchHotPicks() async {
    final token = UserInfoService.to.findToken();
    _retrofitClient.fetchHotPicks(token!).then((httpResponse) async {
      _logger.i(httpResponse);
      hotPicks.clear();
      hotPicks = httpResponse.data;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchHotPicks', obj: obj);
    });
  }

  /// Fetches specific number of hotpicks
  /// Has limit to max 5
  Future<void> fetchMoreHotPicks({required int count}) async {
    final token = UserInfoService.to.findToken();
    _retrofitClient.fetchMoreHotPicks(token!, count).then((httpResponse) async {
      hotPicks.addAll(httpResponse.data);
      update();
      _logger.i(httpResponse);
      EventService.to.logEvent(type: EventLogType.pick_more);

      final stone =
          httpResponse.response.headers[UserInfoService.stoneKey]?.first;
      if (stone != null) {
        IapService.to.availableStone.value = int.parse(stone);
      }
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchHotPicks', obj: obj);
    });
  }

  Future<void> fetchPastHotPicks({required int page}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient
        .fetchPastHotPicks(token, page, chunkSize)
        .then((httpResponse) {
      if (page == 0) {
        pastHotPicks.clear();
        _nextPage++;
      }

      if (httpResponse.data.content.isNotEmpty) {
        pastHotPicks.addAll(httpResponse.data.content);
        pastHotPicks2d.clear();
        pastHotPicks2d.addAll(pastHotPicks.slices(2));
      }
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchPastHotPicks', obj: obj);
    });
  }

  void handleScrollEvent({required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.9) return;

    if (_nextPage > _currentPage) {
      _currentPage = _nextPage;
      fetchPastHotPicks(page: _nextPage);
    }
  }

  Future<void> notifyFreeHotPicksOpen({required int targetId}) async {
    EventService.to.logEvent(type: EventLogType.profile_open);
    final token = UserInfoService.to.findToken();
    _retrofitClient
        .notifyFreeHotPicksOpen(token!, targetId)
        .then((httpResponse) async {
      _logger.i(httpResponse);
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'notifyFreeHotPicksOpen', obj: obj);
    });
  }
}
