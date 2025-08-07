import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flint/controllers/talk_page_controller.dart';
import 'package:flutter/material.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:get/get.dart';
import "package:collection/collection.dart";


class WaitingBackground extends StatelessWidget {
  const WaitingBackground({Key? key}) : super(key: key);

  static const int avatarCount = 8;
  static const int animationDuration = 40;
  static const double rectHeight = 300;


  Widget avatarImage({required String url, required double size}) {
    return CircleAvatar(
      backgroundColor: Colors.transparent,
      radius: size / 2,
      child: ClipOval(
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            width: size,
            height: size,
            errorWidget: (_, __, ___) {
              return Container();
            },
          ),
        ),
      ),
    );
  }

  Widget firstRect({required List<String> urls}) {
    final screenWidth = Get.width;

    return SizedBox(
      width: Get.width,
      height: rectHeight,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: avatarImage(url: urls[0], size: 70),
          ),
          Positioned(
            left: screenWidth / 8,
            top: 200,
            child: avatarImage(url: urls[1], size: 55),
          ),
          Positioned(
            left: screenWidth / 6,
            top: 110,
            child: avatarImage(url: urls[2], size: 55),
          ),
          Positioned(
            left: screenWidth / 3,
            top: 230,
            child: avatarImage(url: urls[3], size: 65),
          ),
          Positioned(
            left: screenWidth / 2.8,
            top: 20,
            child: avatarImage(url: urls[4], size: 70),
          ),
          Positioned(
            left: screenWidth / 2.1,
            top: 140,
            child: avatarImage(url: urls[5], size: 55),
          ),
          Positioned(
            left: screenWidth / 1.4,
            top: 180,
            child: avatarImage(url: urls[6], size: 70),
          ),
          Positioned(
            left: screenWidth / 1.3,
            top: 20,
            child: avatarImage(url: urls[7], size: 55),
          ),
        ],
      ),
    );
  }

  Widget secondRect({required List<String> urls}) {
    final screenWidth = Get.width;

    return SizedBox(
      width: Get.width,
      height: rectHeight,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: avatarImage(url: urls[0], size: 70),
          ),
          Positioned(
            left: screenWidth / 8,
            top: 200,
            child: avatarImage(url: urls[1], size: 55),
          ),
          Positioned(
            left: screenWidth / 6,
            top: 110,
            child: avatarImage(url: urls[2], size: 55),
          ),
          Positioned(
            left: screenWidth / 3,
            top: 230,
            child: avatarImage(url: urls[3], size: 65),
          ),
          Positioned(
            left: screenWidth / 2.8,
            top: 20,
            child: avatarImage(url: urls[4], size: 70),
          ),
          Positioned(
            left: screenWidth / 2.1,
            top: 140,
            child: avatarImage(url: urls[5], size: 55),
          ),
          Positioned(
            left: screenWidth / 1.4,
            top: 180,
            child: avatarImage(url: urls[6], size: 70),
          ),
          Positioned(
            left: screenWidth / 1.3,
            top: 20,
            child: avatarImage(url: urls[7], size: 55),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return FutureBuilder<List<String>>(
        future: TalkPageController.to.fetchRandomProfileImages(count: avatarCount * 2),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done
              && snapshot.hasData
              && snapshot.data!.isNotEmpty) {

            final slices = snapshot.data!.slices(avatarCount);

            final playTween = MovieTween()
              ..tween('x', Tween(begin: 0.0, end: -screenWidth),
                  duration: const Duration(seconds: animationDuration ~/ 2));

            final loopTween = MovieTween()
              ..tween('x', Tween(begin: screenWidth, end: -screenWidth),
                  duration: const Duration(seconds: animationDuration));

            final playBoard = CustomAnimationBuilder<Movie>(
              tween: playTween,
              duration: playTween.duration,
              control: Control.play,
              builder: (BuildContext context, value, Widget? child)
              {
                return Transform.translate(
                  offset: Offset(value.get('x'), 0),
                  child: secondRect(urls: slices.last),
                );
              },
            );

            final loopBoardFirst = CustomAnimationBuilder<Movie>(
              tween: loopTween,
              duration: loopTween.duration,
              control: Control.loop,
              builder: (BuildContext context, value, Widget? child)
              {
                return Transform.translate(
                  offset: Offset(value.get('x'), 0),
                  child: firstRect(urls: slices.first),
                );
              },
            );

            final loopBoardSecond = CustomAnimationBuilder<Movie>(
              tween: loopTween,
              duration: loopTween.duration,
              delay: const Duration(seconds: animationDuration ~/ 2),
              control: Control.loop,
              builder: (BuildContext context, value, Widget? child)
              {
                return Transform.translate(
                  offset: Offset(value.get('x'), 0),
                  child: secondRect(urls: slices.last),
                );
              },
            );

            return Stack(children: [playBoard, loopBoardFirst, loopBoardSecond]);
          }
          return Container();
        });
  }
}
