import 'package:flutter/material.dart';
import '../../services/user_info_service.dart';
import '../../../strings.dart';
import '../../theme/colors.dart';


class CertMarkReactive extends StatefulWidget {
  final int userId;

  const CertMarkReactive({
    Key? key,
    required this.userId
  }) : super(key: key);

  @override
  State<CertMarkReactive> createState() => _CertMarkReactiveState();
}

class _CertMarkReactiveState extends State<CertMarkReactive> {
  late final Future<int> future = UserInfoService.to.certifiedItemsCount(userId: widget.userId);

  static const textStyle = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int?>(
      future: future,
      builder: (context, snapshot) {
        final count = snapshot.hasData ? snapshot.data : 0;
        return count != null && count > 0
            ? Container(
            height: 18,
            decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                color: CustomColors.burgundy),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Row(
                children: const [
                  Icon(
                    Icons.star,
                    size: 13,
                    color: Colors.white,
                  ),
                  SizedBox(width: 1),
                  Text(
                    Strings.certification,
                    textAlign: TextAlign.center,
                    style: textStyle,
                  ),
                ],
              ),
            ))
            : Container();
      },
    );
  }
}

class CertMarkStatic extends StatelessWidget {
  const CertMarkStatic({Key? key}) : super(key: key);

  static const textStyle = TextStyle(
    height: 1.2,
    color: Colors.white,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
        height: 18,
        decoration: const BoxDecoration(
            color: CustomColors.certMarkPink,
            borderRadius: BorderRadius.all(Radius.circular(12))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7),
          child: Row(
            children: const [
              Icon(
                  Icons.star,
                  size: 13,
                  color: Colors.white),
              SizedBox(width: 1),
              Text(Strings.certification,
                  textAlign: TextAlign.center,
                  style: textStyle)
            ],
          ),
        ));
  }
}

