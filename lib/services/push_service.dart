import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/find_page_controller.dart';
import 'package:flint/controllers/like_page_controller.dart';
import 'package:flint/controllers/message_list_page_controller.dart';
import 'package:flint/controllers/message_page_controller.dart';
import 'package:flint/services/iap_service.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_notification_channel/flutter_notification_channel.dart';
import 'package:flutter_notification_channel/notification_importance.dart';
import 'package:get/get.dart';

import '../controllers/route_controller.dart';
import '../controllers/tab_bar_controller.dart';
import '../strings.dart';

// Push and Notification type
enum NotificationType {
  CHAT,
  MESSAGE,
  RANDOM_CHAT,
  REPLY,
  LIKE,
  EVENT,
  STONE,
  PROFILE,
  INVITATION,
  HOTPICKS,
  PROFILE_OPEN_REQUEST,
  PROFILE_OPEN_ACCEPTED,
  FEEDBACK,
  POST_PUSH,

  // Ranchat
  PROFILE_OPEN_STANDBY,
  PROFILE_OPEN_RECEIVED,
  RANDOM_PROFILE_OPEN_ACCEPTED,
  OPEN_CHAT_STANDBY,
  OPEN_CHAT_RECEIVED,
  OPEN_CHAT_ACCEPTED,
}

class PushService extends GetxController {
  static PushService get to => Get.find();
  static const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  static const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );
  static const InitializationSettings initializationSettings =
      InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS);

  // On Android, notification messages are sent to Notification Channels which are used to control how a notification is delivered.
  // The default FCM channel used is hidden from users, however provides a "default" importance level.
  // Heads up notifications require a "max" importance level.
  // This means that we need to first create a new channel with a maximum importance level & then assign incoming FCM notifications to this channel.
  // https://firebase.flutter.dev/docs/messaging/notifications/
  static const localNotificationChannel = AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description: 'Flint notification channel',
    importance: Importance.max,
    playSound: false,
  );

  final _localNotificationsPlugin = FlutterLocalNotificationsPlugin();
  final fcmInstance = FirebaseMessaging.instance;

  Future<void> updateFcmToken() async {
    final fcmToken = await fcmInstance.getToken();
    if (fcmToken != UserInfoService.to.user.value.fcmToken) {
      UserInfoService.to.user.value.fcmToken = fcmToken;
      await UserInfoService.to.updateUserInfo();
      debugPrint('FCM Token updated : $fcmToken');
    }
  }

  void deleteFcmToken() {
    fcmInstance.deleteToken();
  }

  void requestPushPermission() async {
    try {
      final result = await fcmInstance.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
    } catch (e) {}
  }

  void _handleInitialMessage(RemoteMessage message) {
    RouteController.to
        .handleNotificationData(data: message.data, isLocal: false);
  }

  void _onSelectLocalNotification(NotificationResponse response) {
    // Extract the payload or other necessary information from the response
    final String? payload = response.payload;
    // Handle the notification response
    if (payload != null) {
      // Your existing logic to handle the payload
      final data = json.decode(payload);
      RouteController.to.handleNotificationData(data: data, isLocal: true);
    }
  }

  void _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final android = message.notification?.android;

    final notificationDetails = NotificationDetails(
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: false,
        presentBadge: false,
      ),
      android: AndroidNotificationDetails(
        localNotificationChannel.id,
        localNotificationChannel.name,
        channelDescription: localNotificationChannel.description,
        importance: localNotificationChannel.importance,
        icon: android?.smallIcon,
      ),
    );

    if (notification != null) {
      _localNotificationsPlugin.show(notification.hashCode, notification.title,
          notification.body, notificationDetails,
          payload: json.encode(message.data));
    }
  }

  void _registerCustomChannels() async {
    final notificationChannel = FlutterNotificationChannel();

    notificationChannel.registerNotificationChannel(
      id: 'channel_chat',
      importance: NotificationImportance.IMPORTANCE_HIGH,
      name: 'Chat Message',
      description: Strings.channelDescriptionChat,
      visibility: NotificationVisibility.public.index,
      allowBubbles: true,
      enableVibration: true,
      enableSound: true,
      showBadge: true,
    );

    notificationChannel.registerNotificationChannel(
      id: 'channel_interaction',
      importance: NotificationImportance.IMPORTANCE_HIGH,
      name: 'User Interaction',
      description: Strings.channelDescriptionInteraction,
      visibility: NotificationVisibility.public.index,
      allowBubbles: true,
      enableVibration: true,
      enableSound: true,
      showBadge: true,
    );

    notificationChannel.registerNotificationChannel(
      id: 'channel_marketing',
      importance: NotificationImportance.IMPORTANCE_HIGH,
      name: 'News & Event',
      description: Strings.channelDescriptionEvent,
      visibility: NotificationVisibility.public.index,
      allowBubbles: true,
      enableVibration: true,
      enableSound: true,
      showBadge: true,
    );
  }

  @override
  void onInit() async {
    // Handles push tap action when app is not foreground
    // https://firebase.flutter.dev/docs/messaging/notifications
    final message = await fcmInstance.getInitialMessage();
    if (message != null) {
      _handleInitialMessage(message);
    }

    FirebaseMessaging.onMessageOpenedApp.listen(_handleInitialMessage);

    // Setup local notification
    await _localNotificationsPlugin.initialize(initializationSettings,
        onDidReceiveNotificationResponse: _onSelectLocalNotification);

    if (Platform.isAndroid) {
      await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(localNotificationChannel);
      // Register remote push channels
      // _registerCustomChannels();
    } else {
      await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    }

    print('==================================');
    print('PUSH ONINIT!!!!!');
    // Changes remote push to LocalNotification
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('PUSH ONINIT LIsten');
      if (message.data['type'] != null &&
          message.data['type'] == NotificationType.CHAT.name &&
          TabBarController.to.currentIndex.value == Constants.chatIndex) return;

      if (message.data['type'] != null &&
          message.data['type'] == NotificationType.MESSAGE.name) {
        MessageListPageController.to.fetchUserMessageAllList();
        MessagePageController.to.refreshMessageList();
      }

      if (message.data['type'] == NotificationType.PROFILE_OPEN_STANDBY.name ||
          message.data['type'] == NotificationType.PROFILE_OPEN_RECEIVED.name ||
          message.data['type'] ==
              NotificationType.RANDOM_PROFILE_OPEN_ACCEPTED.name ||
          message.data['type'] == NotificationType.OPEN_CHAT_STANDBY.name ||
          message.data['type'] == NotificationType.OPEN_CHAT_RECEIVED.name ||
          message.data['type'] == NotificationType.OPEN_CHAT_ACCEPTED.name) {
        return;
      }

      if (message.data['type'] != null) {
        if (message.data['type'] == NotificationType.LIKE.name) {
          LikePageController.to.checkNewLikes(shouldMark: true);
        } else if (message.data['type'] == NotificationType.HOTPICKS.name) {
          FindPageController.to.fetchHotPicks();
        } else if (message.data['type'] ==
            NotificationType.PROFILE_OPEN_REQUEST.name) {
          LikePageController.to.checkNewProfileOpenRequest(shouldMark: true);
        } else if (message.data['type'] ==
            NotificationType.PROFILE_OPEN_ACCEPTED.name) {
          LikePageController.to.refreshAnonymousSent();
        } else if (message.data['type'] == NotificationType.STONE.name) {
          IapService.to.checkAvailableStone();
        }
      }

      _showLocalNotification(message);
    });

    fcmInstance.onTokenRefresh.listen((token) async {
      UserInfoService.to.user.value.fcmToken = token;
      await UserInfoService.to.updateUserInfo();
      debugPrint('FCM Token refreshed : $token');
    });

    await fcmInstance.setForegroundNotificationPresentationOptions(
      alert: false, // Required to display a heads up notification
      badge: false,
      sound: false,
    );

    super.onInit();
  }
}
