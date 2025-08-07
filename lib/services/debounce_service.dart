import 'package:get/get.dart';

/// Only to save state to prevent serial tabs on profile image
class DebounceService extends GetxController {
  static DebounceService get to => Get.find();
  bool tabEnabled = true;
}