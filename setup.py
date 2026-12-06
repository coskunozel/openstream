#!/usr/bin/env python3
"""Flutter platform klasörlerini üretir ve gerekli yamaları uygular.
Kullanım:  python3 setup.py     (Flutter SDK kurulu ve PATH'te olmalı)
"""
import pathlib, re, subprocess, sys

root = pathlib.Path(__file__).resolve().parent
win = sys.platform == "win32"

subprocess.check_call(
    ["flutter", "create", "--org", "org.openstream", "--project-name", "openstream",
     "--platforms=android,ios,windows", "."], cwd=root, shell=win)

# 1) Android: MainActivity (paket-adı kontrol kanalı)
acts = list(root.glob("android/app/src/main/kotlin/**/MainActivity.kt"))
if not acts:
    sys.exit("MainActivity.kt bulunamadı")
act = acts[0]
pkg = re.search(r"^package\s+([\w.]+)", act.read_text(), re.M).group(1)
tpl = (root / "overlay/MainActivity.kt.tpl").read_text().replace("{PKG}", pkg)
act.write_text(tpl)

# 2) Android: <queries> + HTTP (cleartext) yayınlar için izin
manifest = root / "android/app/src/main/AndroidManifest.xml"
m = manifest.read_text()
pkgs = re.findall(r"'(com\.[A-Za-z0-9_.]+)'",
                  (root / "lib/services/security_check.dart").read_text())
if "<queries>" in m:
    m = m.replace("<queries>", "<queries>" + "".join(
        f'\n        <package android:name="{p}" />' for p in pkgs), 1)
else:
    q = "    <queries>" + "".join(
        f'\n        <package android:name="{p}" />' for p in pkgs) + "\n    </queries>\n"
    m = m.replace("<application", q + "    <application", 1)
if "usesCleartextTraffic" not in m:
    m = m.replace("<application", '<application android:usesCleartextTraffic="true"', 1)
if "android.permission.INTERNET" not in m:
    m = m.replace("<application",
                  '<uses-permission android:name="android.permission.INTERNET" />\n    <application', 1)
manifest.write_text(m)

# 3) iOS: http:// akışlara izin (ATS)
plist = root / "ios/Runner/Info.plist"
p = plist.read_text()
if "NSAppTransportSecurity" not in p:
    i = p.rfind("</dict>")
    p = (p[:i] + "\t<key>NSAppTransportSecurity</key>\n\t<dict>\n"
         "\t\t<key>NSAllowsArbitraryLoads</key>\n\t\t<true/>\n\t</dict>\n" + p[i:])
    plist.write_text(p)

subprocess.check_call(["flutter", "pub", "get"], cwd=root, shell=win)
print("\nHazır. Çalıştır:  flutter run -d windows | android | ios")
