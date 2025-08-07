import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flint/services/event_service.dart';
import 'package:flint/utilities.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/views/shared_widgets.dart';
import '../models/data_model.dart';
import '../services/error_logger.dart';
import '../services/rest_client.dart';
import '../services/retrofit_client.dart';
import '../services/user_info_service.dart';
import '../strings.dart';
import 'package:mime/mime.dart';


enum CertStatus {
  NONE,
  SUBMITTED,
  CERTIFIED,
  DENIED
}

enum CertIntent {
  IMAGE,
  LOCATION,
}

class CertifyPageController extends GetxController {
  static CertifyPageController get to => Get.find();

  final _retrofitClient = RetrofitClient(Dio());
  final _restClient = RestClient();
  final _logger = Logger();
  List<CertItem> certItems = [];
  bool policyAgreed = false;
  Uint8List? imageBytes;
  String? imagePath;
  bool showActivityIndicator = false;


  Future<void> fetchCertItems({required int userId}) async {
    await _retrofitClient.fetchCertItems(userId).then((httpResponse) async {
      _logger.i(httpResponse);
      certItems.clear();
      certItems = await _findValidCertItems(httpResponse.data);
      for (final item in certItems) {
        item.icon = Constants.s3UrlPrefix + (item.icon ?? '');
      }
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchCertItems', obj: obj);
    });
  }

  Future<void> requestCert({required int userId, required int certId, required String url, String? description}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.requestCert(token, certId, url, description).then((httpResponse) async {
      _logger.i(httpResponse);
      await fetchCertItems(userId: userId);
      SharedWidgets.showSnackBar(Strings.submitSuccess, Strings.waitResult);
      EventService.to.logEvent(type: EventLogType.apply_cert);
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'requestCert', obj: obj);
    });
  }

  Future<void> cancelCert({required int certId, required int userId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.deleteCertRecord(token, certId).then((httpResponse) async {
      _logger.i(httpResponse);
      await fetchCertItems(userId: userId);
      SharedWidgets.showSnackBar(Strings.success, Strings.certCanceled);
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'cancelCert', obj: obj);
    });
  }

  Future<String> uploadImage() async {
    debugPrint('Upload image size : ${Utilities.formatBytes(imageBytes!.lengthInBytes)}');

    final token = UserInfoService.to.findToken();
    String? memeType = lookupMimeType(imagePath!);
    String? contentType;
    String? extension;
    if (memeType != null) {
      contentType = memeType.split('/').first;
      extension = memeType.split('/').last;
    }

    final media = UploadMedia(
        contentType: contentType ?? 'image',
        ext: extension ?? 'jpeg',
        size: imageBytes!.lengthInBytes
    );

    final httpResponse = await _retrofitClient.fetchS3Signature(token!, media);
    final Map<String, String> signature = Map.from(httpResponse.response.data);
    final response = await _restClient.uploadFile(signature: signature, data: imageBytes!);
    _logger.i(response);

    final hostSplits = signature['Host']!.split('.');
    final prefix = '${hostSplits[0]}.${hostSplits[1]}';
    final suffix = '${hostSplits[2]}.${hostSplits[3]}';
    final path = signature['key']!;
    final url = 'https://$prefix.ap-northeast-2.$suffix/$path';
    debugPrint('url : $url\npath : $path');
    return path;
  }

  // Helpers
  /// 1. Remove CertItems that has no minVersion value
  /// 2. Filter CertItems that have newer minVersion value than current app version
  /// 3. Sort by orderLis
  /// Edit version string before comparison : 1.0.0 -> 10.0, 1.4 -> 14
  Future<List<CertItem>> _findValidCertItems(List<CertItem> items) async {
    final appVersionString = await Utilities.appVersion;
    final appVersionStringEdited = appVersionString.replaceFirst('.', '');
    final appVersion = double.parse(appVersionStringEdited);
    final validItems = items.where((item) => double.parse(item.minVersion.replaceFirst('.', '')) <= appVersion).toList();
    validItems.sort((a, b) => a.listOrder.compareTo(b.listOrder));
    return validItems;
  }
}

