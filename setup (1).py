#!/usr/bin/env python3
"""Flutter platform klasorlerini uretir ve yamalari uygular."""
import pathlib, re, subprocess, sys

root = pathlib.Path(__file__).resolve().parent
win = sys.platform == "win32"


def run(cmd, check=True):
    print(">>", " ".join(cmd), flush=True)
    r = subprocess.run(cmd, cwd=root, shell=win)
    if check and r.returncode != 0:
        sys.exit(f"HATA: komut basarisiz oldu: {' '.join(cmd)}")
    return r.returncode


# 0) Gerekli dosyalar yuklenmis mi?
required = ["pubspec.yaml", "lib/main.dart", "lib/models/channel.dart",
            "lib/services/app_state.dart", "lib/services/demo_source.dart",
            "lib/services/playlist_parser.dart", "lib/services/security_check.dart",
            "lib/ui/home_page.dart", "lib/ui/player_page.dart", "lib/ui/sources_page.dart"]
missing = [f for f in required if not (root / f).exists()]
if missing:
    sys.exit("HATA: GitHub'a yuklenmeyen dosyalar var: " + ", ".join(missing))

KOTLIN = """package {PKG}

import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.openstream/security")
            .setMethodCallHandler { call, result ->
                if (call.method == "installedPackages") {
                    val pkgs = call.argument<List<String>>("packages") ?: emptyList()
                    val found = pkgs.filter {
                        try {
                            packageManager.getPackageInfo(it, 0)
                            true
                        } catch (e: PackageManager.NameNotFoundException) {
                            false
                        }
                    }
                    result.success(found)
                } else {
                    result.notImplemented()
                }
            }
    }
}
"""

# 1) Platform klasorlerini uret (paket indirmeyi ayri yapiyoruz)
run(["flutter", "create", "--no-pub", "--org", "org.openstream",
     "--project-name", "openstream", "--platforms=android,ios,windows", "."])

# Flutter'in otomatik koydugu ornek test bu uygulamaya uymaz; sil
wt = root / "test" / "widget_test.dart"
if wt.exists():
    wt.unlink()

# 2) Android: MainActivity
acts = list(root.glob("android/app/src/main/kotlin/**/MainActivity.kt")) + \
       list(root.glob("android/app/src/main/java/**/MainActivity.kt"))
if acts:
    act = acts[0]
    pkg = re.search(r"^package\s+([\w.]+)", act.read_text(), re.M).group(1)
    act.write_text(KOTLIN.replace("{PKG}", pkg))
else:
    print("UYARI: MainActivity bulunamadi; tarama modulu Android'de calismaz.")

# 3) Android manifest: <queries>, HTTP yayin izni, INTERNET
manifest = root / "android/app/src/main/AndroidManifest.xml"
m = manifest.read_text()
pkgs = re.findall(r"'(com\.[A-Za-z0-9_.]+)'",
                  (root / "lib/services/security_check.dart").read_text())
lines = "".join(f'\n        <package android:name="{p}" />' for p in pkgs)
if "<queries>" in m:
    m = m.replace("<queries>", "<queries>" + lines, 1)
else:
    m = m.replace("<application", "<queries>" + lines + "\n    </queries>\n    <application", 1)
if "usesCleartextTraffic" not in m:
    m = m.replace("<application", '<application android:usesCleartextTraffic="true"', 1)
if "android.permission.INTERNET" not in m:
    m = m.replace("<application",
                  '<uses-permission android:name="android.permission.INTERNET" />\n    <application', 1)
manifest.write_text(m)

# 4) iOS: http akislara izin
plist = root / "ios/Runner/Info.plist"
if plist.exists():
    p = plist.read_text()
    if "NSAppTransportSecurity" not in p:
        i = p.rfind("</dict>")
        p = (p[:i] + "\t<key>NSAppTransportSecurity</key>\n\t<dict>\n"
             "\t\t<key>NSAllowsArbitraryLoads</key>\n\t\t<true/>\n\t</dict>\n" + p[i:])
        plist.write_text(p)

# 5) Paketler (olmazsa surumleri yukselterek tekrar dene)
if run(["flutter", "pub", "get"], check=False) != 0:
    print("pub get basarisiz; paketler yukseltilip tekrar deneniyor...")
    run(["flutter", "pub", "upgrade", "--major-versions"])
    run(["flutter", "pub", "get"])

print("\nHazir.")
