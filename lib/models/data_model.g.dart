// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CallingCode _$CallingCodeFromJson(Map<String, dynamic> json) => CallingCode(
      callingCode: json['callingCode'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$CallingCodeToJson(CallingCode instance) =>
    <String, dynamic>{
      'callingCode': instance.callingCode,
      'name': instance.name,
    };

Tag _$TagFromJson(Map<String, dynamic> json) => Tag(
      id: (json['id'] as num).toInt(),
      anonymous: json['anonymous'] as bool,
      tagOrder: (json['tagOrder'] as num).toInt(),
      name: json['name'] as String,
      image: json['image'] as String?,
      color: json['color'] as String?,
    );

Map<String, dynamic> _$TagToJson(Tag instance) => <String, dynamic>{
      'id': instance.id,
      'anonymous': instance.anonymous,
      'tagOrder': instance.tagOrder,
      'name': instance.name,
      'color': instance.color,
      'image': instance.image,
    };

ProfileImage _$ProfileImageFromJson(Map<String, dynamic> json) => ProfileImage(
      order: (json['order'] as num).toInt(),
      represent: json['represent'] as bool,
      src: json['src'] as String,
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$ProfileImageToJson(ProfileImage instance) =>
    <String, dynamic>{
      'order': instance.order,
      'represent': instance.represent,
      'src': instance.src,
      'imageUrl': instance.imageUrl,
    };

FlintUser _$FlintUserFromJson(Map<String, dynamic> json) => FlintUser(
      id: (json['id'] as num?)?.toInt(),
      createdAt: (json['createdAt'] as num?)?.toInt(),
      lastAccessAt: (json['lastAccessAt'] as num?)?.toInt(),
      banned: json['banned'] as bool,
      admin: json['admin'] as bool,
      birthDate: json['birthDate'] as String?,
      gender: json['gender'] as String?,
      preferGender: json['preferGender'] as String?,
      phone: json['phone'] as String?,
      nickname: json['nickname'] as String?,
      introduction: json['introduction'] as String?,
      profileMakeUp: json['profileMakeUp'] as String?,
      stone: (json['stone'] as num).toInt(),
      chatAgree: json['chatAgree'] as bool?,
      interactionAgree: json['interactionAgree'] as bool?,
      marketingAgree: json['marketingAgree'] as bool?,
      avoidContacts: json['avoidContacts'] as bool?,
      tags: (json['tags'] as List<dynamic>)
          .map((e) => Tag.fromJson(e as Map<String, dynamic>))
          .toList(),
      profileImageList: (json['profileImageList'] as List<dynamic>)
          .map((e) => ProfileImage.fromJson(e as Map<String, dynamic>))
          .toList(),
      fcmToken: json['fcmToken'] as String?,
      x: json['x'] as String?,
      y: json['y'] as String?,
      platform: json['platform'] as String?,
    )
      ..height = (json['height'] as num?)?.toInt()
      ..education = json['education'] as String?
      ..region = json['region'] as String?
      ..bloodType = json['bloodType'] as String?;

Map<String, dynamic> _$FlintUserToJson(FlintUser instance) => <String, dynamic>{
      'id': instance.id,
      'createdAt': instance.createdAt,
      'lastAccessAt': instance.lastAccessAt,
      'banned': instance.banned,
      'admin': instance.admin,
      'birthDate': instance.birthDate,
      'gender': instance.gender,
      'preferGender': instance.preferGender,
      'phone': instance.phone,
      'nickname': instance.nickname,
      'introduction': instance.introduction,
      'height': instance.height,
      'education': instance.education,
      'region': instance.region,
      'bloodType': instance.bloodType,
      'profileMakeUp': instance.profileMakeUp,
      'stone': instance.stone,
      'chatAgree': instance.chatAgree,
      'interactionAgree': instance.interactionAgree,
      'marketingAgree': instance.marketingAgree,
      'avoidContacts': instance.avoidContacts,
      'tags': instance.tags,
      'profileImageList': instance.profileImageList,
      'fcmToken': instance.fcmToken,
      'x': instance.x,
      'y': instance.y,
      'platform': instance.platform,
    };

SearchResult _$SearchResultFromJson(Map<String, dynamic> json) => SearchResult(
      content: (json['content'] as List<dynamic>)
          .map((e) => FlintUser.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SearchResultToJson(SearchResult instance) =>
    <String, dynamic>{
      'content': instance.content,
    };

UploadMedia _$UploadMediaFromJson(Map<String, dynamic> json) => UploadMedia(
      contentType: json['contentType'] as String,
      ext: json['ext'] as String,
      size: (json['size'] as num).toInt(),
    );

Map<String, dynamic> _$UploadMediaToJson(UploadMedia instance) =>
    <String, dynamic>{
      'contentType': instance.contentType,
      'ext': instance.ext,
      'size': instance.size,
    };

ProfileLookup _$ProfileLookupFromJson(Map<String, dynamic> json) =>
    ProfileLookup(
      hasPermission: json['hasPermission'] as bool,
      user: FlintUser.fromJson(json['user'] as Map<String, dynamic>),
      createdAt: (json['createdAt'] as num).toInt(),
    );

Map<String, dynamic> _$ProfileLookupToJson(ProfileLookup instance) =>
    <String, dynamic>{
      'hasPermission': instance.hasPermission,
      'user': instance.user,
      'createdAt': instance.createdAt,
    };

ProfileLookupList _$ProfileLookupListFromJson(Map<String, dynamic> json) =>
    ProfileLookupList(
      content: (json['content'] as List<dynamic>)
          .map((e) => ProfileLookup.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ProfileLookupListToJson(ProfileLookupList instance) =>
    <String, dynamic>{
      'content': instance.content,
    };

PollOption _$PollOptionFromJson(Map<String, dynamic> json) => PollOption(
      id: (json['id'] as num?)?.toInt(),
      count: (json['count'] as num).toInt(),
      hasMe: json['hasMe'] as bool,
      userIdList: (json['userIdList'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      title: json['title'] as String?,
    );

Map<String, dynamic> _$PollOptionToJson(PollOption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'count': instance.count,
      'hasMe': instance.hasMe,
      'userIdList': instance.userIdList,
      'title': instance.title,
    };

Poll _$PollFromJson(Map<String, dynamic> json) => Poll(
      allowMulti: json['allowMulti'] as bool,
      count: (json['count'] as num).toInt(),
      options: (json['options'] as List<dynamic>)
          .map((e) => PollOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PollToJson(Poll instance) => <String, dynamic>{
      'allowMulti': instance.allowMulti,
      'count': instance.count,
      'options': instance.options,
    };

Post _$PostFromJson(Map<String, dynamic> json) => Post(
      id: (json['id'] as num?)?.toInt(),
      createdAt: (json['createdAt'] as num?)?.toInt(),
      tags: (json['tags'] as List<dynamic>?)
          ?.map((e) => Tag.fromJson(e as Map<String, dynamic>))
          .toList(),
      images:
          (json['images'] as List<dynamic>?)?.map((e) => e as String).toList(),
      imageUrls: (json['imageUrls'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      title: json['title'] as String?,
      text: json['text'] as String,
      writer: FlintUser.fromJson(json['writer'] as Map<String, dynamic>),
      randomName: json['randomName'] as String?,
      poll: json['poll'] == null
          ? null
          : Poll.fromJson(json['poll'] as Map<String, dynamic>),
      hot: json['hot'] as bool,
      deleted: json['deleted'] as bool,
    );

Map<String, dynamic> _$PostToJson(Post instance) => <String, dynamic>{
      'id': instance.id,
      'createdAt': instance.createdAt,
      'title': instance.title,
      'text': instance.text,
      'writer': instance.writer,
      'tags': instance.tags,
      'images': instance.images,
      'imageUrls': instance.imageUrls,
      'randomName': instance.randomName,
      'poll': instance.poll,
      'hot': instance.hot,
      'deleted': instance.deleted,
    };

PostList _$PostListFromJson(Map<String, dynamic> json) => PostList(
      content: (json['content'] as List<dynamic>)
          .map((e) => Post.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PostListToJson(PostList instance) => <String, dynamic>{
      'content': instance.content,
    };

ReactionStat _$ReactionStatFromJson(Map<String, dynamic> json) => ReactionStat(
      emoji: json['emoji'] as String?,
      heart: (json['heart'] as num).toInt(),
      good: (json['good'] as num).toInt(),
      sad: (json['sad'] as num).toInt(),
      curious: (json['curious'] as num).toInt(),
    );

Map<String, dynamic> _$ReactionStatToJson(ReactionStat instance) =>
    <String, dynamic>{
      'emoji': instance.emoji,
      'heart': instance.heart,
      'good': instance.good,
      'sad': instance.sad,
      'curious': instance.curious,
    };

ReactionUser _$ReactionUserFromJson(Map<String, dynamic> json) => ReactionUser(
      emoji: json['emoji'] as String,
      user: FlintUser.fromJson(json['user'] as Map<String, dynamic>),
      randomName: json['randomName'] as String?,
    );

Map<String, dynamic> _$ReactionUserToJson(ReactionUser instance) =>
    <String, dynamic>{
      'emoji': instance.emoji,
      'user': instance.user,
      'randomName': instance.randomName,
    };

ReactionUserList _$ReactionUserListFromJson(Map<String, dynamic> json) =>
    ReactionUserList(
      content: (json['content'] as List<dynamic>)
          .map((e) => ReactionUser.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ReactionUserListToJson(ReactionUserList instance) =>
    <String, dynamic>{
      'content': instance.content,
    };

Answer _$AnswerFromJson(Map<String, dynamic> json) => Answer(
      id: (json['id'] as num?)?.toInt(),
      parentId: (json['parentId'] as num?)?.toInt(),
      postId: (json['postId'] as num?)?.toInt(),
      createdAt: (json['createdAt'] as num?)?.toInt(),
      writer: FlintUser.fromJson(json['writer'] as Map<String, dynamic>),
      children: (json['children'] as List<dynamic>?)
          ?.map((e) => Answer.fromJson(e as Map<String, dynamic>))
          .toList(),
      selected: json['selected'] as bool?,
      text: json['text'] as String?,
      public: json['public'] as bool? ?? true,
      hidden: json['hidden'] as bool? ?? false,
      randomName: json['randomName'] as String?,
      expanded: json['expanded'] as bool? ?? false,
      deleted: json['deleted'] as bool,
    );

Map<String, dynamic> _$AnswerToJson(Answer instance) => <String, dynamic>{
      'id': instance.id,
      'parentId': instance.parentId,
      'postId': instance.postId,
      'createdAt': instance.createdAt,
      'writer': instance.writer,
      'children': instance.children,
      'selected': instance.selected,
      'text': instance.text,
      'public': instance.public,
      'hidden': instance.hidden,
      'randomName': instance.randomName,
      'expanded': instance.expanded,
      'deleted': instance.deleted,
    };

AnswerList _$AnswerListFromJson(Map<String, dynamic> json) => AnswerList(
      content: (json['content'] as List<dynamic>)
          .map((e) => Answer.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AnswerListToJson(AnswerList instance) =>
    <String, dynamic>{
      'content': instance.content,
    };

FindPageBanner _$FindPageBannerFromJson(Map<String, dynamic> json) =>
    FindPageBanner(
      id: (json['id'] as num).toInt(),
      listOrder: (json['listOrder'] as num).toInt(),
      createdAt: (json['createdAt'] as num).toInt(),
      intent: json['intent'] as String,
      image: json['image'] as String,
      minVersion: json['minVersion'] as String,
      url: json['url'] as String?,
    );

Map<String, dynamic> _$FindPageBannerToJson(FindPageBanner instance) =>
    <String, dynamic>{
      'id': instance.id,
      'listOrder': instance.listOrder,
      'createdAt': instance.createdAt,
      'intent': instance.intent,
      'image': instance.image,
      'minVersion': instance.minVersion,
      'url': instance.url,
    };

Recommend _$RecommendFromJson(Map<String, dynamic> json) => Recommend(
      id: (json['id'] as num).toInt(),
      listOrder: (json['listOrder'] as num).toInt(),
      image: json['image'] as String,
      anonymous: json['anonymous'] as bool,
      tag: Tag.fromJson(json['tag'] as Map<String, dynamic>),
      hasNew: json['hasNew'] as bool? ?? false,
    );

Map<String, dynamic> _$RecommendToJson(Recommend instance) => <String, dynamic>{
      'id': instance.id,
      'listOrder': instance.listOrder,
      'image': instance.image,
      'anonymous': instance.anonymous,
      'tag': instance.tag,
      'hasNew': instance.hasNew,
    };

Like _$LikeFromJson(Map<String, dynamic> json) => Like(
      id: (json['id'] as num).toInt(),
      createdAt: (json['createdAt'] as num).toInt(),
      accept: json['accept'] as bool,
      premium: json['premium'] as bool,
      acceptedAt: (json['acceptedAt'] as num?)?.toInt(),
      user: json['user'] == null
          ? null
          : FlintUser.fromJson(json['user'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$LikeToJson(Like instance) => <String, dynamic>{
      'id': instance.id,
      'createdAt': instance.createdAt,
      'accept': instance.accept,
      'premium': instance.premium,
      'acceptedAt': instance.acceptedAt,
      'user': instance.user,
      'message': instance.message,
    };

LikeList _$LikeListFromJson(Map<String, dynamic> json) => LikeList(
      content: (json['content'] as List<dynamic>)
          .map((e) => Like.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$LikeListToJson(LikeList instance) => <String, dynamic>{
      'content': instance.content,
    };

Noti _$NotiFromJson(Map<String, dynamic> json) => Noti(
      id: (json['id'] as num).toInt(),
      createdAt: (json['createdAt'] as num).toInt(),
      sender: json['sender'] == null
          ? null
          : FlintUser.fromJson(json['sender'] as Map<String, dynamic>),
      anonymous: json['anonymous'] as bool,
      showElapsedTime: json['showElapsedTime'] as bool?,
      title: json['title'] as String?,
      data: json['data'] as Map<String, dynamic>?,
      randomName: json['randomName'] as String?,
    )
      ..hasHeader = json['hasHeader'] as bool?
      ..headerType = json['headerType'] as String?;

Map<String, dynamic> _$NotiToJson(Noti instance) => <String, dynamic>{
      'id': instance.id,
      'createdAt': instance.createdAt,
      'sender': instance.sender,
      'anonymous': instance.anonymous,
      'title': instance.title,
      'data': instance.data,
      'showElapsedTime': instance.showElapsedTime,
      'hasHeader': instance.hasHeader,
      'headerType': instance.headerType,
      'randomName': instance.randomName,
    };

NotiList _$NotiListFromJson(Map<String, dynamic> json) => NotiList(
      content: (json['content'] as List<dynamic>)
          .map((e) => Noti.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$NotiListToJson(NotiList instance) => <String, dynamic>{
      'content': instance.content,
    };

Notice _$NoticeFromJson(Map<String, dynamic> json) => Notice(
      id: (json['id'] as num).toInt(),
      createdAt: (json['createdAt'] as num).toInt(),
      type: json['type'] as String,
      title: json['title'] as String?,
      content: json['content'] as String?,
      imageUrl: json['imageUrl'] as String?,
      readCount: (json['readCount'] as num).toInt(),
      likeCount: (json['likeCount'] as num).toInt(),
      liked: json['liked'] as bool,
      popup: json['popup'] as bool,
      revivalPopup: json['revivalPopup'] as bool,
    );

Map<String, dynamic> _$NoticeToJson(Notice instance) => <String, dynamic>{
      'id': instance.id,
      'createdAt': instance.createdAt,
      'type': instance.type,
      'title': instance.title,
      'content': instance.content,
      'imageUrl': instance.imageUrl,
      'readCount': instance.readCount,
      'likeCount': instance.likeCount,
      'liked': instance.liked,
      'popup': instance.popup,
      'revivalPopup': instance.revivalPopup,
    };

NoticeList _$NoticeListFromJson(Map<String, dynamic> json) => NoticeList(
      content: (json['content'] as List<dynamic>)
          .map((e) => Notice.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$NoticeListToJson(NoticeList instance) =>
    <String, dynamic>{
      'content': instance.content,
    };

UserList _$UserListFromJson(Map<String, dynamic> json) => UserList(
      content: (json['content'] as List<dynamic>)
          .map((e) => FlintUser.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$UserListToJson(UserList instance) => <String, dynamic>{
      'content': instance.content,
    };

CertItem _$CertItemFromJson(Map<String, dynamic> json) => CertItem(
      id: (json['id'] as num).toInt(),
      listOrder: (json['listOrder'] as num).toInt(),
      intent: json['intent'] as String?,
      icon: json['icon'] as String?,
      status: json['status'] as String,
      title: json['title'] as String?,
      minVersion: json['minVersion'] as String,
      document: json['document'] as String?,
      reason: json['reason'] as String?,
      data: json['data'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$CertItemToJson(CertItem instance) => <String, dynamic>{
      'id': instance.id,
      'listOrder': instance.listOrder,
      'intent': instance.intent,
      'icon': instance.icon,
      'status': instance.status,
      'title': instance.title,
      'minVersion': instance.minVersion,
      'document': instance.document,
      'reason': instance.reason,
      'data': instance.data,
      'description': instance.description,
    };

Product _$ProductFromJson(Map<String, dynamic> json) => Product(
      id: json['id'] as String,
      listOrder: (json['listOrder'] as num).toInt(),
      price: (json['price'] as num).toInt(),
      event: json['event'] as bool,
      basePrice: json['basePrice'] as bool,
      bestSeller: json['bestSeller'] as bool? ?? false,
      expiredAt: (json['expiredAt'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ProductToJson(Product instance) => <String, dynamic>{
      'id': instance.id,
      'listOrder': instance.listOrder,
      'price': instance.price,
      'event': instance.event,
      'basePrice': instance.basePrice,
      'bestSeller': instance.bestSeller,
      'expiredAt': instance.expiredAt,
    };

StoneLog _$StoneLogFromJson(Map<String, dynamic> json) => StoneLog(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String?,
      amount: (json['amount'] as num).toInt(),
      createdAt: (json['createdAt'] as num).toInt(),
    );

Map<String, dynamic> _$StoneLogToJson(StoneLog instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'amount': instance.amount,
      'createdAt': instance.createdAt,
    };

StoneLogList _$StoneLogListFromJson(Map<String, dynamic> json) => StoneLogList(
      content: (json['content'] as List<dynamic>)
          .map((e) => StoneLog.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$StoneLogListToJson(StoneLogList instance) =>
    <String, dynamic>{
      'content': instance.content,
    };

ProfileOpenRequest _$ProfileOpenRequestFromJson(Map<String, dynamic> json) =>
    ProfileOpenRequest(
      id: (json['id'] as num).toInt(),
      sender: json['sender'] == null
          ? null
          : FlintUser.fromJson(json['sender'] as Map<String, dynamic>),
      receiver: json['receiver'] == null
          ? null
          : FlintUser.fromJson(json['receiver'] as Map<String, dynamic>),
      randomName: json['randomName'] as String?,
      postId: (json['postId'] as num?)?.toInt(),
      accept: json['accept'] as bool,
      createdAt: (json['createdAt'] as num).toInt(),
      acceptedAt: (json['acceptedAt'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ProfileOpenRequestToJson(ProfileOpenRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sender': instance.sender,
      'receiver': instance.receiver,
      'randomName': instance.randomName,
      'postId': instance.postId,
      'accept': instance.accept,
      'createdAt': instance.createdAt,
      'acceptedAt': instance.acceptedAt,
    };

ProfileOpenRequests _$ProfileOpenRequestsFromJson(Map<String, dynamic> json) =>
    ProfileOpenRequests(
      content: (json['content'] as List<dynamic>)
          .map((e) => ProfileOpenRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ProfileOpenRequestsToJson(
        ProfileOpenRequests instance) =>
    <String, dynamic>{
      'content': instance.content,
    };

PastHotPicks _$PastHotPicksFromJson(Map<String, dynamic> json) => PastHotPicks(
      expiredAt: (json['expiredAt'] as num?)?.toInt(),
      user: FlintUser.fromJson(json['user'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PastHotPicksToJson(PastHotPicks instance) =>
    <String, dynamic>{
      'expiredAt': instance.expiredAt,
      'user': instance.user,
    };

PastHotPicksList _$PastHotPicksListFromJson(Map<String, dynamic> json) =>
    PastHotPicksList(
      content: (json['content'] as List<dynamic>)
          .map((e) => PastHotPicks.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PastHotPicksListToJson(PastHotPicksList instance) =>
    <String, dynamic>{
      'content': instance.content,
    };

RecommendedUser _$RecommendedUserFromJson(Map<String, dynamic> json) =>
    RecommendedUser(
      expiredAt: (json['expiredAt'] as num?)?.toInt(),
      distance: (json['distance'] as num?)?.toDouble(),
      matchTag: json['matchTag'] == null
          ? null
          : Tag.fromJson(json['matchTag'] as Map<String, dynamic>),
      permission: json['permission'] as bool,
      user: FlintUser.fromJson(json['user'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RecommendedUserToJson(RecommendedUser instance) =>
    <String, dynamic>{
      'expiredAt': instance.expiredAt,
      'distance': instance.distance,
      'matchTag': instance.matchTag,
      'permission': instance.permission,
      'user': instance.user,
    };

RecommendedUserList _$RecommendedUserListFromJson(Map<String, dynamic> json) =>
    RecommendedUserList(
      content: (json['content'] as List<dynamic>)
          .map((e) => RecommendedUser.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RecommendedUserListToJson(
        RecommendedUserList instance) =>
    <String, dynamic>{
      'content': instance.content,
    };

ChatState _$ChatStateFromJson(Map<String, dynamic> json) => ChatState(
      standbyState: json['standbyState'] as String?,
      enqueuedAt: (json['enqueuedAt'] as num?)?.toInt(),
      unmatchAt: (json['unmatchAt'] as num?)?.toInt(),
      channelId: json['channelId'] as String?,
      user: json['user'] == null
          ? null
          : FlintUser.fromJson(json['user'] as Map<String, dynamic>),
      randomName: json['randomName'] as String?,
      expireAt: (json['expireAt'] as num?)?.toInt(),
      profileOpenState: json['profileOpenState'] as String?,
      chatOpenState: json['chatOpenState'] as String?,
    );

Map<String, dynamic> _$ChatStateToJson(ChatState instance) => <String, dynamic>{
      'standbyState': instance.standbyState,
      'enqueuedAt': instance.enqueuedAt,
      'unmatchAt': instance.unmatchAt,
      'channelId': instance.channelId,
      'user': instance.user,
      'randomName': instance.randomName,
      'expireAt': instance.expireAt,
      'profileOpenState': instance.profileOpenState,
      'chatOpenState': instance.chatOpenState,
    };

MissionState _$MissionStateFromJson(Map<String, dynamic> json) => MissionState(
      photoState: json['photoState'] as String,
      introductionState: json['introductionState'] as String,
      certState: json['certState'] as String,
      clearAllState: json['clearAllState'] as String,
    );

Map<String, dynamic> _$MissionStateToJson(MissionState instance) =>
    <String, dynamic>{
      'photoState': instance.photoState,
      'introductionState': instance.introductionState,
      'certState': instance.certState,
      'clearAllState': instance.clearAllState,
    };

Feedback _$FeedbackFromJson(Map<String, dynamic> json) => Feedback(
      requestedAt: (json['requestedAt'] as num?)?.toInt(),
      completedAt: (json['completedAt'] as num?)?.toInt(),
      content: json['content'] as String?,
    );

Map<String, dynamic> _$FeedbackToJson(Feedback instance) => <String, dynamic>{
      'requestedAt': instance.requestedAt,
      'completedAt': instance.completedAt,
      'content': instance.content,
    };

UserNote _$UserNoteFromJson(Map<String, dynamic> json) => UserNote(
      content: (json['content'] as List<dynamic>?)
          ?.map((e) => UserNoteContent.fromJson(e as Map<String, dynamic>))
          .toList(),
      empty: json['empty'] as bool?,
      first: json['first'] as bool?,
      last: json['last'] as bool?,
      number: (json['number'] as num?)?.toInt(),
      numberOfElements: (json['numberOfElements'] as num?)?.toInt(),
      pageable: json['pageable'] == null
          ? null
          : Pageable.fromJson(json['pageable'] as Map<String, dynamic>),
      size: (json['size'] as num?)?.toInt(),
      sort: json['sort'] == null
          ? null
          : Sort.fromJson(json['sort'] as Map<String, dynamic>),
      totalElements: (json['totalElements'] as num?)?.toInt(),
      totalPages: (json['totalPages'] as num?)?.toInt(),
    );

Map<String, dynamic> _$UserNoteToJson(UserNote instance) => <String, dynamic>{
      'content': instance.content,
      'empty': instance.empty,
      'first': instance.first,
      'last': instance.last,
      'number': instance.number,
      'numberOfElements': instance.numberOfElements,
      'pageable': instance.pageable,
      'size': instance.size,
      'sort': instance.sort,
      'totalElements': instance.totalElements,
      'totalPages': instance.totalPages,
    };

UserNoteContent _$UserNoteContentFromJson(Map<String, dynamic> json) =>
    UserNoteContent(
      createdAt: (json['createdAt'] as num?)?.toInt(),
      fromUser: (json['fromUser'] as num?)?.toInt(),
      id: (json['id'] as num?)?.toInt(),
      text: json['text'] as String?,
      toUser: (json['toUser'] as num?)?.toInt(),
    );

Map<String, dynamic> _$UserNoteContentToJson(UserNoteContent instance) =>
    <String, dynamic>{
      'createdAt': instance.createdAt,
      'fromUser': instance.fromUser,
      'id': instance.id,
      'text': instance.text,
      'toUser': instance.toUser,
    };

Pageable _$PageableFromJson(Map<String, dynamic> json) => Pageable(
      offset: (json['offset'] as num?)?.toInt(),
      pageNumber: (json['pageNumber'] as num?)?.toInt(),
      pageSize: (json['pageSize'] as num?)?.toInt(),
      paged: json['paged'] as bool?,
      sort: json['sort'] == null
          ? null
          : Sort.fromJson(json['sort'] as Map<String, dynamic>),
      unpaged: json['unpaged'] as bool?,
    );

Map<String, dynamic> _$PageableToJson(Pageable instance) => <String, dynamic>{
      'offset': instance.offset,
      'pageNumber': instance.pageNumber,
      'pageSize': instance.pageSize,
      'paged': instance.paged,
      'sort': instance.sort,
      'unpaged': instance.unpaged,
    };

Sort _$SortFromJson(Map<String, dynamic> json) => Sort(
      empty: json['empty'] as bool?,
      sorted: json['sorted'] as bool?,
      unsorted: json['unsorted'] as bool?,
    );

Map<String, dynamic> _$SortToJson(Sort instance) => <String, dynamic>{
      'empty': instance.empty,
      'sorted': instance.sorted,
      'unsorted': instance.unsorted,
    };

UserNoteList _$UserNoteListFromJson(Map<String, dynamic> json) => UserNoteList(
      content: (json['content'] as List<dynamic>?)
          ?.map((e) => UserNoteListContent.fromJson(e as Map<String, dynamic>))
          .toList(),
      empty: json['empty'] as bool?,
      first: json['first'] as bool?,
      last: json['last'] as bool?,
      number: (json['number'] as num?)?.toInt(),
      numberOfElements: (json['numberOfElements'] as num?)?.toInt(),
      pageable: json['pageable'] == null
          ? null
          : Pageable.fromJson(json['pageable'] as Map<String, dynamic>),
      size: (json['size'] as num?)?.toInt(),
      sort: json['sort'] == null
          ? null
          : Sort.fromJson(json['sort'] as Map<String, dynamic>),
      totalElements: (json['totalElements'] as num?)?.toInt(),
      totalPages: (json['totalPages'] as num?)?.toInt(),
    );

Map<String, dynamic> _$UserNoteListToJson(UserNoteList instance) =>
    <String, dynamic>{
      'content': instance.content,
      'empty': instance.empty,
      'first': instance.first,
      'last': instance.last,
      'number': instance.number,
      'numberOfElements': instance.numberOfElements,
      'pageable': instance.pageable,
      'size': instance.size,
      'sort': instance.sort,
      'totalElements': instance.totalElements,
      'totalPages': instance.totalPages,
    };

UserNoteListContent _$UserNoteListContentFromJson(Map<String, dynamic> json) =>
    UserNoteListContent(
      opposite: json['opposite'] == null
          ? null
          : FlintUser.fromJson(json['opposite'] as Map<String, dynamic>),
      lastMessage: json['lastMessage'] as String?,
      lastMessageSent: (json['lastMessageSent'] as num?)?.toInt(),
      unreadCount: (json['unreadCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$UserNoteListContentToJson(
        UserNoteListContent instance) =>
    <String, dynamic>{
      'opposite': instance.opposite,
      'lastMessage': instance.lastMessage,
      'lastMessageSent': instance.lastMessageSent,
      'unreadCount': instance.unreadCount,
    };
