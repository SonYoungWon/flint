import 'package:get/get.dart';


class TabBarController extends GetxService {
  final currentIndex = 0.obs;

  static TabBarController get to => Get.find();
}