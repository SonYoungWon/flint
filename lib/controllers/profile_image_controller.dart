import 'package:dio/dio.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/services/rest_client.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:get/get.dart';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:logger/logger.dart';


class ProfileImageController extends GetxController {
  final _retrofitClient = RetrofitClient(Dio());
  final _restClient = RestClient();
  final _logger = Logger();

  static ProfileImageController get to => Get.find();


  Future<Uint8List> compressImage({required Uint8List imageBytes, int? size}) async {
    final result = await FlutterImageCompress.compressWithList(
      imageBytes,
      minHeight: size ?? Get.width.toInt() * 3,
      minWidth: size ?? Get.width.toInt() * 3,
      quality: 100,
      rotate: 0,
    );
    print('Before : ${imageBytes.length}');
    print('After : ${result.length}');
    return result;
  }

  Future<String> uploadImage({required Uint8List imageBytes}) async {
    final token = UserInfoService.to.findToken();

    final media = UploadMedia(
        contentType: 'image',
        ext: 'jpeg',
        size: imageBytes.lengthInBytes,
    );

    final httpResponse = await _retrofitClient.fetchS3Signature(token!, media);
    final Map<String, String> signature = Map.from(httpResponse.response.data);
    final response = await _restClient.uploadFile(signature: signature, data: imageBytes);
    _logger.i(response);
    return signature['key']!;
  }
}