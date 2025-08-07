import 'package:flint/services/user_info_service.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../utilities.dart';


class LocationService extends GetxController {
  static LocationService get to => Get.find();

  Future<void> updateLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled don't continue
      // accessing the position and request users of the
      // App to enable the location services.
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied, next time you could try
        // requesting permissions again (this is also where
        // Android's shouldShowRequestPermissionRationale
        // returned true. According to Android guidelines
        // your App should show an explanatory UI now.
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low
    );
    UserInfoService.to.user.value.x = position.latitude.toString();
    UserInfoService.to.user.value.y = position.longitude.toString();
    await UserInfoService.to.updateUserInfo();
  }

  String? distance({String? x, String? y}) {
    if (x == null || y == null) return null;
    final user = UserInfoService.to.user.value;
    if (user.x == null || user.y == null) return null;

    final distanceInMeters = Geolocator.distanceBetween(
      double.parse(x),
      double.parse(y),
      double.parse(user.x!),
      double.parse(user.y!),
    );

    if (distanceInMeters < 1000) {
      final meter = distanceInMeters.toInt();
      final meterFormatted = Utilities.numberFormatter.format(meter);
      return meterFormatted + 'm';
    }

    final km = (distanceInMeters ~/ 1000).toInt();
    final kmFormatted = Utilities.numberFormatter.format(km);
    return kmFormatted + 'km';
  }
}