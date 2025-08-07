import 'package:json_annotation/json_annotation.dart';

part 'data_model.g.dart';

@JsonSerializable()
class CallingCode {
  String callingCode;
  String name;

  CallingCode({required this.callingCode, required this.name});

  factory CallingCode.fromJson(Map<String, dynamic> json) =>
      _$CallingCodeFromJson(json);
}

// TODO: change color to required
@JsonSerializable()
class Tag {
  int id;
  bool anonymous;
  int tagOrder;
  String name;
  String? color;
  String? image;

  Tag({
    required this.id,
    required this.anonymous,
    required this.tagOrder,
    required this.name,
    this.image,
    this.color,
  });

  factory Tag.fromJson(Map<String, dynamic> json) => _$TagFromJson(json);
  Map<String, dynamic> toJson() => _$TagToJson(this);
}

@JsonSerializable()
class ProfileImage {
  int order;
  bool represent = false;
  String src;
  String? imageUrl;

  ProfileImage(
      {required this.order,
      required this.represent,
      required this.src,
      this.imageUrl});

  factory ProfileImage.fromJson(Map<String, dynamic> json) =>
      _$ProfileImageFromJson(json);
  Map<String, dynamic> toJson() => _$ProfileImageToJson(this);
}

@JsonSerializable()
class FlintUser {
  int? id;
  int? createdAt;
  int? lastAccessAt;
  bool banned;
  bool admin;
  String? birthDate;
  String? gender;
  String? preferGender;
  String? phone;
  String? nickname;
  String? introduction;
  int? height;
  String? education;
  String? region;
  String? bloodType;

  /// Profile rejection reason. Null if there's no issue
  String? profileMakeUp;
  int stone;
  bool? chatAgree; // push
  bool? interactionAgree; // push
  bool? marketingAgree; // push
  bool? avoidContacts;
  List<Tag> tags;
  List<ProfileImage> profileImageList;
  String? fcmToken;
  String? x; // Location
  String? y; // Location
  String? platform;

  FlintUser({
    this.id,
    this.createdAt,
    this.lastAccessAt,
    required this.banned,
    required this.admin,
    this.birthDate,
    this.gender,
    this.preferGender,
    this.phone,
    this.nickname,
    this.introduction,
    this.profileMakeUp,
    required this.stone,
    this.chatAgree,
    this.interactionAgree,
    this.marketingAgree,
    this.avoidContacts,
    required this.tags,
    required this.profileImageList,
    this.fcmToken,
    this.x,
    this.y,
    this.platform,
  });

  factory FlintUser.fromJson(Map<String, dynamic> json) =>
      _$FlintUserFromJson(json);
  Map<String, dynamic> toJson() => _$FlintUserToJson(this);
}

@JsonSerializable()
class SearchResult {
  List<FlintUser> content;

  SearchResult({
    required this.content,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) =>
      _$SearchResultFromJson(json);
}

@JsonSerializable()
class UploadMedia {
  String contentType;
  String ext;
  int size;

  UploadMedia(
      {required this.contentType, required this.ext, required this.size});

  factory UploadMedia.fromJson(Map<String, dynamic> json) =>
      _$UploadMediaFromJson(json);
  Map<String, dynamic> toJson() => _$UploadMediaToJson(this);
}

@JsonSerializable()
class ProfileLookup {
  bool hasPermission;
  FlintUser user;
  int createdAt;

  ProfileLookup({
    required this.hasPermission,
    required this.user,
    required this.createdAt,
  });

  factory ProfileLookup.fromJson(Map<String, dynamic> json) =>
      _$ProfileLookupFromJson(json);
}

@JsonSerializable()
class ProfileLookupList {
  List<ProfileLookup> content;

  ProfileLookupList({
    required this.content,
  });

  factory ProfileLookupList.fromJson(Map<String, dynamic> json) =>
      _$ProfileLookupListFromJson(json);
}

@JsonSerializable()
class PollOption {
  /// id is not set on serverside
  /// To give a ValueKey when posting a question
  int? id;
  int count;
  bool hasMe;
  List<int> userIdList;
  String? title;

  PollOption({
    this.id,
    required this.count,
    required this.hasMe,
    required this.userIdList,
    this.title,
  });

  factory PollOption.fromJson(Map<String, dynamic> json) =>
      _$PollOptionFromJson(json);
  Map<String, dynamic> toJson() => _$PollOptionToJson(this);
}

@JsonSerializable()
class Poll {
  bool allowMulti;
  int count;
  List<PollOption> options;

  Poll({
    required this.allowMulti,
    required this.count,
    required this.options,
  });

  factory Poll.fromJson(Map<String, dynamic> json) => _$PollFromJson(json);
  Map<String, dynamic> toJson() => _$PollToJson(this);
}

@JsonSerializable()
class Post {
  int? id;
  int? createdAt;
  String? title;
  String text;
  FlintUser writer;
  List<Tag>? tags;

  /// Set signature key here when upload
  List<String>? images;

  /// Use this urls to display image
  List<String>? imageUrls;
  String? randomName;
  Poll? poll;
  bool hot;
  bool deleted;

  Post({
    this.id,
    this.createdAt,
    this.tags,
    this.images,
    this.imageUrls,
    this.title,
    required this.text,
    required this.writer,
    this.randomName,
    this.poll,
    required this.hot,
    required this.deleted,
  });

  factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);
  Map<String, dynamic> toJson() => _$PostToJson(this);
}

@JsonSerializable()
class PostList {
  List<Post> content;

  PostList({
    required this.content,
  });

  factory PostList.fromJson(Map<String, dynamic> json) =>
      _$PostListFromJson(json);
}

@JsonSerializable()
class ReactionStat {
  /// User's choice of reaction
  String? emoji;
  int heart;
  int good;
  int sad;
  int curious;

  ReactionStat({
    this.emoji,
    required this.heart,
    required this.good,
    required this.sad,
    required this.curious,
  });

  factory ReactionStat.fromJson(Map<String, dynamic> json) =>
      _$ReactionStatFromJson(json);
}

@JsonSerializable()
class ReactionUser {
  String emoji;
  FlintUser user;
  String? randomName;

  ReactionUser({required this.emoji, required this.user, this.randomName});

  factory ReactionUser.fromJson(Map<String, dynamic> json) =>
      _$ReactionUserFromJson(json);
}

@JsonSerializable()
class ReactionUserList {
  List<ReactionUser> content;

  ReactionUserList({
    required this.content,
  });

  factory ReactionUserList.fromJson(Map<String, dynamic> json) =>
      _$ReactionUserListFromJson(json);
}

@JsonSerializable()
class Answer {
  int? id;
  int? parentId;
  int? postId;
  int? createdAt;
  FlintUser writer;
  List<Answer>? children;
  bool? selected;
  String? text;
  @JsonKey(defaultValue: true)
  bool? public;

  /// true when public == false and current user has no right to view this answer
  @JsonKey(defaultValue: false)
  bool? hidden;
  String? randomName;

  /// Client only property
  /// true means it's shown
  /// false means it's completely hidden - different from 'hidden' property
  /// Children from index 1 default to false
  @JsonKey(defaultValue: false)
  bool? expanded;
  bool deleted;

  Answer(
      {this.id,
      this.parentId,
      this.postId,
      this.createdAt,
      required this.writer,
      this.children,
      this.selected,
      this.text,
      this.public,
      this.hidden,
      this.randomName,
      this.expanded,
      required this.deleted});

  factory Answer.fromJson(Map<String, dynamic> json) => _$AnswerFromJson(json);
  Map<String, dynamic> toJson() => _$AnswerToJson(this);
}

@JsonSerializable()
class AnswerList {
  List<Answer> content;

  AnswerList({
    required this.content,
  });

  factory AnswerList.fromJson(Map<String, dynamic> json) =>
      _$AnswerListFromJson(json);
}

@JsonSerializable()
class FindPageBanner {
  int id;
  int listOrder;
  int createdAt;
  String intent;
  String image;
  String minVersion;
  String? url;

  FindPageBanner({
    required this.id,
    required this.listOrder,
    required this.createdAt,
    required this.intent,
    required this.image,
    required this.minVersion,
    this.url,
  });

  factory FindPageBanner.fromJson(Map<String, dynamic> json) =>
      _$FindPageBannerFromJson(json);
}

/// Community Item
@JsonSerializable()
class Recommend {
  int id;
  int listOrder;
  String image;
  bool anonymous;
  Tag tag;
  @JsonKey(defaultValue: false)
  bool? hasNew;

  Recommend({
    required this.id,
    required this.listOrder,
    required this.image,
    required this.anonymous,
    required this.tag,
    this.hasNew,
  });

  factory Recommend.fromJson(Map<String, dynamic> json) =>
      _$RecommendFromJson(json);
}

@JsonSerializable()
class Like {
  int id;
  int createdAt;
  bool accept;
  bool premium;
  int? acceptedAt;
  FlintUser? user;
  String? message;

  Like({
    required this.id,
    required this.createdAt,
    required this.accept,
    required this.premium,
    this.acceptedAt,
    this.user,
    this.message,
  });

  factory Like.fromJson(Map<String, dynamic> json) => _$LikeFromJson(json);
}

@JsonSerializable()
class LikeList {
  List<Like> content;

  LikeList({
    required this.content,
  });

  factory LikeList.fromJson(Map<String, dynamic> json) =>
      _$LikeListFromJson(json);
}

/// The name Notification is taken
/// MyPage alarm list
@JsonSerializable()
class Noti {
  int id;
  int createdAt;
  FlintUser? sender;
  bool anonymous;
  String? title;
  Map? data;
  bool? showElapsedTime;

  /// To draw section header, sets afterward on client side
  bool? hasHeader;

  /// To draw section header, sets afterward on client side
  String? headerType;

  /// To draw section header, sets afterward on client side
  String? randomName;

  Noti(
      {required this.id,
      required this.createdAt,
      this.sender,
      required this.anonymous,
      this.showElapsedTime,
      this.title,
      this.data,
      this.randomName});

  factory Noti.fromJson(Map<String, dynamic> json) => _$NotiFromJson(json);
}

@JsonSerializable()
class NotiList {
  List<Noti> content;

  NotiList({
    required this.content,
  });

  factory NotiList.fromJson(Map<String, dynamic> json) =>
      _$NotiListFromJson(json);
}

@JsonSerializable()
class Notice {
  int id;
  int createdAt;
  String type;
  String? title;
  String? content;
  String? imageUrl;
  int readCount;
  int likeCount;
  bool liked;
  bool popup;

  /// Should show when on app opening?
  bool revivalPopup;

  Notice(
      {required this.id,
      required this.createdAt,
      required this.type,
      this.title,
      this.content,
      this.imageUrl,
      required this.readCount,
      required this.likeCount,
      required this.liked,
      required this.popup,
      required this.revivalPopup});

  factory Notice.fromJson(Map<String, dynamic> json) => _$NoticeFromJson(json);
}

@JsonSerializable()
class NoticeList {
  List<Notice> content;

  NoticeList({
    required this.content,
  });

  factory NoticeList.fromJson(Map<String, dynamic> json) =>
      _$NoticeListFromJson(json);
}

@JsonSerializable()
class UserList {
  List<FlintUser> content;

  UserList({
    required this.content,
  });

  factory UserList.fromJson(Map<String, dynamic> json) =>
      _$UserListFromJson(json);
}

@JsonSerializable()
class CertItem {
  int id;
  int listOrder;
  String? intent;
  String? icon;
  String status;
  String? title;
  String minVersion;

  /// Required document
  String? document;

  /// Rejection reason
  String? reason;

  /// Certified title
  String? data;
  String? description;

  CertItem(
      {required this.id,
      required this.listOrder,
      this.intent,
      this.icon,
      required this.status,
      this.title,
      required this.minVersion,
      this.document,
      this.reason,
      this.data,
      this.description});

  factory CertItem.fromJson(Map<String, dynamic> json) =>
      _$CertItemFromJson(json);
}

@JsonSerializable()
class Product {
  String id;
  int listOrder;
  int price;

  /// Price in $
  bool event;
  bool basePrice;
  @JsonKey(defaultValue: false)
  bool bestSeller;
  int? expiredAt;

  /// For event product

  Product({
    required this.id,
    required this.listOrder,
    required this.price,
    required this.event,
    required this.basePrice,
    required this.bestSeller,
    this.expiredAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
}

@JsonSerializable()
class StoneLog {
  int id;
  String? title;
  int amount;
  int createdAt;

  StoneLog({
    required this.id,
    this.title,
    required this.amount,
    required this.createdAt,
  });

  factory StoneLog.fromJson(Map<String, dynamic> json) =>
      _$StoneLogFromJson(json);
}

@JsonSerializable()
class StoneLogList {
  List<StoneLog> content;

  StoneLogList({required this.content});

  factory StoneLogList.fromJson(Map<String, dynamic> json) =>
      _$StoneLogListFromJson(json);
}

@JsonSerializable()
class ProfileOpenRequest {
  int id;
  FlintUser? sender;
  FlintUser? receiver;
  String? randomName;
  int? postId;
  bool accept;
  int createdAt;
  int? acceptedAt;

  ProfileOpenRequest({
    required this.id,
    this.sender,
    this.receiver,
    this.randomName,
    this.postId,
    required this.accept,
    required this.createdAt,
    this.acceptedAt,
  });

  factory ProfileOpenRequest.fromJson(Map<String, dynamic> json) =>
      _$ProfileOpenRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ProfileOpenRequestToJson(this);
}

@JsonSerializable()
class ProfileOpenRequests {
  List<ProfileOpenRequest> content;

  ProfileOpenRequests({
    required this.content,
  });

  factory ProfileOpenRequests.fromJson(Map<String, dynamic> json) =>
      _$ProfileOpenRequestsFromJson(json);
}

/// Not only for hotpics, but also for nearby, online, certified members
@JsonSerializable()
class PastHotPicks {
  int? expiredAt;
  FlintUser user;

  PastHotPicks({
    this.expiredAt,
    required this.user,
  });

  factory PastHotPicks.fromJson(Map<String, dynamic> json) =>
      _$PastHotPicksFromJson(json);
}

@JsonSerializable()
class PastHotPicksList {
  List<PastHotPicks> content;

  PastHotPicksList({required this.content});

  factory PastHotPicksList.fromJson(Map<String, dynamic> json) =>
      _$PastHotPicksListFromJson(json);
}

/// active, nearby, certified users on Find tab
/// UserAndExpiredAndPermission at serverside
@JsonSerializable()
class RecommendedUser {
  int? expiredAt;
  double? distance;
  Tag? matchTag;
  bool permission;
  FlintUser user;

  RecommendedUser({
    this.expiredAt,
    this.distance,
    this.matchTag,
    required this.permission,
    required this.user,
  });

  factory RecommendedUser.fromJson(Map<String, dynamic> json) =>
      _$RecommendedUserFromJson(json);
}

@JsonSerializable()
class RecommendedUserList {
  List<RecommendedUser> content;

  RecommendedUserList({required this.content});

  factory RecommendedUserList.fromJson(Map<String, dynamic> json) =>
      _$RecommendedUserListFromJson(json);
}

@JsonSerializable()
class ChatState {
  // standby state
  String? standbyState;
  int? enqueuedAt;
  int? unmatchAt;
  String? channelId;
  FlintUser? user;
  String? randomName;

  // chat room state
  int? expireAt;
  String? profileOpenState;
  String? chatOpenState;

  ChatState({
    this.standbyState,
    this.enqueuedAt,
    this.unmatchAt,
    this.channelId,
    this.user,
    this.randomName,
    this.expireAt,
    this.profileOpenState,
    this.chatOpenState,
  });

  @override
  String toString() {
    return '{standbyState: $standbyState | profileOpenState: $profileOpenState | chatOpenState : $chatOpenState | expireAt : $expireAt}';
  }

  factory ChatState.fromJson(Map<String, dynamic> json) =>
      _$ChatStateFromJson(json);
}

@JsonSerializable()
class MissionState {
  // NONE, CLEARED, RECEIVED
  String photoState;
  String introductionState;
  String certState;
  String clearAllState;

  MissionState({
    required this.photoState,
    required this.introductionState,
    required this.certState,
    required this.clearAllState,
  });

  @override
  String toString() {
    return '{photoState: $photoState | introductionState: $introductionState | certState : $certState | clearAllState : $clearAllState}';
  }

  factory MissionState.fromJson(Map<String, dynamic> json) =>
      _$MissionStateFromJson(json);
}

@JsonSerializable()
class Feedback {
  int? requestedAt;
  int? completedAt;
  String? content;

  Feedback({
    this.requestedAt,
    this.completedAt,
    this.content,
  });

  factory Feedback.fromJson(Map<String, dynamic> json) =>
      _$FeedbackFromJson(json);
}

@JsonSerializable()
class UserNote {
  List<UserNoteContent>? content;
  bool? empty;
  bool? first;
  bool? last;
  int? number;
  int? numberOfElements;
  Pageable? pageable;
  int? size;
  Sort? sort;
  int? totalElements;
  int? totalPages;

  UserNote({
    this.content,
    this.empty,
    this.first,
    this.last,
    this.number,
    this.numberOfElements,
    this.pageable,
    this.size,
    this.sort,
    this.totalElements,
    this.totalPages,
  });

  factory UserNote.fromJson(Map<String, dynamic> json) =>
      _$UserNoteFromJson(json);
}

@JsonSerializable()
class UserNoteContent {
  int? createdAt;
  int? fromUser;
  int? id;
  String? text;
  int? toUser;

  UserNoteContent({
    this.createdAt,
    this.fromUser,
    this.id,
    this.text,
    this.toUser,
  });

  factory UserNoteContent.fromJson(Map<String, dynamic> json) =>
      _$UserNoteContentFromJson(json);
}

@JsonSerializable()
class Pageable {
  int? offset;
  int? pageNumber;
  int? pageSize;
  bool? paged;
  Sort? sort;
  bool? unpaged;

  Pageable({
    this.offset,
    this.pageNumber,
    this.pageSize,
    this.paged,
    this.sort,
    this.unpaged,
  });

  factory Pageable.fromJson(Map<String, dynamic> json) =>
      _$PageableFromJson(json);
}

@JsonSerializable()
class Sort {
  bool? empty;
  bool? sorted;
  bool? unsorted;

  Sort({
    this.empty,
    this.sorted,
    this.unsorted,
  });

  factory Sort.fromJson(Map<String, dynamic> json) => _$SortFromJson(json);
}

@JsonSerializable()
class UserNoteList {
  List<UserNoteListContent>? content;
  bool? empty;
  bool? first;
  bool? last;
  int? number;
  int? numberOfElements;
  Pageable? pageable;
  int? size;
  Sort? sort;
  int? totalElements;
  int? totalPages;

  UserNoteList({
    this.content,
    this.empty,
    this.first,
    this.last,
    this.number,
    this.numberOfElements,
    this.pageable,
    this.size,
    this.sort,
    this.totalElements,
    this.totalPages,
  });

  factory UserNoteList.fromJson(Map<String, dynamic> json) =>
      _$UserNoteListFromJson(json);
}

@JsonSerializable()
class UserNoteListContent {
  FlintUser? opposite;
  String? lastMessage;
  int? lastMessageSent;
  int? unreadCount;

  UserNoteListContent({
    this.opposite,
    this.lastMessage,
    this.lastMessageSent,
    this.unreadCount,
  });

  factory UserNoteListContent.fromJson(Map<String, dynamic> json) =>
      _$UserNoteListContentFromJson(json);
}
