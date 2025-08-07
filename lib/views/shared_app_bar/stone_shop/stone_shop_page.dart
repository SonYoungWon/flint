import 'package:flint/services/iap_service.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/utilities.dart';
import 'package:flint/views/shared_app_bar/stone_shop/stone_log_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
// packages
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shimmer/shimmer.dart';

// services
import '../../../models/data_model.dart';
import '../../../strings.dart';
// UI
import '../../shared_widgets.dart';

class StoneShopPage extends StatefulWidget {
  const StoneShopPage({Key? key}) : super(key: key);

  @override
  _StoneShopPageState createState() => _StoneShopPageState();
}

class _StoneShopPageState extends State<StoneShopPage> {
  static const double sidePadding = 20;
  static const double bannerHeightRatio =
      0.265; // Only for placeholder, prevents jumpy load

  static const productTitleStyle = TextStyle(
    height: 1.2,
    color: Colors.black,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w600,
  );

  static const productTitleStyleWhite = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w600,
  );

  static const inventoryTitleStyle = TextStyle(
    color: Colors.black,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const priceTextStyle = TextStyle(
    height: 1.2,
    color: CustomColors.stonePurple,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w700,
  );

  static const discountRateStyle = TextStyle(
    height: 1.2,
    color: CustomColors.blue,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w700,
  );

  static const inventoryAmountStyle = TextStyle(
    height: 1.2,
    color: CustomColors.stonePurple,
    fontSize: 22,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const eventProductTitleStyle = TextStyle(
    color: Colors.black,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const eventProductInnerTitleStyle = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const countdownStyle = TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 15,
      color: Colors.white,
      fontWeight: FontWeight.w400);

  Widget get divider {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 15),
      child: Divider(color: Colors.white, height: 0),
    );
  }

  Widget get activityIndicator {
    return Obx(() => AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: IapService.to.showActivityIndicator.value
            ? SharedWidgets.rotatingBallActivityIndicator
            : Container()));
  }

  Widget get title {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: sidePadding),
      child:
          Text(Strings.stoneShopTitle, style: SharedWidgets.sectionTitleStyle),
    );
  }

  Widget get subtitle {
    return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: sidePadding),
        child: Text(Strings.stoneShopSubtitle,
            style: SharedWidgets.sectionSubtitleStyle));
  }

  Widget get availableStoneContainer {
    return Padding(
      padding:
          const EdgeInsets.symmetric(vertical: 10, horizontal: sidePadding),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.of(context).push(
            CupertinoPageRoute(
              fullscreenDialog: true,
              builder: (context) => const StoneLogPage(),
            ),
          );
        },
        child: Row(
          children: [
            Image.asset(
              'assets/images/stone.png',
              fit: BoxFit.fitWidth,
              width: 27,
            ),
            const SizedBox(width: 5),
            const Text(Strings.myStoneShort, style: inventoryTitleStyle),
            const SizedBox(width: 10),
            Obx(() => Text(
                Utilities.numberFormatter
                    .format(IapService.to.availableStone.value),
                style: inventoryAmountStyle)),
            const Spacer(),
            const SizedBox(
              height: 35,
              child: Padding(
                padding: EdgeInsets.only(left: 9, right: 3),
                child: Center(
                    child: Icon(
                  CupertinoIcons.chevron_forward,
                  size: 17,
                  color: Colors.black,
                )),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget get bannerPlaceholder {
    return Center(
      child: Shimmer.fromColors(
        baseColor: Colors.white60,
        highlightColor: Colors.white,
        period: const Duration(milliseconds: 2000),
        child: Image(
          image: const AssetImage('assets/images/banner_placeholder.png'),
          width: Get.width,
          height: Get.width * bannerHeightRatio,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget countdownTimer({int? endTime, void Function()? onEnd}) {
    return endTime == null
        ? Container()
        : CountdownTimer(
            onEnd: onEnd,
            endTime: endTime,
            widgetBuilder: (_, CurrentRemainingTime? time) {
              if (time == null) return const Text('');
              final days = time.days == null ? '0' : '${time.days}';
              final hours = time.hours == null ? '0' : '${time.hours}';
              final min = time.min == null ? '0' : '${time.min}';
              final sec = time.sec == null ? '0' : '${time.sec}';
              return Text(
                '$days${Strings.day} $hours${Strings.hour} $min${Strings.minute} $sec${Strings.second}',
                style: countdownStyle,
              );
            },
          );
  }

  Widget eventStoneButton(Map productInfo) {
    final ProductDetails detail = productInfo[IapService.productDetailsKey];
    final title = _removeAppNameFromProductTitle(detail.title);

    return Padding(
      padding:
          const EdgeInsets.symmetric(vertical: 10, horizontal: sidePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(Strings.eventProduct, style: eventProductTitleStyle),
          const Text(Strings.eventDescription,
              style: SharedWidgets.sectionSubtitleStyle),
          const SizedBox(height: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _purchase(productInfo),
            child: Container(
              height: 110,
              decoration: const BoxDecoration(
                color: CustomColors.stonePurple,
                borderRadius: BorderRadius.all(
                  Radius.circular(5.0),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(Strings.eventProductLong,
                            style: eventProductInnerTitleStyle),
                        const Spacer(),
                        countdownTimer(
                            endTime:
                                (productInfo[IapService.productKey] as Product)
                                    .expiredAt)
                      ],
                    ),
                    divider,
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/stone_white.png',
                          width: 25,
                          height: 25,
                          fit: BoxFit.cover,
                        ),
                        const SizedBox(width: 10),
                        Text(title, style: productTitleStyleWhite),
                        const Spacer(),
                        Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(
                              Radius.circular(20.0),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 13, vertical: 5),
                            child: Row(
                              children: [
                                Text(_discountRate(detail),
                                    style: discountRateStyle),
                                Text(detail.price, style: priceTextStyle),
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget stoneButton(Map productInfo) {
    final ProductDetails detail = productInfo[IapService.productDetailsKey];
    final title = _removeAppNameFromProductTitle(detail.title);
    final isBest = IapService.to.bestProductId != null &&
        IapService.to.bestProductId == detail.id;

    return Padding(
      padding:
          const EdgeInsets.symmetric(vertical: 10, horizontal: sidePadding),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTapStoneButton(productInfo),
        child: Stack(
          children: [
            Container(
              height: 55,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(
                  Radius.circular(5.0),
                ),
                border: Border.all(
                  color: isBest
                      ? CustomColors.stonePurple
                      : Colors.grey.withOpacity(0.5),
                  style: BorderStyle.solid,
                  width: isBest ? 2.0 : 1.0,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 17, right: 7),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/stone.png',
                      width: 25,
                      height: 25,
                      fit: BoxFit.cover,
                    ),
                    const SizedBox(width: 10),
                    Text(title, style: productTitleStyle),
                    const Spacer(),
                    Text(_discountRate(detail), style: discountRateStyle),
                    Text(detail.price, style: priceTextStyle),
                  ],
                ),
              ),
            ),
            if (isBest)
              ClipRRect(
                borderRadius:
                    const BorderRadius.only(topLeft: Radius.circular(5)),
                child: Image.asset(
                  'assets/images/best.png',
                  width: 31,
                  height: 31,
                  fit: BoxFit.fill,
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget get stoneButtons {
    return GetBuilder<IapService>(
        builder: (controller) => ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.productInfoList.length,
            scrollDirection: Axis.vertical,
            itemBuilder: (context, index) {
              if ((controller.productInfoList[index][IapService.productKey]
                      as Product)
                  .event) {
                return eventStoneButton(controller.productInfoList[index]);
              }
              return stoneButton(controller.productInfoList[index]);
            }));
  }

  @override
  void initState() {
    super.initState();
    IapService.to.checkAvailableStone();
    IapService.to.fetchProducts();
  }

  @override
  void dispose() {
    IapService.to.reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            elevation: 0,
            actions: [SharedWidgets.closeButton(isWhite: false)]),
        body: Stack(
          children: [
            SafeArea(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    subtitle,
                    const SizedBox(height: 10),
                    availableStoneContainer,
                    const SizedBox(height: 10),
                    stoneButtons,
                    const SizedBox(height: 20)
                  ],
                ),
              ),
            ),
            activityIndicator
          ],
        ));
  }

  void _onTapStoneButton(Map productInfo) async {
    if (IapService.to.showActivityIndicator.value) return;
    _purchase(productInfo);
  }

  void _purchase(Map productInfo) async {
    if (IapService.to.showActivityIndicator.value) return;
    HapticFeedback.selectionClick();
    final details = productInfo[IapService.productDetailsKey] as ProductDetails;
    await IapService.to.purchase(details);
  }

  String _removeAppNameFromProductTitle(String title) {
    final List<String> strings = title.split('(');
    return strings.isEmpty ? title : strings.first;
  }

  String _discountRate(ProductDetails productDetail) {
    if (IapService.to.baseUnitPrice == null ||
        IapService.to.baseProductId == productDetail.id) return '';
    final splits = productDetail.id.split('_');
    final stoneAmount = splits.first;
    final discountedUnitPrice =
        productDetail.rawPrice / double.parse(stoneAmount);
    final discountRate =
        100 - (100 * discountedUnitPrice / IapService.to.baseUnitPrice!);
    return discountRate > 0 ? '-${discountRate.toStringAsFixed(0)}%   ' : '';
  }
}
