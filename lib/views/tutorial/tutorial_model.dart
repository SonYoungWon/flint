import 'package:flint/views/tutorial/tutorial_slider_item.dart';
import '../../strings.dart';


class TutorialModel {
  static List<TutorialSliderItem> tutorialSliderItems() {
    return const [
      TutorialSliderItem(
        order: 0,
        title: Strings.find,
        subtitle: Strings.tutorialSubtitle1,
        description: Strings.tutorialDescription1,
        assetName: 'assets/images/tutorial_1.png',
      ),
      TutorialSliderItem(
        order: 1,
        title: Strings.community,
        subtitle: Strings.tutorialSubtitle2,
        description: Strings.tutorialDescription2,
        assetName: 'assets/images/tutorial_2.png',
      ),
      TutorialSliderItem(
        order: 2,
        title: Strings.like,
        subtitle: Strings.tutorialSubtitle3,
        description: Strings.tutorialDescription3,
        assetName: 'assets/images/tutorial_3.png',
      ),
      TutorialSliderItem(
        order: 3,
        title: Strings.chat,
        subtitle: Strings.tutorialSubtitle4,
        description: Strings.tutorialDescription4,
        assetName: 'assets/images/tutorial_4.png',
      ),
      TutorialSliderItem(
        order: 4,
        title: Strings.myPage,
        subtitle: Strings.tutorialSubtitle5,
        description: Strings.tutorialDescription5,
        assetName: 'assets/images/tutorial_5.png',
      ),
    ];
  }
}