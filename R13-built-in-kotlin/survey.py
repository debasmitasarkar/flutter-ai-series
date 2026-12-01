"""Lists every plugin's android/build.gradle(.kts) in a Flutter app and how it applies Kotlin.
usage: python3 survey.py path/to/app   (after flutter pub get)  -> TSV on stdout"""
import json, os, re, sys

app = sys.argv[1]
cfg = json.load(open(os.path.join(app, '.dart_tool/package_config.json')))
print("package\tfile\tapplies_KGP\tbehind_a_check\tkotlinOptions\tcompilerOptions")
for p in cfg['packages']:
    root = p['rootUri'].replace('file://', '')
    android = os.path.join(root, 'android')
    if not os.path.isdir(android) or p['name'] in ('flutter', 'integration_test'):
        continue
    f = next((os.path.join(android, n) for n in ('build.gradle.kts', 'build.gradle')
              if os.path.exists(os.path.join(android, n))), None)
    if f is None:
        continue
    s = open(f).read()
    kgp = bool(re.search(r'kotlin-android|org\.jetbrains\.kotlin\.android|kotlin\("android"\)', s))
    check = bool(re.search(r'builtInKotlin|agpMajor|agpVersion|ANDROID_GRADLE_PLUGIN_VERSION', s))
    print(f"{p['name']}\t{os.path.basename(f)}\t{kgp}\t{check}\t{'kotlinOptions' in s}\t{'compilerOptions' in s}")
