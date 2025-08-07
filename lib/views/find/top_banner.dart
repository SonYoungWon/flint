import '../../controllers/find_page_controller.dart';
import '../../controllers/route_controller.dart';
import '../../models/data_model.dart';
import '../../services/user_info_service.dart';
import '../../strings.dart';
import '../shared_app_bar/my_page/certify_page.dart';
import '../shared_widgets.dart';
import '../tutorial/tutorial_page.dart';
import '../web_view_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flint/constants.dart' as Constants;
import 'package:flint/services/event_service.dart';


class TopBanner extends StatefulWidget {
  const TopBanner({Key? key}) : super(key: key);

  @override
  State<TopBanner> createState() => _TopBannerState();
}

class _TopBannerState extends State<TopBanner> {
  static const animationDuration = Duration(milliseconds: 200);
  static const double bannerRatio = 242/1007;
  static const double pageIndicatorSize = 6;
  late final double _bannerHeight = Get.width * bannerRatio;
  /// Value of Banner.listOrder
  int _currentListOrder = 0;

  Widget get bannerPlaceholder {
    return Center(
      child: Shimmer.fromColors(
        baseColor: Colors.white60,
        highlightColor: Colors.white,
        period: const Duration(milliseconds: 2000),
        child: Image(
          image: const AssetImage('assets/images/banner_placeholder.png'),
          width: Get.width,
          height: _bannerHeight,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FindPageController>(
        builder: (controller) => AnimatedSwitcher(
          duration: animationDuration,
          child: controller.banners.isEmpty
              ? Image.asset(
            'assets/images/banner_placeholder.png',
            fit: BoxFit.cover,
            width: Get.width,
            height: _bannerHeight,
          )
              : SizedBox(
            width: Get.width,
            height: _bannerHeight,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                CarouselSlider(
                  options: CarouselOptions(
                    height: _bannerHeight,
                    viewportFraction: 1.0,
                    autoPlay: true,
                    autoPlayInterval: const Duration(seconds: 5),
                    onPageChanged: (index, _) {
                      setState(() {
                        _currentListOrder = controller.banners[index].listOrder;
                      });
                    },
                  ),
                  items: controller.banners.map((banner) {
                    return GestureDetector(
                      onTap: () => _onTapBanner(banner),
                      child: CachedNetworkImage(
                          imageUrl: banner.image,
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.bottomCenter,
                          width: Get.width,
                          height: _bannerHeight,
                          errorWidget: (_, __, ___) {
                            return SharedWidgets.errorImage(
                                imageSize: 40,
                                message: Strings.imageLoadingFailed + '\nURL : ${banner.image}');
                          },
                          progressIndicatorBuilder: (context, url, downloadProgress) {
                            return bannerPlaceholder;
                          }),
                    );
                  }).toList(),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ...controller.banners.map((banner) {
                        return AnimatedContainer(
                          duration: animationDuration,
                          width: _currentListOrder == banner.listOrder
                              ? 20
                              : pageIndicatorSize,
                          height: pageIndicatorSize,
                          margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 3.0),
                          decoration: BoxDecoration(
                              borderRadius: const BorderRadius.all(Radius.circular(pageIndicatorSize / 2)),
                              color: _currentListOrder == banner.listOrder
                                  ? Colors.white
                                  : Colors.white60),
                        );
                      })
                    ],
                  ),
                )
              ],
            ),
          ),
        ));
  }

  void _onTapBanner(FindPageBanner banner) {
    if (banner.intent == TopBannerIntent.WEBVIEW.name) {
      Navigator.of(context).push(
        CupertinoPageRoute(
          fullscreenDialog: true,
          builder: (context) => WebViewPage(url: banner.url ?? Constants.flintUrl),
        ),
      );
    } else if (banner.intent == TopBannerIntent.POST.name) {
      RouteController.to.onTapNewQuestion();
    } else if (banner.intent == TopBannerIntent.CERTIFY.name) {
      Navigator.of(context).push(
        CupertinoPageRoute(
          fullscreenDialog: true,
          builder: (context) => CertifyPage(
            isMine: true,
            userId: UserInfoService.to.user.value.id!,
            nickname: UserInfoService.to.user.value.nickname,
          ),
        ),
      );
    } else if (banner.intent == TopBannerIntent.TUTORIAL.name) {
      _presentTutorial();
    }
    
    EventService.to.logEvent(type: EventLogType.click_banner, params: {'bannerIntent' : banner.intent});
  }

  void _presentTutorial() {
    showDialog(
      context: context,
      useSafeArea: false,
      builder: (_) => const Material(
        type: MaterialType.transparency,
        child: TutorialPage(),
      ),
    );
  }
}
