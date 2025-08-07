import 'package:carousel_slider/carousel_slider.dart';
import 'package:flint/views/tutorial/tutorial_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class TutorialPage extends StatefulWidget {
  const TutorialPage({Key? key}) : super(key: key);

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  static const animationDuration = Duration(milliseconds: 200);
  static const double viewportFraction = 0.9;
  static const double pageIndicatorSize = 6;
  final items = TutorialModel.tutorialSliderItems();
  int _currentSlideOrder = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: Colors.black.withOpacity(0.7)),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CarouselSlider(
              options: CarouselOptions(
                height: Get.height * 0.6,
                aspectRatio: 1.0,
                viewportFraction: viewportFraction,
                enlargeCenterPage: true,
                onPageChanged: (index, reason) {
                  setState(() => _currentSlideOrder = index);
                },
              ),
              items: items,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...items.map((item) {
                  return AnimatedContainer(
                    duration: animationDuration,
                    width: _currentSlideOrder == item.order
                        ? 20
                        : pageIndicatorSize,
                    height: pageIndicatorSize,
                    margin: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 3.0),
                    decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(
                            Radius.circular(pageIndicatorSize / 2)),
                        color: _currentSlideOrder == item.order
                            ? Colors.white
                            : Colors.white60),
                  );
                })
              ],
            )
          ],
        ),
      ],
    );
  }
}
