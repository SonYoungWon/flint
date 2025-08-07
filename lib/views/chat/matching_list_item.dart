import 'package:cached_network_image/cached_network_image.dart';
import 'package:flint/models/data_model.dart';
import 'package:flutter/material.dart';
import '../widgets/cert_mark.dart';


typedef OnTapListener = void Function(int index);

class MatchingListItem extends StatelessWidget {
  static const double imageSize = 93;

  final int index;
  final FlintUser user;
  final String imageUrl;
  final OnTapListener onTapListener;

  const MatchingListItem({
    Key? key,
    required this.index,
    required this.user,
    required this.imageUrl,
    required this.onTapListener,
  }) : super(key: key);


  static const nicknameStyle = TextStyle(
    color: Colors.white,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const tagTextStyle = TextStyle(
    height: 1.0,
    color: Colors.white,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );


  Widget placeholderImage(FlintUser user) {
    return Image.asset(
      "assets/images/profile_placeholder.png",
      fit: BoxFit.cover,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              onTapListener(index);
            },
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      width: imageSize,
                      height: imageSize,
                      errorWidget: (_, __, ___) {
                        return placeholderImage(user);
                      },
                      progressIndicatorBuilder: (_, __, ___) {
                        return placeholderImage(user);
                      }),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: CertMarkReactive(userId: user.id!),
                )
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            user.nickname ?? '',
            style: nicknameStyle,
          )
        ],
      ),
    );
  }
}
