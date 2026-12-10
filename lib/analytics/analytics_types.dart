import 'package:mixpanel_flutter/mixpanel_flutter.dart';

typedef MixpanelInitFn = Future<Mixpanel> Function(
  String token, {
  required bool trackAutomaticEvents,
  Map<String, dynamic>? superProperties,
  String? serverURL,
});
