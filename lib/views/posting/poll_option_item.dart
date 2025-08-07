import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../models/data_model.dart';
import '../../services/posting_service.dart';
import '../../strings.dart';
import 'package:flint/views/shared_widgets.dart';
import '../../theme/colors.dart';


class PollOptionItem extends StatefulWidget {
  final int index;
  final PollOption option;
  final PostingService controller;
  final bool editable;

  const PollOptionItem({
    Key? key,
    required this.index,
    required this.option,
    required this.controller,
    required this.editable,
  }) : super(key: key);

  @override
  State<PollOptionItem> createState() => _PollOptionItemState();
}

class _PollOptionItemState extends State<PollOptionItem> {
  static const int _maxTitleLength = 30;
  final _titleController = TextEditingController();
  bool _focused = false;

  static const counterTextStylePlain = TextStyle(
    height: 1.1,
    color: Colors.grey,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );

  static const counterTextStyleWarning = TextStyle(
    height: 1.1,
    color: Colors.red,
    fontSize: 11,
    fontFamily: 'NotoSansKR',
    fontWeight: FontWeight.w400,
  );


  @override
  void initState() {
    super.initState();
    if (widget.option.title != null) {
      _titleController.text = widget.option.title!;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: TextField(
        enabled: widget.editable,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.only(left: 20, top: 15, bottom: 15),
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: ' ' + Strings.pollOptionHint,
          hintStyle: SharedWidgets.hintTextStyle,
          suffixIconConstraints: const BoxConstraints(maxWidth: 50),
          suffixIcon: AnimatedOpacity(
            opacity: _focused && _titleController.text.isNotEmpty ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: IconButton(
              icon: const Icon(
                CupertinoIcons.clear_circled_solid,
                size: 20,
                color: Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  _titleController.clear();
                  widget.option.title = null;
                });
              },
            ),
          ),
        ),
        controller: _titleController,
        maxLines: null,
        maxLength: _maxTitleLength,
        style: SharedWidgets.textFieldStyle,
        cursorColor: CustomColors.blue,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (text) {
          setState(() {});
          widget.option.title = text;
        },
        buildCounter: (_, {required int currentLength, maxLength, required isFocused}) {
          return widget.editable ? Padding(
            padding: const EdgeInsets.only(left: 0, right: 20),
            child: SizedBox(
              height: 30,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => widget.controller.removePollOption(widget.index),
                    child: SizedBox(
                      width: 60,
                      height: 30,
                      child: Row(
                        children: const [
                          Icon(
                            CupertinoIcons.trash,
                            size: 18,
                            color: Colors.grey,
                          ),
                          SizedBox(width: 5),
                          Text(
                            Strings.deleteShort,
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey),
                          )
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                        height: 20,
                        child: Center(
                          child: Text(
                              currentLength.toString() + '/' + (maxLength.toString()),
                              style: currentLength < _maxTitleLength
                                  ? counterTextStylePlain
                                  : counterTextStyleWarning),
                        )),
                ],
              ),
            ),
          ) : Container();
          },
      ),
    );
  }
}
