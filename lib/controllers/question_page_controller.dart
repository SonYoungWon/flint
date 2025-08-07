import 'package:flint/controllers/community_page_controller.dart';
import 'package:flint/services/event_service.dart';
import 'package:flint/views/shared_widgets.dart';
import '../strings.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flutter/cupertino.dart';
// Controllers
import 'package:flint/models/data_model.dart';
import 'package:flint/services/error_logger.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/services/retrofit_client.dart';
// External packages
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:share_plus/share_plus.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';


enum DropDownMenuType {
  edit,
  delete,
  report,
  ban,
  share,
}

// Use uppercase to match server response
enum ReactionType {
  HEART,
  GOOD,
  SAD,
  CURIOUS,
  /// Total reaction count
  SUM
}

enum TextFieldIntent {
  newAnswer,
  newReply,
  editAnswerOrReply,
}

/// Controls individual feed page
class QuestionPageController extends GetxController {
  final int postId;

  QuestionPageController(this.postId);
  static QuestionPageController get to => Get.find();

  static const int chunkSize = 20;
  static const listAnimationDuration = Duration(milliseconds: 800);
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  List<Answer> answers = [];
  List<ReactionUser> reactionUsers = [];
  int answerCount = 0;
  int reactionCount = 0;
  int _currentPage = 0;
  int _nextPage = 0;
  bool shouldHideNewAnswer = false;
  bool shouldHideEditAnswer = false;
  ReactionStat reactionStat = ReactionStat(heart: 0, good: 0, sad: 0, curious: 0);
  /// Original answer to show when reply to it
  String selectedAnswerText = '';

  List<MenuItem> dropdownItems({required bool isMe}) {
    if (isMe) {
      return [
        MenuItem(type: DropDownMenuType.edit, title: Strings.editShort),
        MenuItem(type: DropDownMenuType.delete, title: Strings.deleteShort),
      ];
    } else {
      return [
        MenuItem(type: DropDownMenuType.report, title: Strings.reportShort),
        MenuItem(type: DropDownMenuType.ban, title: Strings.ban),
        MenuItem(type: DropDownMenuType.share, title: Strings.share),
      ];
    }
  }

  void handleScrollEvent({required ScrollNotification scroll}) {
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.95) return;

    if (_nextPage > _currentPage) {
      _currentPage = _nextPage;
      fetchAnswers(page: _nextPage);
    }
  }

  Future<Post> vote({required int? questionIndex, required int optionIndex}) async {
    final token = UserInfoService.to.findToken();
    final response = await _retrofitClient.vote(token!, postId, optionIndex).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'vote', obj: obj);
    });

    if (questionIndex != null) {
      CommunityPageController.to.questions[questionIndex] = response.data;
      CommunityPageController.to.update();
    }

    return response.data;
  }

  Future<void> fetchAnswerCount() async {
    final token = UserInfoService.to.findToken();

    _retrofitClient.fetchAnswerCount(token!, postId).then((httpResponse) {
      answerCount = httpResponse.data;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchAnswerCount', obj: obj);
    });
  }

  Future<void> fetchAnswers({required int page}) async {
    final token = UserInfoService.to.findToken();

    await _retrofitClient.fetchAnswers(token!, postId, page, chunkSize).then((httpResponse) {
      if (page == 0) answers.clear();
      if (httpResponse.data.content.isNotEmpty) {
        answers.addAll(_flatten(httpResponse.data.content));
        _nextPage++;
      }
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchAnswers', obj: obj);
    });
  }

  /// parentId is required for a Child
  Future<void> _saveAnswer({required String text, int? parentId}) async {
    final token = UserInfoService.to.findToken();
    final answer = Answer(
        postId: postId,
        parentId: parentId,
        writer: UserInfoService.to.user.value,
        text: text,
        deleted: false,
        public: parentId != null ? !shouldHideEditAnswer : !shouldHideNewAnswer
    );

    _retrofitClient.saveAnswer(token!, answer).then((httpResponse) {
      _logger.i(httpResponse);
      httpResponse.data.expanded = true;

      if (parentId == null) {
        answers.insert(0, httpResponse.data);
      } else {
        final parent = answers.firstWhereOrNull((answer) => answer.id == parentId);
        if (parent != null) {
          final index = _lastChildIndex(parent: parent);
          answers.insert(index + 1, httpResponse.data);

          if (parent.children == null) {
            parent.children = [httpResponse.data];
          } else {
            parent.children?.add(httpResponse.data);
          }
        }
      }
      update();
      fetchAnswerCount();
      EventService.to.logEvent(type: EventLogType.reply, params: {
        'isTopParent': parentId == null,
      });
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'saveAnswer', obj: obj);
    });
  }

  Future<void> _updateAnswer({required int index, required String text}) async {
    final token = UserInfoService.to.findToken();
    final answerToUpdate = answers[index];
    answerToUpdate.text = text;
    answerToUpdate.public = !shouldHideEditAnswer;
    _retrofitClient.saveAnswer(token!, answerToUpdate).then((httpResponse) {
      _logger.i(httpResponse);
      httpResponse.data.expanded = true;
      answers[index] = httpResponse.data;
      shouldHideEditAnswer = false;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: '_updateAnswer', obj: obj);
    });
  }

  /// Soft deletion
  Future<void> deleteAnswer({required int index}) async {
    final token = UserInfoService.to.findToken();
    _retrofitClient.deleteAnswer(token!, answers[index].id!).then((httpResponse) {
      _logger.i(httpResponse);
      answers[index].deleted = true;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'deleteAnswer', obj: obj);
    });
  }

  Future<void> selectAnswer({required int index}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.selectAnswer(token, answers[index].id!).then((httpResponse) {
      _logger.i(httpResponse);
      httpResponse.data.expanded = true;
      answers[index] = httpResponse.data;
      update();
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'selectAnswer', obj: obj);
    });
  }

  // Fetches all but uses only heart
  Future<void> fetchReactionStat() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchReactionStat(token, postId).then((httpResponse) {
      reactionStat = httpResponse.data;
      reactionCount = reactionStat.curious + reactionStat.sad + reactionStat.good + reactionStat.heart;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'fetchReactionStat', obj: obj);
    });
  }

  Future<void> updateReaction({required String type}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.updateReaction(token, postId, type).then((httpResponse) {
      reactionStat = httpResponse.data;
      if (httpResponse.data.emoji != null) {
        EventService.to.logEvent(type: EventLogType.like_post);
      }
      reactionCount = reactionStat.curious + reactionStat.sad + reactionStat.good + reactionStat.heart;
      update();
    }).catchError((Object obj) {
      ErrorLogger().logError(methodName: 'updateReaction', obj: obj);
    });
  }

  void onSummitText({required TextFieldIntent intent, required String text, int? index}) {
    switch (intent) {
      case TextFieldIntent.newAnswer:
        _saveAnswer(text: text);
        break;

      case TextFieldIntent.newReply:
        if (index == null) return;
        final parentId = answers[index].id;
        _saveAnswer(text: text, parentId: parentId);
        break;

      case TextFieldIntent.editAnswerOrReply:
        if (index == null) return;
        _updateAnswer(index: index, text: text);
        break;
    }
  }

  Future<void> updateQuestion({required Post question, String? text}) async {
    final token = UserInfoService.to.findToken();
    question.text = text ?? '';

    await _retrofitClient.postQuestion(token!, question).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'updateQuestion', obj: obj);
    });
  }

  /// Returns true when success
  Future<bool> deleteQuestion({required int id}) async {
    final token = UserInfoService.to.findToken();

    final httpResponse = await _retrofitClient.deleteQuestion(token!, id)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'deleteQuestion', obj: obj);
    });

    _logger.i(httpResponse);
    if (httpResponse.response.statusCode == 200) {
      SharedWidgets.showSnackBar(Strings.success, Strings.questionDeleted);
      return true;
    } else {
      return false;
    }
  }

  void notifyRead({required int questionId}) {
    _retrofitClient.notifyRead(questionId)
        .catchError((Object obj) {
          ErrorLogger().logError(methodName: 'notifyRead', obj: obj);
        });
  }

  // Should save to local first then share
  Future<void> shareQuestion({required Post question}) async {
    final aosParams = AndroidParameters(
        packageName: Constants.bundleId,
        minimumVersion: 40,
        fallbackUrl: Uri.parse(Constants.playStoreUrl));
    const iosParams = IOSParameters(
        bundleId: Constants.bundleId,
        appStoreId: '1611952634',
        minimumVersion: '1.1.5');
    final socialMetaTagParams = SocialMetaTagParameters(
        title: Constants.appTitle,
        description: question.text,
        imageUrl: Uri.parse(question.imageUrls?.first ?? ''));
    const googleAnalyticsParams = GoogleAnalyticsParameters(
      source: "Share Question",
    );

    final dynamicLinkParams = DynamicLinkParameters(
        link: Uri.parse("https://www.makeflint.com/sharequestion?questionid=${question.id}"),
        uriPrefix: Constants.dynamicLinkPrefix,
        androidParameters: aosParams,
        iosParameters: iosParams,
        socialMetaTagParameters: socialMetaTagParams,
        googleAnalyticsParameters: googleAnalyticsParams);

    final dynamicLink = await FirebaseDynamicLinks.instance.buildShortLink(dynamicLinkParams);
    Share.share(dynamicLink.shortUrl.toString());
  }

  // Helpers
  /// Flatten children recursively and set expanded value
  /// the first child defaults to expanded == true
  /// the others default to expanded == false
  List<Answer> _flatten(List<Answer> answers) {
    List<Answer> flattenedItems = [];

    for(final answer in answers) {
      answer.expanded = true;
      if (answer.children != null && answer.children!.isNotEmpty) {
        // Originally sorted latest item first from server
        answer.children!.last.expanded = true;
      }
    }

    void flatten(List<Answer> items) {
      for (final item in items) {
        flattenedItems.add(item);

        if (item.children != null && item.children!.isNotEmpty) {
          item.children!.sort((a, b) => a.createdAt!.compareTo(b.createdAt!));
          flatten(item.children!);
        }
      }
    }

    flatten(answers);
    return flattenedItems;
  }

  int? rootParentId({required Answer item}) {
    if (item.parentId == null) {
      return item.id!;
    } else {
      final parent = answers.firstWhereOrNull((answer) => answer.id == item.parentId);
      if (parent == null) {
        return null;
      } else {
        return rootParentId(item: parent);
      }
    }
  }

  void expandReplies({required Answer item}) {
    final parentId = rootParentId(item: item);
    final items = answers.where((answer) =>
        answer.parentId != null &&
        !answer.expanded! &&
        (rootParentId(item: answer) == parentId));
    for (var item in items) {
      item.expanded = true;
    }
    update();
  }

  void collapseReplies({required Answer item}) {
    final parentId = rootParentId(item: item);
    final items = answers
        .where((answer) =>
            answer.parentId != null &&
            answer.expanded! &&
            (rootParentId(item: answer) == parentId))
        .toList(growable: false);
    for(int i = 0; i < items.length; i++) {
      items[i].expanded = i == 0;
    }
    update();
  }

  int collapsedItemsCount(Answer item) {
    final parentId = rootParentId(item: item);
    final items = answers.where((answer) =>
        answer.parentId != null &&
        !answer.expanded! &&
        (rootParentId(item: answer) == parentId));
    return items.length;
  }

  void updateSelectedAnswerText({int? index}) {
    if (index == null) {
      selectedAnswerText = '';
      return;
    }

    final author = answers[index].randomName;
    final answer = answers[index].text;
    selectedAnswerText = '$author - "$answer"';
  }

  String parentNickname({required int parentId}) {
    final parent = answers.firstWhereOrNull((item) => item.id == parentId);
    return parent?.randomName ?? '';
  }

  int _lastChildIndex({required Answer parent}) {
    if (parent.children == null || parent.children!.isEmpty) {
      return answers.indexWhere((item) => item.id == parent.id);
    } else {
      parent.children!.sort((a, b) => a.createdAt!.compareTo(b.createdAt!));
      return _lastChildIndex(parent: parent.children!.last);
    }
  }
}

class MenuItem {
  final DropDownMenuType type;
  final String title;

  MenuItem({
    required this.type,
    required this.title
  });
}