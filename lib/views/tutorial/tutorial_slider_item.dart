import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../theme/colors.dart';


class TutorialSliderItem extends StatelessWidget {
  final int order;
  final String title;
  final String subtitle;
  final String description;
  final String assetName;

  const TutorialSliderItem({
    Key? key,
    required this.order,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.assetName,
  }) : super(key: key);


  static const titleStyle = TextStyle(
    color: CustomColors.blue,
    fontSize: 19,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const subtitleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 19,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const descriptionStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(10))),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10), // Image border
                      child: Image.asset(
                        assetName,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Text(
                    title,
                    style: titleStyle,
                  ),
                  Text(
                    subtitle,
                    style: subtitleStyle,
                  ),
                  Text(
                    description,
                    style: descriptionStyle,
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: IconButton(
                iconSize: 22,
                color: CustomColors.greyDark,
                icon: const Icon(
                    CupertinoIcons.xmark_circle_fill),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
