import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flint/controllers/media_controller.dart';
import 'package:photo_manager/photo_manager.dart';
import 'dart:typed_data';


class AssetItem extends StatelessWidget {
  static const double selectedOpacity = 0.6;
  final AssetEntity asset;
  final int thumbDimension;

  const AssetItem({
    Key? key,
    required this.asset,
    required this.thumbDimension
  }) : super(key: key);


  Widget get thumbnailImage {
    return FutureBuilder<Uint8List?>(
      future: asset.thumbnailDataWithSize(ThumbnailSize(thumbDimension * 3, thumbDimension * 3)),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
          return Positioned.fill(
            child: Image.memory(
              snapshot.data!,
              fit: BoxFit.cover,
            ),
          );
        }

        return const Center(
            child: Icon(
              CupertinoIcons.photo,
              color: Colors.white,
              size: 26,
            )
        );
      },
    );
  }

  Widget get selectionLayer {
    return GetBuilder<MediaController>(
      builder: (controller) => Visibility(
        visible: controller.selectedAsset == asset,
        child: Container(
          color: Colors.white.withOpacity(selectedOpacity),
        ),
      ),
    );
  }

  Widget get durationText {
    return Positioned(
      right: 3,
      bottom: 2,
      child: Text(_durationString(asset.videoDuration),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w500,
          )),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        thumbnailImage,
        selectionLayer,
        if (asset.type == AssetType.video)
          durationText,
      ],
    );
  }

  String _durationString(Duration duration) {
    String durationString = '';

    final min = duration.inMinutes.remainder(60);
    if (min > 0) {
      durationString += '$min';
      durationString += 'm';
    }
    durationString += '${duration.inSeconds.remainder(60)}';
    return durationString += 's';
  }
}