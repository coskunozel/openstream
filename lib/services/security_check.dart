import 'dart:io' show Platform;

import 'package:flutter/services.dart';

/// İSTEĞE BAĞLI, yalnızca UYARI veren modül (varsayılan: kapalı).
///
/// Cihazda trafik yakalama / APK düzenleme / uygulama klonlama araçları kurulu
/// mu diye bakar. Yalnızca Android'de çalışır. Bu liste istemci tarafında
/// çalıştığı ve kod açık kaynak olduğu için gerçek bir koruma DEĞİLDİR;
/// kolayca atlatılabilir. Sadece bilgilendirme amaçlıdır.
///
/// Not: Aynı paket adları AndroidManifest.xml içindeki <queries> bölümüne de
/// gerekir; `python3 setup.py` bunu bu listeden otomatik üretir.
class SecurityCheck {
  static const _channel = MethodChannel('org.openstream/security');

  static const suspiciousPackages = <String>[
    // Trafik yakalama / paket analizi
    'com.guoshi.httpcanary',
    'com.guoshi.httpcanary.premium',
    'com.httpcanary.pro',
    'com.reqable.android',
    'com.emanuelef.remote_capture', // PCAPdroid
    'com.egorovandreyrm.pcapremote',
    'com.minhui.networkcapture',
    'com.minhui.networkcapture.pro',
    'com.minhui.wifianalyzer',
    'com.realsignal.packetcapturepro',
    'com.Sniffer.frtparlak',
    'com.packagesniffer.frtparlak',
    'com.example.snifferapp',
    'com.anetcapture.mock',
    'com.evbadroid.ceromon',
    'com.evbadroid.proxymon',
    'com.evbadroid.wicapdemo',
    'com.ngocvb.network.monitoring',
    'com.orange.labs.draeneg',
    'com.vnet.tech',
    // APK düzenleme / klonlama / gizleme
    'com.apkeditorx.pro',
    'com.gmail.heagoo.apkeditor',
    'com.applisto.appcloner',
    'com.minusoneapp.modex',
    'com.tsng.hidemyapplist',
  ];

  static Future<List<String>> scan() async {
    if (!Platform.isAndroid) return const [];
    try {
      final r = await _channel.invokeListMethod<String>(
        'installedPackages',
        {'packages': suspiciousPackages},
      );
      return r ?? const [];
    } catch (_) {
      return const [];
    }
  }
}
