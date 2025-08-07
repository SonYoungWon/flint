import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../strings.dart';
import '../theme/colors.dart';
import '../views/posting/asset_item.dart';
// packages
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:image_cropper/image_cropper.dart';


enum AccessRequestType {
  camera,
  /// iOS only
  photo,
}

typedef UploadCompleteListener = void Function(String key);

class MediaController extends GetxController {
  static MediaController get to => Get.find();
  static const didShowCameraGuideKey = 'didShowCameraGuide';
  static const int chunkSize = 200; // 50 lines
  static const crossAxisCount = 4;
  final thumbDimension = Get.width ~/ crossAxisCount;
  List<Widget> assetItems = [];
  bool isCameraAccessGranted = false;
  bool isPhotoAccessGranted = false;
  bool isStorageAccessGranted = false;
  AssetEntity? selectedAsset;
  UploadCompleteListener? uploadCompleteListener;
  int _currentPage = 0;
  int _nextPage = 0;
  List<AssetPathEntity> albums = [];
  int? selectedAlbumIndex;

  bool get isAllAccessGranted {
    if (Platform.isIOS) {
      return isCameraAccessGranted && isPhotoAccessGranted;
    } else {
      return isCameraAccessGranted;
    }
  }

  // Camera controls
  Future<void> savePhotoToGallery(Uint8List bytes) async {
    await ImageGallerySaver.saveImage(bytes, quality: 100);
  }

  void onDisplayCameraGuide() {
    GetStorage().write(didShowCameraGuideKey, true);
  }

  bool? get didShowCameraGuide {
    return GetStorage().read(didShowCameraGuideKey);
  }

  Future<Uint8List?> latestAssetThumbData() async {
    const int thumbSize = 128;
    final albums = await PhotoManager.getAssetPathList(
      onlyAll: true,
      type: RequestType.image,
    );
    if (albums.isEmpty) return null;
    final assets = await albums.first.getAssetListRange(start: 0, end: 1);
    if (assets.isEmpty) return null;
    return assets.first.thumbnailDataWithSize(const ThumbnailSize(thumbSize, thumbSize));
  }


  // AssetPicker controls

  // photo_picker package has no request option for video & image only
  // RequestType.all will include audio which is no needed
  // hence use this workaround to exclude audio assets
  FilterOptionGroup get _assetPickerFilterOption {
    const option = FilterOption(
        durationConstraint: DurationConstraint(max: Duration(milliseconds: 0))
    );
    return FilterOptionGroup()
      ..setOption(AssetType.audio, option);
  }

  Future<void> _fetchAlbums() async {
    albums = await PhotoManager.getAssetPathList(
        hasAll: true,
        type: RequestType.image,
    );

    albums.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    if (albums.isNotEmpty) selectedAlbumIndex = 0;
    update();
  }

  void refreshAlbums() async {
    await _fetchAlbums();
    selectedAsset = null;
    _currentPage = 0;
    _nextPage = 0;
    loadAssetItems(page: 0);
  }

  void loadAssetItems({required int page}) async {
    if (selectedAlbumIndex == null) return;

    if (page == 0) assetItems.clear();
    final assets = await albums[selectedAlbumIndex!].getAssetListPaged(page: page, size: chunkSize);
    _nextPage++;

    if (selectedAsset == null && assets.isNotEmpty) {
      onSelectItem(assets.first);
    }

    for (var asset in assets) {
      final item = GestureDetector(
        onTap: () => onSelectItem(asset),
        child: AssetItem(
            asset: asset,
            thumbDimension: thumbDimension
        ),
      );
      assetItems.add(item);
    }

    update();
  }

  void handleScrollEvent(ScrollNotification scroll) {
    if (assetItems.length % chunkSize > 0) return;
    if (scroll.metrics.pixels / scroll.metrics.maxScrollExtent < 0.85) return;

    if (_nextPage > _currentPage) {
      _currentPage = _nextPage;
      loadAssetItems(page: _nextPage);
    }
  }

  void onSelectAlbum(int index) {
    if (selectedAlbumIndex != null && index == selectedAlbumIndex) return;
    HapticFeedback.selectionClick();
    selectedAlbumIndex = index;
    selectedAsset = null;
    _currentPage = 0;
    _nextPage = 0;
    loadAssetItems(page: 0);
  }

  void reset() {
    selectedAsset = null;
    assetItems.clear();
    albums.clear();
  }

  void onSelectItem(AssetEntity asset) async {
    if (selectedAsset != null && selectedAsset == asset) return;
    selectedAsset = asset;
    update();
  }

  Future<String?> selectedAssetPath() async {
    if (selectedAsset == null) return null;

    String? path;
    if (Platform.isIOS) {
      try {
        path = await selectedAsset!.getMediaUrl();
      } catch (error) {
        debugPrint('selectedAssetPath() method Error : $error');
      }
    } else {
      final file = await selectedAsset!.file;
      path = file?.path;
    }

    return path;
  }

  Future<CroppedFile?> cropImage({required bool isProfile, required String path, CropAspectRatio? aspectRatio}) async {
    return ImageCropper().cropImage(
        sourcePath: path,
        aspectRatio: aspectRatio,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: Strings.editPageTitle,
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            showCropGrid: true,
            activeControlsWidgetColor: CustomColors.pink,
            lockAspectRatio: isProfile,
          ),
          IOSUiSettings(
            title: Strings.editPageTitle,
            doneButtonTitle: Strings.finish,
            cancelButtonTitle: Strings.cancel,
            aspectRatioLockEnabled: isProfile,
            resetAspectRatioEnabled: !isProfile,
          )
        ]);
  }

  // Auth control
  Future<void> updateAccessStatus() async {
    isCameraAccessGranted = await Permission.camera.status.isGranted;

    if (Platform.isIOS) {
      final status = await Permission.photos.status;
      isPhotoAccessGranted = status.isGranted || status.isLimited;
    }

    update();
  }

  Future<void> updatePhotosPermission() async {
    PermissionStatus? status;

    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt <= 32) {
        status = await Permission.storage.request();
      }  else {
        status = await Permission.photos.request();
      }
    } else if (Platform.isIOS) {
      status = await Permission.photos.request();
    }

    if (status == null) return;
    isPhotoAccessGranted = status.isGranted || status.isLimited;
  }

  Future<void> requestAccess({required AccessRequestType type}) async {
    switch (type) {
      case AccessRequestType.camera:
        final status = await Permission.camera.status;
        if (status.isDenied) {
          isCameraAccessGranted = await Permission.camera.request().isGranted;
          update();
        } else {
          openAppSettings();
        }
        break;

      case AccessRequestType.photo:
        final status = await Permission.photos.status;
        if (status.isDenied) {
          final status = await Permission.photos.request();
          isPhotoAccessGranted = status.isGranted || status.isLimited;
          update();
        } else {
          openAppSettings();
        }
        break;
    }
  }
}
