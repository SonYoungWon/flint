import 'package:flint/views/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class WebViewPage extends StatefulWidget {
  final String? title;
  final String url;

  const WebViewPage({
    Key? key,
    this.title,
    required this.url,
  }) : super(key: key);

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  String _urlModified = '';
  bool _showActivityIndicator = true;

  InAppWebViewGroupOptions options = InAppWebViewGroupOptions(
      crossPlatform: InAppWebViewOptions(
    transparentBackground: true,
    // TODO: comment out below two lines when publish
    // clearCache: true,
    // cacheEnabled: false,
  ));

  @override
  void initState() {
    super.initState();
    _urlModified = widget.url;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
            widget.title ?? '',
            style: SharedWidgets.pageTitleStyle,
          ),
          flexibleSpace:
              Container(decoration: SharedWidgets.gradientDecoration),
          automaticallyImplyLeading: false,
          elevation: 0,
          actions: [SharedWidgets.closeButton(isWhite: true)]),
      body: SafeArea(
        child: Stack(
          children: [
            InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(_urlModified)),
              initialOptions: options,
              onProgressChanged: (controller, progress) {
                if (progress > 90) {
                  setState(() => _showActivityIndicator = false);
                }
              },
            ),
            if (_showActivityIndicator)
              SharedWidgets.rotatingBallActivityIndicator
          ],
        ),
      ),
    );
  }
}
