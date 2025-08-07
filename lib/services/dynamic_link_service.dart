import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:flint/views/shared_widgets.dart';
import '../services/error_logger.dart';
import '../services/retrofit_client.dart';
import '../services/user_info_service.dart';
import '../../strings.dart';


enum DynamicLinkType {
  shareQuestion, invite
}

class DynamicLinkService extends GetxController {
  static DynamicLinkService get to => Get.find();

  // These strings are used when compose dynamic Url
  static const String shareQuestionUrlString = 'sharequestion';
  static const String inviteUrlString = 'invite';
  final _retrofitClient = RetrofitClient(Dio());
  String? inviteCode;

  DynamicLinkType? findLinkType(String dynamicLink) {
    DynamicLinkType? type;
    if (dynamicLink.contains(shareQuestionUrlString)) {
      type = DynamicLinkType.shareQuestion;
    } else if (dynamicLink.contains(inviteUrlString)) {
      type = DynamicLinkType.invite;
    }
    return type;
  }

  void saveInviteCodeIfNeeded(String dynamicLink) {
    final type = findLinkType(dynamicLink);
    if (type == DynamicLinkType.invite) {
      inviteCode = dynamicLink.split('=').last;
    }
  }

  Future<bool> redeemInviteCode(String dynamicLink) async {
    final code = dynamicLink.split('=').last;
    final token = UserInfoService.to.findToken();
    if (token == null) return false;

    final httpResponse = await _retrofitClient.redeemInviteCode(token, code).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'redeemInviteCode', obj: obj);
    });

    if (httpResponse.response.statusCode == 200) {
      SharedWidgets.showSnackBar(Strings.codeRedeemedTitle, '');
      return true;
    } else {
      return false;
    }
  }
}