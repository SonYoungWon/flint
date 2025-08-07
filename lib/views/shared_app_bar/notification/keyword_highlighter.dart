import 'package:flutter/material.dart';


/// https://stackoverflow.com/questions/52917243/how-to-highlight-a-word-in-string-in-flutter-programmatically
class KeywordHighlighter extends StatelessWidget {
  final String? text;
  final String? keyword;
  final int? maxLines;
  final TextStyle style;
  final TextStyle highlightStyle;

  const KeywordHighlighter({
    Key? key,
    this.text,
    this.keyword,
    this.maxLines = 1000,
    required this.style,
    required this.highlightStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (text == null) {
      return Text(
          '',
          style: style,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis);
    }
    if (keyword == null || keyword!.isEmpty) {
      return Text(
          text!,
          style: style,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis);
    }

    final sourceText = text!.toLowerCase();
    final targetHighlight = keyword!.toLowerCase();

    List<TextSpan> spans = [];
    int start = 0;
    int indexOfHighlight;
    do {
      indexOfHighlight = sourceText.indexOf(targetHighlight, start);
      if (indexOfHighlight < 0) {
        // no highlight
        spans.add(_normalSpan(text!.substring(start)));
        break;
      }
      if (indexOfHighlight > start) {
        // normal text before highlight
        spans.add(_normalSpan(text!.substring(start, indexOfHighlight)));
      }
      start = indexOfHighlight + keyword!.length;
      spans.add(_highlightSpan(text!.substring(indexOfHighlight, start)));
    } while (true);

    return Text.rich(
        TextSpan(children: spans),
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis);
  }

  TextSpan _highlightSpan(String content) {
    return TextSpan(text: content, style: highlightStyle,);
  }

  TextSpan _normalSpan(String content) {
    return TextSpan(text: content, style: style);
  }
}