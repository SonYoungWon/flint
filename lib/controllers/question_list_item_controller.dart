import 'package:flint/services/user_info_service.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';


class QuestionListItemController extends GetxController {
  static QuestionListItemController get to => Get.find();

  final _retrofitClient = RetrofitClient(Dio());
  int answerCount = 0;
  int reactionCount = 0;
  String? myReaction;


  Future<void> fetchAnswerCount({required int postId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final response = await _retrofitClient.fetchAnswerCount(token, postId);
    answerCount = response.data;
    update();
  }

  Future<void> fetchReactionCount({required int postId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;
    final response = await _retrofitClient.fetchReactionStat(token, postId);
    final sum = response.data.curious + response.data.sad + response.data.good + response.data.heart;
    reactionCount = sum;
    myReaction = response.data.emoji;
    update();
  }
}