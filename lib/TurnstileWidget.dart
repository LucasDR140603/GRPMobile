import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
class TurnstileWidget extends StatefulWidget {
  final String siteKey;
  final Function(String) onToken;
  const TurnstileWidget({super.key,required this.siteKey,required this.onToken});
  @override
  State<TurnstileWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<TurnstileWidget> {
  late InAppWebViewController webViewController;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child:InAppWebView(
        initialData: InAppWebViewInitialData(
          baseUrl: WebUri('http://10.0.2.2:8081'),
          data: '''
          <!DOCTYPE html>
          <html>
            <head>
              <meta name="viewport" content="width=device-width, initial-scale=1.0">
              <script src="https://challenges.cloudflare.com/turnstile/v0/api.js" async defer></script>
              <style>
                body{
                  margin:0;
                  padding:0;
                  overflow:hidden;
                }
                #cf-turnstile{
                  width:100%;
                  background-color:black
                }
              </style>
            </head>
            <body>
              <div
                id="cf-turnstile"
                class="cf-turnstile"
                data-sitekey="${widget.siteKey}"
                data-callback="onSuccess">
              </div>
              <script>
                function onSuccess(token){
                  window.flutter_inappwebview.callHandler(
                    'TurnstileFlutter',
                    token
                  );
                }
              </script>
            </body>
          </html>
          '''
        ),
        initialSettings: InAppWebViewSettings(
          javaScriptEnabled:true,
          domStorageEnabled: true,
          transparentBackground: true,
          //userAgent: "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36",
        ),
        onWebViewCreated: (controller){
          webViewController=controller;
          controller.addJavaScriptHandler(handlerName: 'TurnstileFlutter', callback: (args){
            final token=args[0];
            widget.onToken(token);
            return;
          });
        },
      ),
    );
  }
}