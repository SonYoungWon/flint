import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

/// None-Retrofit, manual handling APIs
class RestClient {
  Dio dio = Dio();
  RestClient._privateConstructor();
  static final RestClient _instance = RestClient._privateConstructor();

  factory RestClient() {
    return _instance;
  }

  // None Retrofit APIs
  Future<Response> uploadFile(
      {required Map<String, String> signature, required Uint8List data}) async {
    FormData formData = FormData.fromMap({
      'Content-Type': signature['Content-Type'],
      'Policy': signature['Policy'],
      'X-Amz-Algorithm': signature['X-Amz-Algorithm'],
      'X-Amz-Credential': signature['X-Amz-Credential'],
      'X-Amz-Date': signature['X-Amz-Date'],
      'X-Amz-Signature': signature['X-Amz-Signature'],
      'acl': signature['acl'],
      'key': signature['key'],
      'x-amz-meta-uuid': signature['x-amz-meta-uuid'],
      'file': MultipartFile.fromBytes(data),
    });

    return dio.post(
      'https://${signature['Host']}',
      data: formData,
      onSendProgress: (int sent, int total) {
        debugPrint('Upload status : ${sent / total * 100}');
      },
    ).whenComplete(() {
      debugPrint('Upload file complete.\nSize : ${data.length}');
    }).catchError((error) {
      debugPrint("error:${error.toString()}");
    });
  }

  Future<Response> uploadContacts(
      {required String token, required List<String> contacts}) async {
    print('Contacts : $contacts');
    return dio.post(
      'https://makeflint.com:443/api/userContact',
      data: contacts,
      options: Options(
        headers: {
          'flintToken': token,
          'Content-Type': 'application/json',
        },
      ),
    );
  }
}
