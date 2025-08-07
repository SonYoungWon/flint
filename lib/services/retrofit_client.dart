import 'package:dio/dio.dart';
import 'package:flint/models/data_model.dart';
import 'package:retrofit/retrofit.dart';

part 'retrofit_client.g.dart';

@RestApi(baseUrl: "https://api.makeflint.com/api")
abstract class RetrofitClient {
  factory RetrofitClient(Dio dio, {String baseUrl}) = _RetrofitClient;

  // User
  @POST("/phone/requestSms")
  @FormUrlEncoded()
  Future<HttpResponse> requestSms(@Field() String phone);

  @POST("/phone/verify")
  @FormUrlEncoded()
  Future<HttpResponse<FlintUser>> verifyCode(
      @Field() String phone, @Field() String code);

  @POST("/user")
  Future<HttpResponse<FlintUser>> updateUserInfo(
      @Header("flintToken") String flintToken, @Body() FlintUser user);

  /// Lookup my info
  @GET("/user")
  Future<HttpResponse<FlintUser>> fetchUserInfo(
      @Header("flintToken") String flintToken);

  /// Lookup another one's info
  @GET("/user/byId")
  Future<HttpResponse<FlintUser>> lookupUserInfo(
      @Header("flintToken") String flintToken, @Query("id") int targetId);

  /// Check to see if I can fetch this user's info without charging
  @GET("/user/hasPermission")
  Future<HttpResponse<bool>> didPaidForProfile(
      @Header("flintToken") String flintToken,
      @Query("id") int targetId,
      @Query("noFree") bool noFree);

  @GET("/user/premiumOpen")
  Future<HttpResponse> notifyPremiumOpen(
      @Header("flintToken") String flintToken, @Query("id") int targetId);

  @GET("/userTag/list")
  Future<HttpResponse<List<Tag>>> fetchAvailableTags(
      @Header("flintToken") String flintToken);

  @DELETE("/user")
  Future<HttpResponse> deleteAccount(@Header("flintToken") String flintToken);

  // Post
  @POST("/upload")
  Future<HttpResponse> fetchS3Signature(
      @Header("flintToken") String flintToken, @Body() UploadMedia mediaInfo);

  @GET("/post")
  Future<HttpResponse<Post>> fetchQuestion(
      @Header("flintToken") String flintToken, @Query("id") int id);

  @POST("/post")
  Future<HttpResponse<Post>> postQuestion(
      @Header("flintToken") String flintToken, @Body() Post post);

  @DELETE("/post")
  Future<HttpResponse> deleteQuestion(
      @Header("flintToken") String flintToken, @Query("id") int id);

  @GET("/post/list")
  Future<HttpResponse<PostList>> fetchAllQuestions(
      @Header("flintToken") String flintToken,
      @Query("tags") List<String> tags,
      @Query("page") int page,
      @Query("size") int size,
      @Query("orderBy") String orderBy);

  @GET("/emoji/post")
  Future<HttpResponse<ReactionStat>> fetchReactionStat(
      @Header("flintToken") String flintToken, @Query("postId") int postId);

  @POST("/emoji/post")
  Future<HttpResponse<ReactionStat>> updateReaction(
      @Header("flintToken") String flintToken,
      @Query("postId") int postId,
      @Query("type") String type);

  @GET("/reply/count")
  Future<HttpResponse<int>> fetchAnswerCount(
      @Header("flintToken") String flintToken, @Query("postId") int postId);

  @GET("/reply/list/page")
  Future<HttpResponse<AnswerList>> fetchAnswers(
      @Header("flintToken") String flintToken,
      @Query("postId") int postId,
      @Query("page") int page,
      @Query("size") int size);

  @POST("/reply")
  Future<HttpResponse<Answer>> saveAnswer(
      @Header("flintToken") String flintToken, @Body() Answer reply);

  @DELETE("/reply/soft")
  Future<HttpResponse> deleteAnswer(
      @Header("flintToken") String flintToken, @Query("id") int answerId);

  @POST("/reply/select")
  Future<HttpResponse<Answer>> selectAnswer(
      @Header("flintToken") String flintToken, @Query("replyId") int answerId);

  @GET("/emoji/users")
  Future<HttpResponse<ReactionUserList>> fetchReactionUserList(
      @Query("postId") int postId,
      @Query("page") int page,
      @Query("size") int size);

  /// Notify server that current user has read this question
  /// so that server can keep read count
  @POST("/post/view")
  Future<HttpResponse> notifyRead(@Query("id") int questionId);

  @GET("/post/poll")
  Future<HttpResponse<Post>> vote(@Header("flintToken") String flintToken,
      @Query("id") int postId, @Query("optionIndex") int page);

  // Ban & report
  @POST("/userBanUser")
  Future<HttpResponse<bool>> banUser(
      @Header("flintToken") String flintToken, @Query("targetId") int userId);

  @GET("/userBanUser")
  Future<HttpResponse<bool>> fetchBanStatus(
      @Header("flintToken") String flintToken, @Query("targetId") int userId);

  @GET("/userBanUser/list")
  Future<HttpResponse<UserList>> fetchBanList(
      @Header("flintToken") String flintToken,
      @Query("page") int page,
      @Query("size") int size);

  @GET("/reportReason/list")
  Future<HttpResponse<List<String>>> fetchReportReasons();

  @POST("/userReport/user")
  Future<HttpResponse> reportUser(@Header("flintToken") String flintToken,
      @Query("targetId") int id, @Query("reason") String reason);

  @POST("/userReport/post")
  Future<HttpResponse> reportQuestion(@Header("flintToken") String flintToken,
      @Query("targetId") int id, @Query("reason") String reason);

  /// Report answer and reply
  @POST("/userReport/reply")
  Future<HttpResponse> reportReply(@Header("flintToken") String flintToken,
      @Query("targetId") int id, @Query("reason") String reason);

  // Find
  @GET("/banner/list")
  Future<HttpResponse<List<FindPageBanner>>> fetchBanners();

  @GET("/pickedUser/list")
  Future<HttpResponse<List<FlintUser>>> fetchHotPicks(
      @Header("flintToken") String flintToken);

  @GET("/pickedUser/list/more/advanced")
  Future<HttpResponse<List<FlintUser>>> fetchMoreHotPicks(
      @Header("flintToken") String flintToken, @Query("count") int count);

  @GET("/pickedUser/list/past")
  Future<HttpResponse<PastHotPicksList>> fetchPastHotPicks(
      @Header("flintToken") String flintToken,
      @Query("page") int page,
      @Query("size") int size);

  @GET("/user/list/active/default")
  Future<HttpResponse<List<RecommendedUser>>> fetchDefaultActiveUsers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/active/more")
  Future<HttpResponse<List<RecommendedUser>>> fetchMoreActiveUsers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/active/past")
  Future<HttpResponse<RecommendedUserList>> fetchPastActiveUsers(
      @Header("flintToken") String flintToken,
      @Query("type") String type,
      @Query("page") int page,
      @Query("size") int size);

  @GET("/user/list/authorized/default")
  Future<HttpResponse<List<RecommendedUser>>> fetchDefaultAuthorizedUsers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/authorized/more")
  Future<HttpResponse<List<RecommendedUser>>> fetchMoreAuthorizedUsers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/authorized/past")
  Future<HttpResponse<RecommendedUserList>> fetchPastAuthorizedUsers(
      @Header("flintToken") String flintToken,
      @Query("type") String type,
      @Query("page") int page,
      @Query("size") int size);

  @GET("/user/list/nearby/default")
  Future<HttpResponse<List<RecommendedUser>>> fetchDefaultNearbyUsers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/nearby/more")
  Future<HttpResponse<List<RecommendedUser>>> fetchMoreNearbyUsers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/nearby/past")
  Future<HttpResponse<RecommendedUserList>> fetchPastNearbyUsers(
      @Header("flintToken") String flintToken,
      @Query("type") String type,
      @Query("page") int page,
      @Query("size") int size);

  @GET("/user/list/tagMatching/default")
  Future<HttpResponse<List<RecommendedUser>>> fetchDefaultTagMatchingUsers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/tagMatching/more")
  Future<HttpResponse<List<RecommendedUser>>> fetchMoreTagMatchingUsers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/tagMatching/past")
  Future<HttpResponse<RecommendedUserList>> fetchPastTagMatchingUsers(
      @Header("flintToken") String flintToken,
      @Query("type") String type,
      @Query("page") int page,
      @Query("size") int size);

  @GET("/user/list/newMember/default")
  Future<HttpResponse<List<RecommendedUser>>> fetchDefaultNewMembers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/newMember/more")
  Future<HttpResponse<List<RecommendedUser>>> fetchMoreNewMembers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/newMember/past")
  Future<HttpResponse<RecommendedUserList>> fetchPastNewMembers(
      @Header("flintToken") String flintToken,
      @Query("type") String type,
      @Query("page") int page,
      @Query("size") int size);

  @GET("/user/list/hotMember/default")
  Future<HttpResponse<List<RecommendedUser>>> fetchDefaultHotMembers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/hotMember/more")
  Future<HttpResponse<List<RecommendedUser>>> fetchMoreHotMembers(
      @Header("flintToken") String flintToken, @Query("type") String type);

  @GET("/user/list/hotMember/past")
  Future<HttpResponse<RecommendedUserList>> fetchPastHotMembers(
      @Header("flintToken") String flintToken,
      @Query("type") String type,
      @Query("page") int page,
      @Query("size") int size);

  @GET("/user/freeHotpicksOpen")
  Future<HttpResponse> notifyFreeHotPicksOpen(
      @Header("flintToken") String flintToken, @Query("id") int targetId);

  // Community
  @GET("/recommend/list")
  Future<HttpResponse<List<Recommend>>> fetchTagItems(
      @Header("flintToken") String flintToken);

  @GET("/recommend/post/page")
  Future<HttpResponse<PostList>> fetchQuestionsByTag(
      @Header("flintToken") String flintToken,
      @Query("recommendId") int recommendId,
      @Query("page") int page,
      @Query("size") int size,
      @Query("orderBy") String orderBy);

  @GET("/recommend/new")
  Future<HttpResponse<bool>> hasNewQuestion(
      @Header("flintToken") String flintToken,
      @Query("recommendId") int recommendId);

  // MyPage
  @GET("/my/post/list")
  Future<HttpResponse<PostList>> fetchMyQuestions(@Query("page") int page,
      @Query("size") int size, @Query("userId") int userId);

  @GET("/my/post/list/replied")
  Future<HttpResponse<PostList>> fetchAnsweredQuestions(
      @Header("flintToken") String flintToken,
      @Query("page") int page,
      @Query("size") int size,
      @Query("userId") int userId);

  @GET("/my/post/count")
  Future<HttpResponse<int>> fetchMyQuestionCount(@Query("userId") int userId);

  @GET("/my/post/count/replied")
  Future<HttpResponse<int>> fetchAnsweredQuestionCount(
      @Query("userId") int userId);

  // Like
  @GET("/userLikesUser/count/received")
  Future<HttpResponse<int>> fetchLikeCount(
      @Header("flintToken") String flintToken);

  @POST("/userLikesUser")
  Future<HttpResponse<Like>> sendLike(
      @Header("flintToken") String flintToken,
      @Query("targetId") int userId,
      @Query("premium") bool isPremium,
      @Query("message") String? message);

  @POST("/userLikesUser/accept")
  Future<HttpResponse<Like>> acceptLike(
      @Header("flintToken") String flintToken, @Query("id") int likeId);

  @DELETE("/userLikesUser")
  Future<HttpResponse> rejectLike(
      @Header("flintToken") String flintToken, @Query("id") int likeId);

  @GET("/userLikesUser/list")
  Future<HttpResponse<LikeList>> fetchLikeListReceived(
      @Header("flintToken") String flintToken,
      @Query("page") int page,
      @Query("size") int size);

  @POST("/userLikesUser/sentList")
  Future<HttpResponse<LikeList>> fetchLikeListSent(
      @Header("flintToken") String flintToken,
      @Query("page") int page,
      @Query("size") int size);

  @DELETE("/userLikesUser/sentList")
  Future<HttpResponse> deleteLikeSent(
      @Header("flintToken") String flintToken, @Query("id") int likeId);

  @GET("/userLikesUser/new")
  Future<HttpResponse<bool>> hasNewLike(
      @Header("flintToken") String flintToken);

  @GET("/userLikesUser/count/sent")
  Future<HttpResponse<int>> fetchLikeCountSent(
      @Header("flintToken") String flintToken);

  @GET("/userLikesUser/count/received")
  Future<HttpResponse<int>> fetchLikeCountReceived(
      @Header("flintToken") String flintToken);

  // Profile Lookup - People who have seen my profile
  @GET("/userLikesUser/profile/new")
  Future<HttpResponse<bool>> hasNewProfileLookup(
      @Header("flintToken") String flintToken);

  @GET("/userLikesUser/count/profile")
  Future<HttpResponse<int>> fetchProfileLookupCount(
      @Header("flintToken") String flintToken);

  @GET("/userLikesUser/profile/list")
  Future<HttpResponse<ProfileLookupList>> fetchProfileLookupList(
      @Header("flintToken") String flintToken,
      @Query("page") int page,
      @Query("size") int size);

  @DELETE("/userLikesUser/profile/list")
  Future<HttpResponse> deleteProfileLookup(
      @Header("flintToken") String flintToken, @Query("userId") int userId);

  // Profile open request
  @POST("/profileOpenRequest/request")
  Future<HttpResponse> requestProfileOpen(
      @Header("flintToken") String flintToken,
      @Query("targetId") int targetUserId,
      @Query("postId") int postId,
      @Query("randomName") String randomName);

  @GET("/profileOpenRequest/list")
  Future<HttpResponse<ProfileOpenRequests>> fetchProfileOpenRequestsSent(
      @Header("flintToken") String flintToken,
      @Query("page") int page,
      @Query("size") int size);

  @GET("/profileOpenRequest/list/received")
  Future<HttpResponse<ProfileOpenRequests>> fetchProfileOpenRequestsReceived(
      @Header("flintToken") String flintToken,
      @Query("page") int page,
      @Query("size") int size);

  @POST("/profileOpenRequest/accept")
  Future<HttpResponse<ProfileOpenRequest>> acceptProfileOpenRequest(
      @Header("flintToken") String flintToken,
      @Query("requestId") int requestId);

  @DELETE("/profileOpenRequest")
  Future<HttpResponse> deleteProfileOpenRequest(
      @Header("flintToken") String flintToken, @Query("id") int requestId);

  @GET("/profileOpenRequest/list/request/count")
  Future<HttpResponse<int>> fetchProfileOpenRequestCountSent(
      @Header("flintToken") String flintToken);

  @GET("/profileOpenRequest/list/received/count")
  Future<HttpResponse<int>> fetchProfileOpenRequestCountReceived(
      @Header("flintToken") String flintToken);

  @GET("/profileOpenRequest/received/new")
  Future<HttpResponse<bool>> hasNewProfileOpenRequest(
      @Header("flintToken") String flintToken);

  // Notification
  @GET("/alarm/new")
  Future<HttpResponse<bool>> hasNewNotification(
      @Header("flintToken") String flintToken);

  @GET("/alarm/list")
  Future<HttpResponse<NotiList>> fetchNotifications(
      @Header("flintToken") String flintToken,
      @Query("page") int page,
      @Query("size") int size);

  @DELETE("/alarm")
  Future<HttpResponse> deleteNotification(
      @Header("flintToken") String flintToken, @Query("id") int notificationId);

  // Notice
  @GET("/notice/list")
  Future<HttpResponse<NoticeList>> fetchNoticeList(
      @Header("flintToken") String flintToken,
      @Query("keyword") String? keyword,
      @Query("page") int page,
      @Query("size") int size);

  /// This API updates read count
  @GET("/notice")
  Future<HttpResponse<Notice>> readNotice(@Query("id") int noticeId);

  @POST("/emoji/notice")
  Future<HttpResponse> likeNotice(
      @Header("flintToken") String flintToken, @Query("noticeId") int noticeId);

  // Certify
  @GET("/flintAuthorize")
  Future<HttpResponse<List<CertItem>>> fetchCertItems(
      @Query("userId") int userId);

  @POST("/authorizeRequest/authorize")
  Future<HttpResponse> requestCert(
      @Header("flintToken") String flintToken,
      @Query("authorizeId") int certId,
      @Query("filePath") String filePath,
      @Query("description") String? description);

  @DELETE("/authorizeRequest/authorize")
  Future<HttpResponse> deleteCertRecord(@Header("flintToken") String flintToken,
      @Query("authorizeId") int certId);

  // IAP
  @GET("/stoneProduct/list")
  Future<HttpResponse<List<Product>>> fetchProducts(
      @Header("flintToken") String flintToken);

  @POST("/stoneProduct/purchase/v2")
  Future<HttpResponse<int>> verifyPurchase(
      @Header("flintToken") String flintToken,
      @Query("id") String productId,
      @Query("couponId") int? couponId,
      @Body() String purchaseToken);

  @POST("/user/profileCharge")
  Future<HttpResponse> consumeStoneForProfile(
      @Header("flintToken") String flintToken, @Query("id") int userId);

  /// Same as profileCharge but consumes more stone
  @POST("/user/assortedProfileCharge")
  Future<HttpResponse> consumeStoneForAssortedProfile(
      @Header("flintToken") String flintToken, @Query("id") int userId);

  @GET("/stoneLog/list")
  Future<HttpResponse<StoneLogList>> fetchStoneLog(
      @Header("flintToken") String flintToken,
      @Query("page") int page,
      @Query("size") int size);

  // Chat
  @POST("/userLikesUser/matchingList")
  Future<HttpResponse<List<Like>>> fetchMatchingList(
      @Header("flintToken") String flintToken);

  @DELETE("/userLikesUser/delete")
  Future<HttpResponse> deleteMatchingItem(
      @Header("flintToken") String flintToken, @Query("id") int likeId);

  @GET("/user/chat/token")
  Future<HttpResponse<String>> getStreamToken(
      @Header("flintToken") String flintToken);

  @POST("/userLikesUser/openChat")
  Future<HttpResponse<String>> openChannel(
      @Header("flintToken") String flintToken,
      @Query("targetUserId") int targetUserId);

  @POST("/chatReport")
  Future<HttpResponse> reportChat(
      @Header("flintToken") String flintToken,
      @Query("type") String type,
      @Query("reportee") int reporteeId,
      @Query("imageUrl") String imageUrl);

  // Message
  @DELETE("/userNote")
  Future<HttpResponse> deleteMessageItem(
      @Header("flintToken") String flintToken, @Query("id") int id);

  @POST("/userNote/count")
  Future<HttpResponse<List<Like>>> fetchMessageList(
      @Header("flintToken") String flintToken);

  @GET("/userNote/list")
  Future<HttpResponse<UserNote>> getNoteList(
      @Header("flintToken") String flintToken,
      @Query("fromUser") int fromUser,
      @Query('page') int? page,
      @Query('size') int? size);

  @GET("/userNote/list/user")
  Future<HttpResponse<UserNoteList>> getNoteListUser(
      @Header("flintToken") String flintToken,
      @Query('page') int page,
      @Query('size') int size);

  @POST("/userNote/count")
  Future<HttpResponse<int>> fetchNoteCount(
      @Header("flintToken") String flintToken);

  @POST("/userNote/read")
  Future<HttpResponse<void>> fetchNoteRead(
      @Header("flintToken") String flintToken,
      @Query('oppositeUserId') int oppositeUserId);

  @POST("/userNote/send")
  Future<HttpResponse<void>> fetchNoteSend(
      @Header("flintToken") String flintToken,
      @Query('text') String text,
      @Query('userId') int userId);

  // Free Stone
  @POST("/stoneLog/dailyStone")
  Future<HttpResponse> claimDailyStone(@Header("flintToken") String flintToken);

  @GET("/stoneLog/recommend/code")
  Future<HttpResponse<String>> generateInviteCode(
      @Header("flintToken") String flintToken);

  @POST("/stoneLog/recommend/code")
  Future<HttpResponse> redeemInviteCode(
      @Header("flintToken") String flintToken, @Query("code") String code);

  // Contents & RandomChat
  /// Talk page state
  @POST("/randomChat/v2/state")
  Future<HttpResponse<ChatState>> chatState(
      @Header("flintToken") String flintToken);

  @POST("/randomChat/v2/resetState")
  Future<HttpResponse<ChatState?>> resetChatState(
      @Header("flintToken") String flintToken);

  @POST("/randomChat/v2/enqueue")
  Future<HttpResponse<ChatState?>> tryMatch(
      @Header("flintToken") String flintToken);

  @POST("/randomChat/v2/enqueue/express")
  Future<HttpResponse<ChatState?>> tryExpressMatch(
      @Header("flintToken") String flintToken);

  @POST("/randomChat/v2/dequeue")
  Future<HttpResponse<ChatState?>> cancelWaiting(
      @Header("flintToken") String flintToken);

  @POST("/randomChat/v2/out")
  Future<HttpResponse> onOutChannel(@Header("flintToken") String flintToken);

  @POST("/randomChat/v2/enter")
  Future<HttpResponse<ChatState?>> onEnterChannel(
      @Header("flintToken") String flintToken);

  @POST("/randomChat/v2/profileExchangeRequest")
  Future<HttpResponse<ChatState?>> requestProfileExchange(
      @Header("flintToken") String flintToken,
      @Query("channelId") String channelId);

  @POST("/randomChat/v2/profileExchangeRequestAnswer")
  Future<HttpResponse<ChatState?>> replyToProfileExchangeRequest(
      @Header("flintToken") String flintToken,
      @Query("channelId") String channelId,
      @Query("answer") String answer);

  @POST("/randomChat/v2/openChatRequest")
  Future<HttpResponse<ChatState?>> requestOpenChat(
      @Header("flintToken") String flintToken,
      @Query("channelId") String channelId);

  @POST("/randomChat/v2/openChatAnswer")
  Future<HttpResponse<ChatState?>> replyToOpenChatRequest(
      @Header("flintToken") String flintToken,
      @Query("channelId") String channelId,
      @Query("answer") String answer);

  @POST("/randomChat/v2/extend_time")
  Future<HttpResponse<int>> extendTime(@Header("flintToken") String flintToken);

  @GET("/randomChat/v2/time")
  Future<HttpResponse<int>> timeLeft(@Header("flintToken") String flintToken);

  @GET("/user/list/profile")
  Future<HttpResponse<List<String>>> randomProfileImages(
      @Header("flintToken") String flintToken, @Query("count") int count);

  // Profile Mission
  @GET("/profileMission/missionState")
  Future<HttpResponse<MissionState>> missionState(
      @Header("flintToken") String flintToken);

  @GET("/profileMission/claimStone")
  Future<HttpResponse<int>> claimStone(@Header("flintToken") String flintToken,
      @Query("type") String missionType);
}
