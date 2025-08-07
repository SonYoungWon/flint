import 'dart:async';
import 'dart:io';
// UI
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flint/constants.dart' as Constants;
// Controllers
import '../models/data_model.dart';
import 'error_logger.dart';
import 'package:flint/services/retrofit_client.dart';
import 'package:flint/services/user_info_service.dart';
import 'package:flint/services/remote_config_service.dart';
import 'package:flint/services/event_service.dart';
// External packages
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../strings.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';


class IapService extends GetxController {
  static IapService get to => Get.find();

  static const productKey = 'product';
  static const productDetailsKey = 'productDetails';
  final availableStone = 0.obs;
  final showActivityIndicator = false.obs;
  final hasEvent = false.obs;
  final _retrofitClient = RetrofitClient(Dio());
  final _logger = Logger();
  final _iapInstance = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;
  List<Product> _products = [];
  List<Map> productInfoList = [];
  String? baseProductId;
  String? bestProductId;
  double? baseUnitPrice;


  Future<void> checkAvailableStone() async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchUserInfo(token).then((httpResponse) {
      _logger.i(httpResponse);
      availableStone.value = httpResponse.data.stone;
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'checkAvailableStone', obj: obj);
    });
  }

  /// Fetch Product list from server
  /// The Product.id should be same as the one set on the GCP and the AppStore Connect
  void fetchProducts() async {
    showActivityIndicator.value = true;
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.fetchProducts(token).then((httpResponse) async {
      _logger.i(httpResponse);
      _products.clear();
      _products = httpResponse.data;

      final productIds = httpResponse.data.map((product) => product.id).toSet();
      baseProductId = httpResponse.data.firstWhereOrNull((product) => product.basePrice)?.id;
      bestProductId = httpResponse.data.firstWhereOrNull((product) => product.bestSeller)?.id;
      await _queryProductDetails(productIds);
      showActivityIndicator.value = false;
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'fetchProducts', obj: obj);
      showActivityIndicator.value = false;
    });
  }

  /// Fetch ProductDetails from Platform
  /// and build map list combining Product with ProductDetails
  Future<void> _queryProductDetails(Set<String> productIds) async {
    final isAvailable = await InAppPurchase.instance.isAvailable();

    if (isAvailable) {
      final response = await InAppPurchase.instance.queryProductDetails(productIds);
      if (response.notFoundIDs.isNotEmpty) {
        debugPrint('Not found product ids: ${response.notFoundIDs}');
      }

      productInfoList.clear();
      for (final details in response.productDetails) {
        final found = _products.firstWhereOrNull((product) => details.id == product.id);
        if (found != null) {
          final map = {
            productKey : found,
            productDetailsKey : details
          };
          productInfoList.add(map);
        }
      }
      productInfoList.sort((a, b) => a[productKey].listOrder.compareTo(b[productKey].listOrder));

      final baseProductInfo = productInfoList.firstWhereOrNull((info) => info[productKey].basePrice);
      final baseStoneAmount = baseProductId?.split('_').first;
      baseUnitPrice = baseProductInfo?[productDetailsKey].rawPrice / double.parse(baseStoneAmount ?? '');

      update();
    } else {
      SharedWidgets.showSnackBar(Strings.error, Strings.storeNotAccessible);
    }
  }

  Future<void> purchase(ProductDetails details) async {
    showActivityIndicator.value = true;
    final param = PurchaseParam(productDetails: details);
    final hasIssue = RemoteConfigService.to.remoteConfig.getBool(Constants.hideTalkTabKey);
    if (!hasIssue) _iapInstance.buyConsumable(purchaseParam: param);
  }

  /// Verify with server
  Future<void> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    _retrofitClient.verifyPurchase(token, purchaseDetails.productID, null, purchaseDetails.verificationData.serverVerificationData).then((httpResponse) {
      _logger.i(httpResponse);
      if (httpResponse.response.statusCode == 200) {
        availableStone.value = httpResponse.data;
        _iapInstance.completePurchase(purchaseDetails);
        SharedWidgets.showSnackBar(Strings.success, Strings.purchaseSuccess);

        Map<dynamic, dynamic>? param;
        final found = productInfoList.firstWhereOrNull((productInfo) => (productInfo[productDetailsKey] as ProductDetails).id == purchaseDetails.productID);
        if (found != null) {
          final revenue = (found[productKey] as Product).price;
          param = {'af_revenue' : revenue};
        }
        
        if (purchaseDetails.productID.contains('event')) {
          EventService.to.logEvent(type: EventLogType.purchase_event, params: param);
        } else {
          EventService.to.logEvent(type: EventLogType.purchase, params: param);
        }

        // Fetch product again to refresh event product
        // This should be done after logging event since event product
        // will be removed right after purchase
        fetchProducts();
      }
      showActivityIndicator.value = false;
    }).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: '_verifyPurchase', obj: obj);
      showActivityIndicator.value = false;
    });
  }


  /// Inform server that user opened premium like from the target
  /// so that server can count 72 hours free open period
  void onPremiumProfileLookup({required int targetId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return;

    final httpResponse = await _retrofitClient.notifyPremiumOpen(token, targetId)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'onPremiumProfileLookup', obj: obj);
    });
    _logger.i(httpResponse);
  }

  /// Returns true if user already paid for the targetId
  Future<bool> hasPermission({required int targetId, required bool noFree}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return false;
    //debugPrint("token : $token | targetId : $targetId");
    final httpResponse = await _retrofitClient.didPaidForProfile(token, targetId, noFree)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'canLookupUserInfo', obj: obj);
    });

    _logger.i(httpResponse);
    return httpResponse.data;
  }

  void reset() {
    _products.clear();
    productInfoList.clear();
    showActivityIndicator.value = false;
  }

  Future<bool> consumeStoneForProfile({required int userId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return false;

    final httpResponse = await _retrofitClient.consumeStoneForProfile(token, userId)
        .catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'consumeStoneForProfile', obj: obj);
    });

    final stone = httpResponse.response.headers[UserInfoService.stoneKey]?.first;
    if (stone != null) {
      availableStone.value = int.parse(stone);
    }
    return httpResponse.response.statusCode == 200;
  }

  Future<bool> consumeStoneForAssortedProfile({required int userId}) async {
    final token = UserInfoService.to.findToken();
    if (token == null) return false;

    final httpResponse = await _retrofitClient.consumeStoneForAssortedProfile(token, userId).catchError((Object obj) {
      SharedWidgets.showServerErrorMessage(obj);
      ErrorLogger().logError(methodName: 'consumeStoneForAssortedProfile', obj: obj);
    });

    final stone = httpResponse.response.headers[UserInfoService.stoneKey]?.first;
    if (stone != null) {
      availableStone.value = int.parse(stone);
    }
    return httpResponse.response.statusCode == 200;
  }

  void _handlePurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) {
    purchaseDetailsList.forEach((PurchaseDetails purchaseDetails) async {

      // To consume restored items
      // https://github.com/flutter/flutter/issues/82645
      if (Platform.isAndroid) {
        final androidAddition = _iapInstance.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
        await androidAddition.consumePurchase(purchaseDetails);
      }

      if (purchaseDetails.status == PurchaseStatus.pending) {
        _iapInstance.completePurchase(purchaseDetails);
        debugPrint('Completed pending purchase : ${purchaseDetails.purchaseID}');
      } else {
        if (purchaseDetails.status == PurchaseStatus.canceled) {
          showActivityIndicator.value = false;
          SharedWidgets.showSnackBar(Strings.cancel, Strings.purchaseCanceled);
        } else if (purchaseDetails.status == PurchaseStatus.error) {
          showActivityIndicator.value = false;
          SharedWidgets.showSnackBar(Strings.error, Strings.purchaseFailed + (purchaseDetails.error?.message ?? 'Unknown reason'));
        } else if (purchaseDetails.status == PurchaseStatus.purchased) {
          _verifyPurchase(purchaseDetails);
        } else if (purchaseDetails.status == PurchaseStatus.restored && purchaseDetails.pendingCompletePurchase) {
          _verifyPurchase(purchaseDetails);
        }
      }
    });
  }

  void listenPurchaseStream() {
    _subscription = _iapInstance.purchaseStream.listen((purchaseDetailsList) {
      _handlePurchaseUpdate(purchaseDetailsList);
    }, onDone: () {
      _subscription.cancel();
    }, onError: (error) {
      debugPrint('error : $error');
    });
  }

  /// On AOS, purchaseStream does not emit pending purchase on launch.
  /// This is to make purchaseStream to emit any not completed purchases.
  /// https://github.com/flutter/flutter/issues/94011
  void restorePurchases() {
    Future.delayed(const Duration(seconds: 2), () async {
      await _iapInstance.restorePurchases();
    });
  }
}