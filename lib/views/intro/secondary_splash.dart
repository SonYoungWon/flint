// This is a secondary splash screen to be shown right after initial splash screen
// Process phone auth here before entering main page

import '../../controllers/route_controller.dart';

import 'package:flint/services/dynamic_link_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/views/shared_widgets.dart';


class SecondarySplash extends GetView<UserInfoService> {
  final String? initialLink;

  const SecondarySplash({
    Key? key,
    this.initialLink,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (initialLink != null) {
        DynamicLinkService.to.saveInviteCodeIfNeeded(initialLink!);
      }
      controller.loadStartupPage(context, initialLink);

      if (initialLink != null) {
        final routeController = Get.put<RouteController>(RouteController());
        routeController.pushPost(initialLink!);
      }
    });

    return Stack(
      children: [
        Positioned.fill(
            child: Image.asset(
          'assets/images/splash_bg.png',
          fit: BoxFit.fill,
          alignment: Alignment.center,
        )),
        SharedWidgets.rotatingBallActivityIndicator
      ],
    );
  }
}

