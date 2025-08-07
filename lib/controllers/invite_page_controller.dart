import 'package:dio/dio.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/views/shared_widgets.dart';
import 'package:share_plus/share_plus.dart';
import '../services/error_logger.dart';
import '../services/remote_config_service.dart';
import '../services/retrofit_client.dart';
import '../services/user_info_service.dart';
import '../../strings.dart';


class InvitePageController extends GetxController {
  static InvitePageController get to => Get.find();

  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  String? inviteCode;


  Future<void> generateInviteCode() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.generateInviteCode(token).then((httpResponse) {
      _logger.i(httpResponse);
      inviteCode = httpResponse.data;
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'generateInviteCode', obj: obj);
    });
  }

  Future<void> shareCode() async {
    final aosParams = AndroidParameters(
        packageName: Constants.bundleId,
        minimumVersion: 40,
        fallbackUrl: Uri.parse(Constants.playStoreUrl));
    const iosParams = IOSParameters(
        bundleId: Constants.bundleId,
        appStoreId: '1611952634',
        minimumVersion: '1.1.5');
    final socialMetaTagParams = SocialMetaTagParameters(
      title: '${UserInfoService.to.user.value.nickname}${Strings.inviteTitle}',
      imageUrl: Uri.parse(Constants.inviteCodeImageUrl),
      description: '${Strings.inviteDescriptionPrefix} ${RemoteConfigService.to.remoteConfig.getInt(Constants.freeStoneRecommendation)}${Strings.inviteDescriptionSuffix}',
    );
    const googleAnalyticsParams = GoogleAnalyticsParameters(
      source: "Invite",
    );

    final dynamicLinkParams = DynamicLinkParameters(
        link: Uri.parse("https://www.makeflint.com/invite?code=$inviteCode"),
        uriPrefix: Constants.dynamicLinkPrefix,
        androidParameters: aosParams,
        iosParameters: iosParams,
        socialMetaTagParameters: socialMetaTagParams,
        googleAnalyticsParameters: googleAnalyticsParams);

    final dynamicLink = await FirebaseDynamicLinks.instance.buildShortLink(dynamicLinkParams);
    Share.share(dynamicLink.shortUrl.toString());
  }
}