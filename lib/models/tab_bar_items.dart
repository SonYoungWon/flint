import 'package:flint/controllers/route_controller.dart';
import 'package:flint/strings.dart';
import 'package:flint/views/chat/chat_page.dart';
import 'package:flint/views/community/community_page.dart';
import 'package:flint/views/find/find_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../views/like/like_page.dart';

enum TabBarItemType {
  find,
  community,
  like,
  chat,
  talk,
}

class TabBarItem {
  static const iconSize = Size(26, 26);

  final TabBarItemType type;
  final Widget page;
  final String title;
  final Image activeIcon;
  final Image inactiveIcon;

  TabBarItem({
    required this.type,
    required this.page,
    required this.title,
    required this.activeIcon,
    required this.inactiveIcon,
  });

  static List<TabBarItem> get items => [
        TabBarItem(
          type: TabBarItemType.find,
          title: Strings.find,
          page: const FindPage(),
          activeIcon: Image.asset(
            'assets/images/tabbar_find_active.png',
            width: iconSize.width,
            height: iconSize.width,
          ),
          inactiveIcon: Image.asset(
            'assets/images/tabbar_find_inactive.png',
            width: iconSize.width,
            height: iconSize.width,
          ),
        ),
        TabBarItem(
          type: TabBarItemType.community,
          title: Strings.community,
          page: const CommunityPage(),
          activeIcon: Image.asset(
            'assets/images/tabbar_community_active.png',
            width: iconSize.width,
            height: iconSize.width,
          ),
          inactiveIcon: Image.asset(
            'assets/images/tabbar_community_inactive.png',
            width: iconSize.width,
            height: iconSize.width,
          ),
        ),
        TabBarItem(
          type: TabBarItemType.like,
          title: Strings.like,
          page: LikePage(key: RouteController.to.likePageKey),
          activeIcon: Image.asset(
            'assets/images/tabbar_like_active.png',
            width: iconSize.width,
            height: iconSize.width,
          ),
          inactiveIcon: Image.asset(
            'assets/images/tabbar_like_inactive.png',
            width: iconSize.width,
            height: iconSize.width,
          ),
        ),
        TabBarItem(
          type: TabBarItemType.chat,
          title: Strings.message,
          page: const ChatPage(),
          activeIcon: Image.asset(
            'assets/images/tabbar_chat_active.png',
            width: iconSize.width,
            height: iconSize.width,
          ),
          inactiveIcon: Image.asset(
            'assets/images/tabbar_chat_inactive.png',
            width: iconSize.width,
            height: iconSize.width,
          ),
        ),
        // TabBarItem(
        //   type: TabBarItemType.talk,
        //   title: Strings.talk,
        //   page: const TalkPage(),
        //   activeIcon: Image.asset(
        //     'assets/images/tabbar_live_active.png',
        //     width: iconSize.width,
        //     height: iconSize.width,
        //   ),
        //   inactiveIcon: Image.asset(
        //     'assets/images/tabbar_live_inactive.png',
        //     width: iconSize.width,
        //     height: iconSize.width,
        //   ),
        // ),
      ];
}
