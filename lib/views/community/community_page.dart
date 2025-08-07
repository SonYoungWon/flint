import '../../strings.dart';
import 'package:flutter/material.dart';
// UI
import '../../utilities.dart';
import '../shared_widgets.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/views/community/question_list_item.dart';
import 'package:flint/views/community/question_page.dart';
// Controllers
import 'package:flint/controllers/route_controller.dart';
import 'package:flint/controllers/community_page_controller.dart';
// External packages
import 'package:get/get.dart';
import 'package:flint/constants.dart' as Constants;

class CommunityPage extends StatefulWidget {
  const CommunityPage({Key? key}) : super(key: key);

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  static const animationDuration = Duration(milliseconds: 100);
  static const double defaultPadding = 20;
  static const double tagHeightBig = 23;
  static const double tagHeightSmall = 18;

  static const orderButtonStyle = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const tagStyleSmall = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const tagStyleBig = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  Widget tagContainer(
      {required String title, String? hex, required bool isBig}) {
    return Container(
        height: isBig ? tagHeightBig : tagHeightSmall,
        decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(100)),
            color: Utilities.hexToColor(hex ?? Constants.defaultTagColor)),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isBig ? 10 : 7),
          child: Center(
            child: Text(title,
                textAlign: TextAlign.center,
                style: isBig ? tagStyleBig : tagStyleSmall),
          ),
        ));
  }

  Widget get postingButtonContainer {
    return Container(
      color: CustomColors.blue,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Center(
          child: SharedWidgets.iconTextButton(
              Image.asset(
                'assets/images/new_question.png',
                width: 22,
                height: 22,
              ),
              Strings.newQuestion,
              CustomColors.blue,
              Colors.white, () {
            RouteController.to.onTapNewQuestion();
          }),
        ),
      ),
    );
  }

  Widget get tagButtons {
    return GetBuilder<CommunityPageController>(builder: (controller) {
      return Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.separated(
                separatorBuilder: (BuildContext context, int index) {
                  return const SizedBox(width: 10);
                },
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                itemCount: controller.communityItems.isNotEmpty
                    ? Constants.communityItemsCount
                    : 0,
                itemBuilder: (BuildContext context, int index) {
                  final tagTitle = index == 0
                      ? Strings.seeAllTabTitle
                      : controller.communityItems[index - 1].tag.name;

                  return Stack(
                    alignment: Alignment.topRight,
                    children: [
                      if (index > 0 &&
                          controller.communityItems[index - 1].hasNew!)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Image.asset(
                            'assets/images/new_icon.png',
                            width: 16,
                            height: 16,
                          ),
                        ),
                      AnimatedOpacity(
                        opacity:
                            index == controller.selectedTagIndex ? 1.0 : 0.5,
                        duration: animationDuration,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: TextButton(
                            child: Text(
                              tagTitle,
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.white),
                            ),
                            onPressed: () async {
                              controller.selectedTagIndex = index;
                              if (index > 0) {
                                controller.communityItems[index - 1].hasNew =
                                    false;
                              }
                              controller.update();
                              _fetchQuestions();
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                }),
          ),
        ],
      );
    });
  }

  Widget get questionListView {
    return Expanded(
      child: Container(
        color: Colors.white,
        child: NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification scroll) {
            CommunityPageController.to.handleScrollEvent(scroll: scroll);
            return true;
          },
          child: GetBuilder<CommunityPageController>(builder: (controller) {
            return RefreshIndicator(
              backgroundColor: CustomColors.softPink,
              color: Colors.white,
              displacement: 10,
              onRefresh: () async {
                if (controller.selectedTagIndex == 0) {
                  controller.fetchAllQuestions();
                } else {
                  controller.fetchQuestionsByTag();
                }
              },
              child: controller.questions.isEmpty
                  ? SharedWidgets.rotatingBallActivityIndicator
                  : ListView.builder(
                      itemCount: controller.questions.length,
                      itemBuilder: (BuildContext context, int index) {
                        return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => QuestionPage(
                                          index: index,
                                          triggeredFrom:
                                              TriggeredFrom.community,
                                          question: controller.questions[index],
                                        )),
                              );
                            },
                            behavior: HitTestBehavior.opaque,
                            child: QuestionListItem(
                              question: controller.questions[index],
                            ));
                      }),
            );
          }),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    CommunityPageController.to.fetchTagItems();
    _fetchQuestions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.blue,
      appBar: SharedWidgets.appBar(context),
      body: Column(
        children: [postingButtonContainer, tagButtons, questionListView],
      ),
    );
  }

  void _fetchQuestions() {
    if (CommunityPageController.to.selectedTagIndex == 0) {
      CommunityPageController.to.fetchAllQuestions();
    } else {
      CommunityPageController.to.fetchQuestionsByTag();
    }
  }
}
