import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flint/services/rest_client.dart';
import 'package:flint/utilities.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/error_logger.dart';
import '../services/retrofit_client.dart';
import '../services/user_info_service.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../strings.dart';


enum PushChannel {
  chat,
  interaction,
  marketing,
}

enum ButtonType {
  allow,
  deny,
}

enum PreferredGender {
  male,
  female,
  all
}

enum MenuType {
  invite,
  banList,
  contact,
  tutorial,
  avoidContacts,
  logOut,
}

class SettingsController extends GetxController {
  static SettingsController get to => Get.find();

  static const int chunkSize = 20;
  static const String emailAddress = 'makesflint@gmail.com';
  final _retrofitClient = RetrofitClient(Dio());
  final _restClient = RestClient();
  final _logger = Logger();
  List<Map> bannedUsers = [];
  final List<String> _phoneNumbers = [];
  int _currentBanListPage = 0;
  int _nextBanListPage = 0;
  String appVersion = '';
  String buildNumber = '';


  void launchEmail() async {
    final appVersion = this.appVersion;

    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    String osAndDevice = 'unknown';
    if (Platform.isIOS) {
      final osInfo = await deviceInfo.iosInfo;
      osAndDevice = 'iOS ${osInfo.systemVersion}';
    } else if (Platform.isAndroid) {
      final osInfo = await deviceInfo.androidInfo;
      osAndDevice = 'AOS API ${osInfo.version.sdkInt} | ${osInfo.model}';
    }

    final emailLaunchUri = Uri(
      scheme: 'mailto',
      path: emailAddress,
      query: encodeQueryParameters(<String, String>{
        'body': '\n\n\n\n\n\n\n${Strings.emailFooter}\nv.$appVersion | $osAndDevice'
      }),
    );

    var uri = Uri.parse(emailLaunchUri.toString());

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $uri';
    }
  }

  void handleBanListScrollEvent({required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.85) return;

    if (_nextBanListPage > _currentBanListPage) {
      _currentBanListPage = _nextBanListPage;
      fetchBanList(page: _nextBanListPage);
    }
  }

  Future<void> fetchBanList({required int page}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchBanList(token, page, chunkSize).then((httpResponse) {
      _logger.i(httpResponse);
      if (page == 0) bannedUsers.clear();
      if (httpResponse.data.content.isNotEmpty) {
        final mapList = httpResponse.data.content.map((user) => {'user' : user, 'isBanned' : true});
        bannedUsers.addAll(mapList);
        _nextBanListPage++;
      }
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchBanList', obj: obj);
    });
  }

  void clearBanList() {
    _currentBanListPage = 0;
    _nextBanListPage = 0;
    bannedUsers.clear();
    update();
  }

  Future<void> fetchBanStatus({required int userId, required int index}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchBanStatus(token, userId).then((httpResponse) {
      _logger.i(httpResponse);
      bannedUsers[index]['isBanned'] = httpResponse.data;
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchBanStatus', obj: obj);
    });
  }

  Future<bool> requestContactsPermission() async {
    return await FlutterContacts.requestPermission(readonly: true);
  }

  Future<void> collectUserContacts() async {
    _phoneNumbers.clear();
    final contacts = await FlutterContacts.getContacts(withProperties: true, sorted: false);
    final phones = contacts.expand((contact) => contact.phones).toList(growable: false);
    final phoneNumbers = phones.map((phone) => phone.number);
    _phoneNumbers.addAll(phoneNumbers);

    final token = UserInfoService.to.findToken();
    if (token == null) return;

    await _restClient
        .uploadContacts(token: token, contacts: _phoneNumbers)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'uploadContacts', obj: obj);
    });

    UserInfoService.to.user.value.avoidContacts = true;
  }

  void clearContacts() {
    _phoneNumbers.clear();
  }

  @override
  void onInit() async {
    appVersion = await Utilities.appVersion;
    buildNumber = await Utilities.buildNumber;
    update();
    super.onInit();
  }

  // Helpers
  String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }
}