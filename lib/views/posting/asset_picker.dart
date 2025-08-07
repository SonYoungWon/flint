import 'dart:typed_data';

import 'package:flint/constants.dart' as Constants;
import 'package:flint/controllers/certify_page_controller.dart';
// service
import 'package:flint/controllers/media_controller.dart';
import 'package:flint/services/posting_service.dart';
import 'package:flint/theme/colors.dart';
// views
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:focus_detector/focus_detector.dart';
// packages
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:pinch_zoom/pinch_zoom.dart';

import '../../controllers/profile_image_controller.dart';
import '../../strings.dart';

enum TriggerPage { posting, profile, certify }

/// Only for AOS
class AssetPicker extends StatefulWidget {
  final TriggerPage triggerPage;

  const AssetPicker({
    Key? key,
    required this.triggerPage,
  }) : super(key: key);

  @override
  State<AssetPicker> createState() => _AssetPickerState();
}

class _AssetPickerState extends State<AssetPicker> {
  static const animationDuration = Duration(milliseconds: 200);
  static const double albumSelectorHeight = 30;

  final Size _previewSize =
      Size(Get.width, Get.height * Constants.pickerPreviewHeightRatio);

  late final aspectRatio = widget.triggerPage == TriggerPage.profile
      ? const CropAspectRatio(ratioX: 1.0, ratioY: 1.0)
      : null;

  bool _showActivityIndicator = false;
  bool _shouldRefresh = true;

  static const albumNameStyleUnselected = TextStyle(
    height: 1.1,
    color: Colors.white,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const albumNameStyleSelected = TextStyle(
    height: 1.1,
    color: Colors.black,
    fontSize: 13,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  Widget get photoViewer {
    return FutureBuilder<Uint8List?>(
      future: MediaController.to.selectedAsset?.originBytes,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData) {
          return PinchZoom(
            maxScale: 5.0,
            child: Image.memory(
              snapshot.data!,
              width: _previewSize.width,
              height: _previewSize.height,
            ),
          );
        }
        return SharedWidgets.rotatingBallActivityIndicator;
      },
    );
  }

  Widget get previewWindow {
    return SizedBox(
      width: _previewSize.width,
      height: _previewSize.height,
      child: GetBuilder<MediaController>(
        builder: (controller) {
          if (controller.selectedAsset == null) {
            return SharedWidgets.rotatingBallActivityIndicator;
          }
          return photoViewer;
        },
      ),
    );
  }

  Widget get albumSelector {
    return GetBuilder<MediaController>(builder: (controller) {
      return SizedBox(
        height: albumSelectorHeight,
        child: ListView.separated(
            separatorBuilder: (_, __) => const SizedBox(width: 7),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: controller.albums.length,
            itemBuilder: (BuildContext context, int index) {
              return GestureDetector(
                onTap: () => controller.onSelectAlbum(index),
                child: Container(
                    height: albumSelectorHeight,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(
                          Radius.circular(albumSelectorHeight / 2)),
                      border: Border.all(
                        color: Colors.white,
                        style: BorderStyle.solid,
                        width: 1.0,
                      ),
                      color: controller.selectedAlbumIndex != null &&
                              controller.selectedAlbumIndex == index
                          ? Colors.white
                          : Colors.transparent,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Center(
                        child: Text(controller.albums[index].name,
                            textAlign: TextAlign.center,
                            style: controller.selectedAlbumIndex != null &&
                                    controller.selectedAlbumIndex == index
                                ? albumNameStyleSelected
                                : albumNameStyleUnselected),
                      ),
                    )),
              );
            }),
      );
    });
  }

  Widget get assetItemsGridView {
    return GetBuilder<MediaController>(builder: (controller) {
      return NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scroll) {
          controller.handleScrollEvent(scroll);
          return true;
        },
        child: Expanded(
          child: GridView.builder(
              itemCount: controller.assetItems.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaController.crossAxisCount,
                  mainAxisSpacing: 1,
                  crossAxisSpacing: 1,
                  childAspectRatio: 1),
              itemBuilder: (_, index) {
                return controller.assetItems[index];
              }),
        ),
      );
    });
  }

  Widget get doneButton {
    return FloatingActionButton(
      backgroundColor: CustomColors.purpleDark,
      child: const Icon(Icons.done, color: Colors.white, size: 27),
      onPressed: () async {
        if (MediaController.to.selectedAsset == null) {
          SharedWidgets.showSnackBar(Strings.wait, Strings.assetNotSelected);
        } else {
          final file = await MediaController.to.selectedAsset?.file;
          if (file == null) {
            SharedWidgets.showSnackBar(Strings.error, 'Asset file not found');
            return;
          }

          MediaController.to
              .cropImage(
                  isProfile: widget.triggerPage == TriggerPage.profile,
                  path: file.path,
                  aspectRatio: aspectRatio)
              .then((cropped) async {
            if (cropped == null) {
              setState(() => _shouldRefresh = false);
            } else {
              final bytes = await cropped.readAsBytes();
              if (widget.triggerPage == TriggerPage.posting) {
                PostingService.to.imageBytes = bytes;
                PostingService.to.update();
              } else if (widget.triggerPage == TriggerPage.profile) {
                setState(() => _showActivityIndicator = true);
                final controller =
                    Get.put<ProfileImageController>(ProfileImageController());
                final key = await controller.uploadImage(imageBytes: bytes);
                setState(() => _showActivityIndicator = false);
                MediaController.to.uploadCompleteListener?.call(key);
              } else if (widget.triggerPage == TriggerPage.certify) {
                CertifyPageController.to.imageBytes = await file.readAsBytes();
                CertifyPageController.to.imagePath = file.path;
                CertifyPageController.to.update();
              }
              Get.back();
            }
          });
        }
      },
    );
  }

  Widget get backgroundDimmer {
    return AnimatedSwitcher(
      duration: animationDuration,
      child: _showActivityIndicator
          ? Container(color: Colors.black.withOpacity(0.5))
          : Container(),
    );
  }

  @override
  void dispose() {
    MediaController.to.reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusDetector(
      onFocusGained: () {
        // Should do these steps in onFocusGained
        // since this view should update when CameraScreen shut down
        if (_shouldRefresh && !_showActivityIndicator) {
          MediaController.to.refreshAlbums();
        }
        setState(() => _shouldRefresh = true);
      },
      child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            actions: [SharedWidgets.closeButton(isWhite: true)],
          ),
          floatingActionButton: doneButton,
          body: Stack(
            children: [
              Column(
                children: [
                  previewWindow,
                  const SizedBox(height: 15),
                  albumSelector,
                  const SizedBox(height: 15),
                  assetItemsGridView
                ],
              ),
              backgroundDimmer,
              if (_showActivityIndicator)
                SharedWidgets.rotatingBallActivityIndicator
            ],
          )),
    );
  }
}
