import 'package:cached_network_image/cached_network_image.dart';
import 'package:flint/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinch_zoom/pinch_zoom.dart';

import '../../../strings.dart';
import '../../shared_widgets.dart';

class ImageZoomViewer extends StatelessWidget {
  static const _resetDuration = Duration(milliseconds: 100);

  final String url;

  const ImageZoomViewer({
    Key? key,
    required this.url,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.scaffoldBackgroundDark,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [SharedWidgets.closeButton(isWhite: true)],
      ),
      body: PinchZoom(
        // resetDuration: _resetDuration,
        maxScale: 3.0,
        child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.fitWidth,
            width: Get.width,
            errorWidget: (_, __, ___) {
              return SharedWidgets.errorImage(
                  imageSize: 70,
                  message: '${Strings.imageLoadingFailed}\nURL : $url');
            },
            progressIndicatorBuilder: (_, __, ___) {
              return SharedWidgets.imagePlaceholder(size: 100);
            }),
      ),
    );
  }
}
