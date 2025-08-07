import 'package:flint/utilities.dart';
import 'package:flutter/material.dart';
import '../../../models/data_model.dart';
import '../../../strings.dart';


class StoneLogItem extends StatelessWidget {
  static const titlePlaceholder = 'Title not found';
  final StoneLog stoneLog;
  final bool isGained;

  const StoneLogItem({
    Key? key,
    required this.stoneLog,
    required this.isGained
  }) : super(key: key);

  static const titleStyle = TextStyle(
    color: Colors.white,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const timeStyle = TextStyle(
    color: Colors.white60,
    fontSize: 12,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const amountStyle = TextStyle(
    color: Colors.white,
    fontSize: 14,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Image.asset(
            isGained
                ? 'assets/images/stone_gain.png'
                : 'assets/images/stone_lost.png',
            width: 27,
            height: 27,
            fit: BoxFit.cover,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stoneLog.title ?? titlePlaceholder,
                  style: titleStyle,
                  maxLines: 2,
                ),
                const SizedBox(height: 2),
                Text(
                    Utilities.dateTimeFormatter.format(DateTime.fromMillisecondsSinceEpoch(stoneLog.createdAt)),
                    style: timeStyle,
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(
              '${isGained ? '+' : ''}${stoneLog.amount.toString()} ${Strings.stone}',
              style: amountStyle
          ),
          const SizedBox(width: 5),
        ],
      ),
    );
  }
}
