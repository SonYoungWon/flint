import 'dart:io';

// packages
import 'package:dio/dio.dart';
import 'package:flint/constants.dart' as Constants;
// services
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../views/shared_app_bar/notification/notice_page.dart';
import '../views/shared_widgets.dart';

enum NoticeType {
  ALL,
  ANNOUNCE,
  EVENT,
}

class NoticePageController extends GetxController {
  static NoticePageController get to => Get.find();

  static const int chunkSize = 100;
  final textEditingController = TextEditingController();
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  final keyword = ''.obs;
  bool isSearching = false;
  NoticeType selectedType = NoticeType.ALL;
  List<Notice> searchResultAll = [];
  List<Notice> searchResultAnnouncement = [];
  List<Notice> searchResultEvent = [];

  /// Data model for Notice Page
  List<NoticeType> noticeTypes = [
    NoticeType.ALL,
    NoticeType.ANNOUNCE,
    NoticeType.EVENT,
  ];

  Future<void> fetchNoticeList({String? keyword, int? initialNoticeId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    isSearching = true;
    update();

    _retrofitClient
        .fetchNoticeList(token, keyword, 0, chunkSize)
        .then((httpResponse) {
      _logger.i(httpResponse);
      searchResultAll.clear();
      searchResultAnnouncement.clear();
      searchResultEvent.clear();

      if (httpResponse.data.content.isNotEmpty) {
        searchResultAll.addAll(httpResponse.data.content);
        searchResultAnnouncement = searchResultAll
            .where((notice) => notice.type == NoticeType.ANNOUNCE.name)
            .toList();
        searchResultEvent = searchResultAll
            .where((notice) => notice.type == NoticeType.EVENT.name)
            .toList();
      }

      isSearching = false;
      update();

      if (initialNoticeId != null) {
        final notice = searchResultAll
            .firstWhereOrNull((notice) => notice.id == initialNoticeId);
        if (notice != null) {
          Get.to(() => NoticePage(notice: notice));
          readNotice(noticeId: notice.id);
        }
      }
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchNoticeList', obj: obj);
    });
  }

  /// This will update readCount and returns Notice object
  /// But for a better responsiveness, do not wait this and just update readCount manually and go ahead
  /// because this is not a critical data
  void readNotice({required int noticeId}) {
    _retrofitClient.readNotice(noticeId).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'readNotice', obj: obj);
    });
  }

  /// like readNotice, do not wait this and just update liked value of Notice manually and go ahead
  /// But update likeCount upon return value of this
  Future<int> likeNotice({required int noticeId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return 0;
    final httpResponse = await _retrofitClient
        .likeNotice(token, noticeId)
        .catchError((Object obj) {
      ErrorLogger().logError(methodName: 'likeNotice', obj: obj);
    });
    return httpResponse.data['heart'];
  }

  void onSelectType(int index) {
    HapticFeedback.selectionClick();
    selectedType = noticeTypes[index];
    update();
  }

  Future<void> shareNotice(Notice notice) async {
    HapticFeedback.selectionClick();
    final text = '${notice.title}\n\n${notice.content}';
    if (notice.imageUrl != null) {
      final response = await http.get(Uri.parse(notice.imageUrl!));
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final file = File(documentsDirectory.path + Constants.sharedImageSuffix);
      file.writeAsBytesSync(response.bodyBytes);
      Share.shareXFiles([XFile(file.path)], text: text);
    } else {
      Share.share(text);
    }
  }

  @override
  void onInit() {
    super.onInit();
    textEditingController.addListener(() {
      keyword.value = textEditingController.text;
    });

    debounce(keyword, (_) {
      fetchNoticeList(keyword: keyword.value);
    }, time: Constants.searchDelay);
  }
}
