import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import '../../../strings.dart';
import '../../shared_widgets.dart';


class GridViewItem extends StatefulWidget {
  final String imageUrl;

  const GridViewItem({
    Key? key,
    required this.imageUrl,
  }) : super(key: key);

  @override
  State<GridViewItem> createState() => _GridViewItemState();
}

class _GridViewItemState extends State<GridViewItem> {
  final _width = (Get.width - 2) / 3;
  final _height = ((Get.width - 2) / 3) * 1.5;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _width,
      height: _height,
      child: CachedNetworkImage(
          imageUrl: widget.imageUrl,
          fit: BoxFit.cover,
          width: _width,
          height: _height,
          errorWidget: (_, __, ___) {
            return SharedWidgets.errorImage(
                imageSize: 30,
                message: Strings.error + '\nURL : ${widget.imageUrl}');
          },
          progressIndicatorBuilder: (_, __, ___) {
            return SharedWidgets.imagePlaceholder(size: 50);
          }),
    );
  }
}
