import 'package:flutter/material.dart';
import 'package:flint/theme/colors.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import '../strings.dart';


enum ReactionIconType {
  heart,
  smile,
  surprised,
  sad,
  awkward,
  embarrassed,
}

class ChatTheme {
  static const double reactionIconSize = 25;
  static const double previewAvatarDimension = 60;

  static const titleStyle = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  // TODO:
  // Setting showConnectionStateTile: false on ChannelPage should hide the connection state but it doesn't work.
  // https://getstream.io/chat/docs/sdk/flutter/stream_chat_flutter/stream_channel_header/
  // Workaround : set font size to zero and color to transparent for the subtitle
  static const subtitleStyle = TextStyle(
    color: Colors.transparent,
    fontSize: 0,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const messageTextStyle = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const messageInfoStyle = TextStyle(
    height: 1.2,
    color: Colors.grey,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const inputTextStyle = TextStyle(
    color: Colors.black87,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const hintTextStyle = TextStyle(
    color: Colors.grey,
    fontSize: 16,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const inputBorder = OutlineInputBorder(
      borderSide: BorderSide(color: CustomColors.purple, width: 2),
      borderRadius: BorderRadius.all(Radius.circular(10))
  );

  static StreamReactionIcon reactionIcon(ReactionIconType type) {
    String image;

    switch (type) {
      case ReactionIconType.heart:
        image = 'assets/images/chat_emoji_heart.png';
        break;

      case ReactionIconType.smile:
        image = 'assets/images/chat_emoji_smile.png';
        break;

      case ReactionIconType.surprised:
        image = 'assets/images/chat_emoji_surprise.png';
        break;

      case ReactionIconType.sad:
        image = 'assets/images/chat_emoji_sad.png';
        break;

      case ReactionIconType.awkward:
        image = 'assets/images/chat_emoji_awkward.png';
        break;

      case ReactionIconType.embarrassed:
        image = 'assets/images/chat_emoji_embarrassed.png';
        break;
    }

    return StreamReactionIcon(
        builder: (BuildContext context, bool highlighted, double size) =>
            SizedBox(
              width: reactionIconSize,
              height: reactionIconSize,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: Image.asset(
                  image,
                  width: reactionIconSize,
                  height: reactionIconSize,
                ),
              ),
            ),
        type: type.name);
  }

  static StreamChatThemeData get customTheme {
    return StreamChatThemeData(
      // Order of this doc https://pub.dev/documentation/stream_chat_flutter/latest/stream_chat_flutter/ColorTheme-class.html
      colorTheme: StreamColorTheme.light(
        accentError: Colors.blue,
        // Login status indicator
        accentInfo: CustomColors.softPink,
        // Link text, attach file option icon
        accentPrimary: Colors.blue,
        appBg: Colors.transparent,
        // Chat background
        barsBg: Colors.white,
        // Copy Edit, Delete message border color
        borders: Colors.white60,
        // Edit message panel's pencil icon
        // Shimmer loading color
        disabled: CustomColors.grey,
        //highlight: Colors.pink,
        // Attach file option bg
        //inputBg: CustomColors.lightGrey,
        // Message bubble bg if has link, no need to set
        //linkBg: Colors.lightGreen,
        // Cover color when long pressed message
        overlay: Colors.black38,
        overlayDark: Colors.yellow,
        // Copy, Edit, Delete message icon color && ScrollToBottom arrow color
        textHighEmphasis: Colors.black,
        //textLowEmphasis: Colors.red,
      ),
      channelPreviewTheme: StreamChannelPreviewThemeData(
        unreadCounterColor: CustomColors.softPink,
        avatarTheme: StreamAvatarThemeData(
            borderRadius: BorderRadius.circular(50),
              // Produces error if not constrained
            constraints: const BoxConstraints(
                minWidth: previewAvatarDimension,
                minHeight: previewAvatarDimension,
                maxHeight: previewAvatarDimension,
                maxWidth: previewAvatarDimension)
        ),
      ),
      channelHeaderTheme: StreamChannelHeaderThemeData(
          color: CustomColors.navy,
          titleStyle: titleStyle,
          subtitleStyle: subtitleStyle,
          avatarTheme: StreamAvatarThemeData(
            constraints: const BoxConstraints(minWidth: 45, minHeight: 45),
            borderRadius: BorderRadius.circular(25),
          )
      ),
      ownMessageTheme: const StreamMessageThemeData(
        messageBackgroundColor: CustomColors.blue,
        messageTextStyle: messageTextStyle,
        messageBorderColor: Colors.transparent,
        createdAtStyle: messageInfoStyle,
        reactionsBorderColor: CustomColors.superLightGrey0,
      ),
      otherMessageTheme: StreamMessageThemeData(
        messageBackgroundColor: CustomColors.otherMessageBg,
        messageTextStyle: messageTextStyle,
        messageBorderColor: Colors.transparent,
        createdAtStyle: messageInfoStyle,
        reactionsBorderColor: CustomColors.superLightGrey0,
        reactionsBackgroundColor: Colors.white,
        avatarTheme: StreamAvatarThemeData(
          borderRadius: BorderRadius.circular(35),
          constraints: const BoxConstraints(maxWidth: 40, maxHeight: 40),
        ),
      ),
      reactionIcons: [
        reactionIcon(ReactionIconType.heart),
        reactionIcon(ReactionIconType.smile),
        reactionIcon(ReactionIconType.surprised),
        reactionIcon(ReactionIconType.embarrassed),
        reactionIcon(ReactionIconType.sad),
        reactionIcon(ReactionIconType.awkward),
      ],
        messageInputTheme: StreamMessageInputThemeData(
            inputTextStyle: inputTextStyle,
            actionButtonColor: CustomColors.purple,
            actionButtonIdleColor: CustomColors.purple,
            sendButtonColor: CustomColors.purple,
            sendButtonIdleColor: CustomColors.purple.withOpacity(0.4),
            expandButtonColor: CustomColors.purple,
            borderRadius: BorderRadius.zero,
            activeBorderGradient: const LinearGradient(
              colors: [Colors.transparent, Colors.transparent],
            ),
            idleBorderGradient: const LinearGradient(
              colors: [Colors.transparent, Colors.transparent],
            ),
            inputDecoration: const InputDecoration(
                focusColor: Colors.red,
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                constraints: BoxConstraints(maxHeight: 20),
                hintText: Strings.inputHint,
                hintStyle: hintTextStyle,
                border: InputBorder.none,
                focusedBorder: inputBorder,
                enabledBorder: inputBorder,
                disabledBorder: inputBorder,
                errorBorder: inputBorder)
        )
    );
  }
}