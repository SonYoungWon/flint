import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/services/chat_service.dart';
import 'package:flint/services/iap_service.dart';
import 'package:flint/services/initial_binding.dart';
import 'package:flint/services/push_service.dart';
import 'package:flint/theme/chat_theme.dart';
import 'package:flint/theme/custom_theme.dart';
import 'package:flint/views/home_page.dart';
import 'package:flint/views/intro/secondary_splash.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  await Firebase.initializeApp();

  final remoteConfig = FirebaseRemoteConfig.instance;
  await remoteConfig.setConfigSettings(RemoteConfigSettings(
    fetchTimeout: const Duration(minutes: 1),
    minimumFetchInterval: const Duration(hours: 1),
  ));
  await remoteConfig.fetchAndActivate();

  await GetStorage.init();
  await logLaunchCount();
  await Jiffy.setLocale('ko');

  Get.put<IapService>(IapService(), permanent: true);
  IapService.to.listenPurchaseStream();

  // Firebase & GetStorage should be ready before putting ChatService
  final chatService = Get.put<ChatService>(ChatService(), permanent: true);
  Get.put(PushService());

  // Terminated State
  final initialLink = await FirebaseDynamicLinks.instance.getInitialLink();
  runApp(Flint(
      client: chatService.client, initialLink: initialLink?.link.toString()));
}

Future<void> logLaunchCount() async {
  final box = GetStorage();
  final launchCount = box.read(Constants.launchCountKey);
  if (launchCount == null) {
    await box.write(Constants.launchCountKey, 1);
  } else {
    await box.write(Constants.launchCountKey, launchCount + 1);
  }
  //debugPrint("Launch Count : ${launchCount == null ? 1 : launchCount + 1}");
}

class Flint extends StatelessWidget {
  final StreamChatClient client;
  final String? initialLink;

  const Flint({
    Key? key,
    required this.client,
    this.initialLink,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      // show status bar
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: GetMaterialApp(
        title: 'Flint',
        home: SecondarySplash(initialLink: initialLink),
        initialBinding: InitialBinding(),
        theme: CustomTheme.defaultTheme,
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        getPages: [
          // should use named route when push HomePage, otherwise some close button won't work
          GetPage(name: '/home', page: () => const HomePage()),
        ],
        builder: (context, child) {
          return Stack(
            children: [
              MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.0)),
                child: StreamChat(
                  client: client,
                  streamChatThemeData: ChatTheme.customTheme,
                  child: child!,
                ),
              ),
              StreamBuilder<RemoteConfigUpdate>(
                stream: FirebaseRemoteConfig.instance.onConfigUpdated,
                builder: (context, _) {
                  final popupValue = FirebaseRemoteConfig.instance
                      .getValue(Constants.forcePopupKey);
                  if (popupValue.asInt() == 1) {
                    return Scaffold(
                        body: Container(
                      color: Colors.black87,
                      child: Center(
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.9,
                          height: MediaQuery.of(context).size.height * 0.7,
                          margin: const EdgeInsets.all(20),
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF9F4D9C).withOpacity(0.3),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF9F4D9C).withOpacity(0.1),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                '플린트가 뱅가드클럽이라는 서비스로 리뉴얼 됩니다.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 40),
                              const Text(
                                '기존 사용자분들은 새로운 서비스로 와서 진짜 나랑 잘맞는 사람들을 만나보세요.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 18,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: 40),
                              const Text(
                                '문의사항은 아래 이메일로 보내주세요.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 18,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: 60),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white24,
                                    width: 1,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.email_outlined,
                                      size: 20,
                                      color: Colors.white70,
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'makesflint@gmail.com',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 16,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              TextButton(
                                onPressed: () {
                                  // https://toobatheapp.onelink.me/rWq1/q6c0shmw
                                  launchUrl(Uri.parse(
                                      'https://toobatheapp.onelink.me/rWq1/q6c0shmw'));
                                },
                                child: const Text(
                                  '확인',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
