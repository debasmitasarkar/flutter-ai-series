# R13: The two Gradle lines AGP 10 will delete

Code and logs for the article "The Two Gradle Lines AGP 10 Will Delete".
Measured on 2026-12-01 with Flutter 3.50.1 (AGP 9.3.1, Gradle 9.5.0, KGP 2.4.20, JDK 17), debug builds on a Mac.

`flutter create` on 3.50.1 writes `android.newDsl=false` and `android.builtInKotlin=false` into
`android/gradle.properties`. AGP says both "will be removed in version 10.0". These scripts build a project with and
without them.

## Files

| File | What it is |
|---|---|
| `try_flags.sh` | Builds any Flutter app's `android/` three ways (Flutter defaults, `builtInKotlin=true`, both opt-outs removed) and prints pass/fail and warning lines. Restores `gradle.properties` afterwards. |
| `per_plugin.sh` | Builds a `one_app/` Flutter app once per plugin with both opt-outs removed. Create it with `flutter create --platforms=android one_app`, remove the two flags from `one_app/android/gradle.properties`, copy `one_app/pubspec.yaml` to `one_app/pubspec.yaml.base`. Writes `results/per_plugin.tsv`. |
| `survey.py` | Lists how every plugin in an app applies Kotlin (`kotlin-android`, `kotlinOptions`, `compilerOptions`). |
| `old_plugin/build.gradle` | A plugin build file written the pre-AGP 9 way (`apply plugin: 'kotlin-android'`, `kotlinOptions`). |
| `fixed_plugin/build.gradle` | The same file after the Flutter guide's fix. |
| `results/` | Every log. `summary.txt` has exit code and seconds per build. |

## Results

| Build | Result |
|---|---|
| Fresh plugin template, Flutter defaults | builds; `flutter build` shows 0 warnings, Gradle prints 19 warning lines |
| Fresh template, both opt-outs removed | builds, 0 warning lines |
| Old plugin: defaults / builtInKotlin=true / no opt-outs | builds / fails / fails ("The 'org.jetbrains.kotlin.android' plugin is no longer required for Kotlin support since AGP 9.0.") |
| Fixed plugin: all three | builds |
| 25 popular plugins, defaults | builds, 53 warning lines, KGP applied to 28 projects |
| 25 popular plugins, builtInKotlin=true | builds, 21 warning lines |
| 25 popular plugins, no opt-outs, one per build | 24 of 25 build; audioplayers fails in its test plugin `de.mannodermaus.android-junit5` (legacy DSL, `BaseExtension` cast) |

Note on `results/survey.tsv`: its `applies_KGP` column is a text match. `firebase_core` matches because it mentions
`org.jetbrains.kotlin.android` in `plugins.withId(...)`; it doesn't apply the plugin. Six modules apply it, all behind
an AGP or `builtInKotlin` check.

The 25-plugin app also needed `compileSdk = 37` and core library desugaring (for flutter_local_notifications,
permission_handler_android and androidx.core 1.19.0). That is unrelated to Kotlin.

Sources: [Migrate to built-in Kotlin](https://developer.android.com/build/migrate-to-built-in-kotlin),
[AGP roadmap](https://developer.android.com/build/releases/gradle-plugin-roadmap),
[Flutter: migrate to built-in Kotlin](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin).
