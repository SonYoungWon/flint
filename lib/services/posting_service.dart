import 'package:flint/services/event_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import '../strings.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flint/utilities.dart';
import 'user_info_service.dart';
import 'error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/models/data_model.dart';
import 'package:flint/services/rest_client.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';


enum QuestionType {
  plain, poll
}

class PostingService extends GetxController {
  static const int minOptionCount = 2;
  static const int maxOptionCount = 4;
  static const String announcement = '공지';

  final _retrofitClient = RetrofitClient(Dio());
  final _restClient = RestClient();
  final _logger = Logger();
  List<Tag> postingTags = [];
  Tag? selectedTag;
  Uint8List? imageBytes;
  Poll poll = Poll(allowMulti: false, count: 0, options: []);

  static PostingService get to => Get.find();

  void onTapTag(int index) {
    HapticFeedback.selectionClick();
    selectedTag = postingTags[index];
    update();
  }

  // User tag APIs
  void fetchQuestionTags() async {
    if (postingTags.isNotEmpty) return;

    final token = UserInfoService.to.findToken();
    _retrofitClient.fetchAvailableTags(token!).then((httpResponse) {
      if (UserInfoService.to.user.value.admin) {
        postingTags = httpResponse.data;
      } else {
        postingTags = httpResponse.data.where((tag) => !tag.name.contains(announcement)).toList(growable: false);
      }
      postingTags.sort((a, b) => a.tagOrder.compareTo(b.tagOrder));
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchPostingTags', obj: obj);
    });
  }

  /// Returns true if valid
  bool validateUserInput({required bool isEditing, required QuestionType type, String? title, required String content}) {
    if (selectedTag == null) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.tagNotSelected);
      return false;
    }
    if (title != null && title.isEmpty) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.titleHint);
      return false;
    }
    if (type == QuestionType.plain && content.isEmpty) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.questionEmpty);
      return false;
    }
    if (type == QuestionType.poll && !isEditing) {
      final valid = poll.options.every((option) {
        return option.title != null && option.title!.isNotEmpty;
      });
      if (!valid) {
        SharedWidgets.showSnackBar(Strings.wait, Strings.pollOptionHint);
        return false;
      }
    }
    return true;
  }

  /// Returns true when succeeds
  Future<Post> postQuestion({required QuestionType type, required String title, required String content}) async {
    final token = UserInfoService.to.findToken();
    Map<String, String>? signature;

    if (imageBytes != null) {
      debugPrint('Upload image size : ${Utilities.formatBytes(imageBytes!.lengthInBytes)}');

      final media = UploadMedia(
          contentType: 'image',
          ext: 'jpeg',
          size: imageBytes!.lengthInBytes
      );

      final httpResponse = await _retrofitClient.fetchS3Signature(token!, media);
      signature = Map.from(httpResponse.response.data);
      final response = await _restClient.uploadFile(signature: signature, data: imageBytes!);
      _logger.i(response);
    }

    final newPost = Post(
      images: signature == null ? null : [signature['key']!],
      tags: [selectedTag!],
      title: title,
      text: content,
      writer: UserInfoService.to.user.value,
      poll: type == QuestionType.poll ? poll : null,
      hot: false,
      deleted: false,
    );

    final postingResponse = await _retrofitClient.postQuestion(token!, newPost)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'postQuestion', obj: obj);
    });

    _logger.i(postingResponse);
    EventService.to.logEvent(type: EventLogType.post);
    return postingResponse.data;
  }

  Future<Post> updateQuestion({required Post question}) async {
    final token = UserInfoService.to.findToken();

    if (imageBytes != null) {
      //debugPrint('Upload image size : ${Utilities.formatBytes(imageBytes!.lengthInBytes)}');

      final media = UploadMedia(
          contentType: 'image',
          ext: 'jpeg',
          size: imageBytes!.lengthInBytes
      );

      final httpResponse = await _retrofitClient.fetchS3Signature(token!, media);
      final Map<String, String>? signature = Map.from(httpResponse.response.data);
      if (signature != null) {
        final response = await _restClient.uploadFile(signature: signature, data: imageBytes!);
        question.images = [signature['key']!];
        _logger.i(response);
      }
    }

    final postingResponse = await _retrofitClient.postQuestion(token!, question).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'updateQuestion', obj: obj);
    });

    _logger.i(postingResponse);
    return postingResponse.data;
  }

  void addPollOption() {
    if (poll.options.length >= maxOptionCount) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.maxOptionWarning);
      return;
    }

    poll.options.add(PollOption(
      id: Utilities.randomId,
      count: 0,
      userIdList: [],
      hasMe: false,
    ));

    update();
  }

  void removePollOption(int index) {
    if (poll.options.length <= minOptionCount) {
      SharedWidgets.showSnackBar(Strings.wait, Strings.minOptionWarning);
      return;
    }
    
    poll.options.removeAt(index);
    update();
  }

  void onTapAllowMulti() {
    HapticFeedback.selectionClick();
    poll.allowMulti = !poll.allowMulti;
    update();
  }

  @override
  void onInit() {
    super.onInit();
    final option0 = PollOption(
      id: Utilities.randomId,
      count: 0,
      userIdList: [],
      hasMe: false,
    );
    final option1 = PollOption(
      id: Utilities.randomId,
      count: 0,
      userIdList: [],
      hasMe: false,
    );
    poll.options.addAll([option0, option1]);
  }
}