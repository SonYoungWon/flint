import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class RemoteConfigService extends GetxController {
  static RemoteConfigService get to => Get.find();

  final remoteConfig = FirebaseRemoteConfig.instance;

  Future<void> initConfig() async {
    final setting = RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      minimumFetchInterval: const Duration(hours: 1),
    );

    try {
      await remoteConfig.setConfigSettings(setting);
      await remoteConfig.fetchAndActivate();
    } on PlatformException catch (exception) {
      print(exception);
    } catch (exception) {
      print(
          'Unable to fetch remote config. Cached or default values will be used');
      print(exception);
    }
  }
}
