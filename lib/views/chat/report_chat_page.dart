import 'dart:typed_data';
import 'package:flint/services/chat_service.dart';
import 'package:flint/theme/colors.dart';
import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/material.dart';
import '../../strings.dart';
import 'package:get/get.dart';


enum ChatType {
  plain,
  random,
}

class ReportChatPage extends StatefulWidget {
  final ChatType type;
  final Uint8List? screenshotData;
  final int reporteeId;

  const ReportChatPage({
    Key? key,
    required this.type,
    required this.screenshotData,
    required this.reporteeId,
  }) : super(key: key);

  @override
  State<ReportChatPage> createState() => _ReportChatPageState();
}

class _ReportChatPageState extends State<ReportChatPage> {
  bool _showActivityIndicator = false;

  static const buttonStyle = TextStyle(
    height: 1.3,
    color: Colors.white,
    fontSize: 17,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const titleStyle = TextStyle(
    color: Colors.black87,
    fontSize: 20,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );

  static const instructionStyle = TextStyle(
    color: Colors.black54,
    fontSize: 15,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w500,
  );


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.superLightGrey0,
      appBar: AppBar(
        backgroundColor: CustomColors.warning,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [SharedWidgets.closeButton(isWhite: true)],
        title: const Text(Strings.reportChat),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  const Text(
                    Strings.reportChatTitle,
                    style: titleStyle,
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    Strings.reportChatInstruction,
                    style: instructionStyle,
                  ),
                  const SizedBox(height: 15),
                  if (widget.screenshotData != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Image.memory(
                        widget.screenshotData!,
                        width: Get.width - 40,
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  const Spacer(),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                      backgroundColor: CustomColors.warning,
                      minimumSize: const Size.fromHeight(44),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/chat_report.png',
                          fit: BoxFit.fitWidth,
                          width: 25,
                        ),
                        const SizedBox(width: 10,),
                        const Text(
                          Strings.reportLong,
                          style: buttonStyle,
                        ),
                      ],
                    ),
                    onPressed: _onTapReport,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            if (_showActivityIndicator)
              SharedWidgets.rotatingBallActivityIndicator
          ],
        ),
      ),
    );
  }

  void _onTapReport() async {
    if (_showActivityIndicator || widget.screenshotData == null) return;
    setState(() => _showActivityIndicator = true);

    final url = await ChatService.to.uploadImage(widget.screenshotData!);
    final success = await ChatService.to.reportChat(
      type: widget.type.name.toUpperCase(),
      reporteeId: widget.reporteeId,
      imageUrl: url,
    );

    if (success) {
      SharedWidgets.showSnackBar(Strings.reportComplete, Strings.reportCompleteContent);
      Navigator.of(context).pop();
    } else {
      setState(() => _showActivityIndicator = false);
    }
  }
}
