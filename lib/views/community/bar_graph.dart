import 'package:flutter/material.dart';
import '../../models/data_model.dart';
import '../../strings.dart';
import '../../theme/colors.dart';
import 'package:get/get.dart';
import '../../services/user_info_service.dart';


class BarGraph extends StatelessWidget {
  static const double sidePadding = 20;
  final int index;
  final int total;          /// Total vote count
  final int highestCount;   /// Most popular option's count
  final PollOption option;
  final bool hideResult;

  const BarGraph({
    Key? key,
    required this.index,
    required this.total,
    required this.highestCount,
    required this.option,
    required this.hideResult,
  }) : super(key: key);

  static const titleStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const countStyle = TextStyle(
    color: CustomColors.greyDark,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${index + 1}. ${option.title}',
          style: titleStyle,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: CustomColors.superLightGrey0),
                height: 7,
                width: Get.width - sidePadding * 2,
              ),
              if (!hideResult)
                Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      // hasMe has wrong value...
                      //color: option.hasMe ? CustomColors.blue : Colors.grey),
                      color: option.userIdList.contains(UserInfoService.to.user.value.id)
                          ? CustomColors.blue
                          : Colors.grey),
                  height: 7,
                  width: _barLength,
                ),
            ],
          ),
        ),
        hideResult
            ? const SizedBox(height: 20)
            : Text(
                '$_percent% (${option.count}${Strings.optionCountSuffix})',
                style: countStyle,
              ),
      ],
    );
  }

  double get _barLength {
    if (total == 0 || option.count == 0) return 0;
    final fullLength = Get.width - sidePadding * 2;
    return fullLength * option.count / highestCount;
  }

  int get _percent {
    if (total == 0 || option.count == 0) return 0;
    return option.count * 100 ~/ total;
  }
}
