# Composition Coach

A phone photography app that helps people take better-composed photos. It overlays composition guides on the live camera view (rule of thirds, leading lines, etc.) and teaches the user how to spot and create opportunities to use each one, in the moment.

**One app, not two.** The teaching is baked into each guide (a one-line "what to look for" prompt when you activate it), not a separate learn-vs-shoot section. There's also a library screen with examples.

## Platform & build
- **Flutter** (Dart), targeting Android. Primary and only target device for now: a Google Pixel.
- Chosen over native Kotlin for easier pickup (coming from Python/web) and to keep iOS open later.

## Key architecture decision (SIGNED OFF 2026-06-28)
- **Overlay on top of the Google Camera app**, NOT a custom in-app camera. Reason: Pixel photo quality comes from Google's computational photography (HDR+, Night Sight), which third-party CameraX apps can't access. A custom camera would produce visibly worse photos. Overlaying on Google Camera keeps full quality.
- On Android this uses the "draw over other apps" permission (SYSTEM_ALERT_WINDOW).
- The guides are **proportional divisions of the frame** (thirds, phi grid, spiral, diagonals), so they align with Google Camera's preview as long as we match its aspect ratio. Verified in research: a claim that overlays "misrepresent" the golden ratio was refuted 3-0, so rendering grid/spiral overlays is legitimate.
- SIGNED OFF 2026-06-28: overlay-over-Google-Camera is the approach. First build validates it directly (a bare rule-of-thirds overlay floating over Google Camera) before building anything else — prove the risky part first.
- Mechanism: `flutter_overlay_window` plugin (system overlay window via SYSTEM_ALERT_WINDOW). It runs the overlay in a separate lightweight Flutter engine with some limits — this is the single riskiest piece, hence validate-first.
- App identity: org `com.sbmdjordan`, package `composition_coach` → applicationId `com.sbmdjordan.composition_coach` (changeable before any store publish).

## Content backbone
- `composition-frameworks.md` — the full reference: 12 frameworks, each with definition, how to spot it, how to create the shot, common mistake, and 3 example scenarios. Plus pairings, clashes, and teaching order. This is the source of truth for in-app copy.
- Built from a verified deep-research run (8 of 12 frameworks fact-checked against reputable photography-education sources; the other 4 — triangles, symmetry, fill the frame, rule of odds — written from craft knowledge, user decided no further research needed).

## Framework tiers (for the app's learning path)
- **Tier 1 (start here):** Rule of thirds, Leading lines (diagonals folded in as a subset)
- **Tier 2:** Negative space, Frame within a frame, Foreground/depth layering, Fill the frame, Rule of odds, Symmetry/reflection
- **Tier 3 (advanced/optional):** Triangles, Phi grid (golden ratio), Golden spiral
- Teach rule of thirds first (strongest research consensus). Present the golden-ratio family as optional tools, never as a "magic rule" — research is explicit that the phi/spiral mystique is overstated.

## Environment setup status (all done as of 2026-06-28)
- Flutter 3.44.4 at `C:\flutter` (on PATH).
- Android Studio (provides Java JBR at `C:\Program Files\Android\Android Studio\jbr`).
- Android SDK at `C:\Android\Sdk` (adb at `platform-tools\adb.exe`).
- NDK `28.2.13676358` at `C:\Android\Sdk\ndk\28.2.13676358` (see NDK blocker section below).
- Pixel: USB debugging enabled, detected by adb.

## Current status / Next steps (resume here) — updated 2026-06-29
**MILESTONE REACHED: full 12-guide app with teaching content + AI-generated example images.**

What's built and working:
- Overlay over Google Camera with all 12 composition guides (painters.dart, guide.dart)
- Home screen: guide selector, tier chip, spot one-liner, toggle overlay, learn-more button, calibration controls
- In-app calibration (up/down buttons shift the grid vertically, persisted via SharedPreferences, live-pushed to overlay)
- GuideDetailScreen: What it is / How to spot / How to create / Common mistake / Examples
- 36 AI-generated example images (3 per guide × 12 guides) via Higgsfield Soul API, bundled as APK assets (`assets/examples/{guide_id}_{1,2,3}.jpg`, 1280×720 JPEG)
- Generation script: `scripts/generate_examples.py` (skips already-generated, re-runnable)

Build/run commands:
- `$env:Path += ";C:\flutter\bin;C:\Android\Sdk\platform-tools"; $env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"`
- `& "C:\flutter\bin\flutter.bat" build apk --debug`
- `& "C:\Android\Sdk\platform-tools\adb.exe" install -r build\app\outputs\flutter-apk\app-debug.apk`

**Future improvement: regenerate example images.** The 36 Higgsfield images are functional but could be better (improved prompts, better composition illustration). Not urgent. Script is at `scripts/generate_examples.py` — delete any image file and re-run to regenerate just that one. Higgsfield API credits are separate from the app subscription (fund via cloud.higgsfield.ai).

**Open: app-switching friction.** Current flow = open our app → pick guide → toggle overlay → switch to Google Camera. PLANNED: small floating button on the overlay so guides can be switched without leaving the camera. BUT: the overlay must use `OverlayFlag.clickThrough` (so touches pass to Google Camera). A clickable button on the overlay would need `OverlayFlag.defaultFlag`, which blocks all touches including gesture nav — this is what caused the user to get stuck earlier. Options: (a) small strip at the screen edge that's outside the gesture nav zone; (b) accept the friction and add a notification/quick-settings tile shortcut instead.

## Hard platform constraint (decided 2026-06-28 — do not relitigate)
You cannot have BOTH (a) best Pixel photo quality AND (b) a grid integrated/perfectly-aligned inside the camera. Quality comes from Google Camera (HDR+/Night Sight), which third parties cannot enter or modify, and cannot perfectly align to. A toggle inside Google Camera's settings is IMPOSSIBLE for a third-party app.
- User chose to KEEP THE OVERLAY (protects full Pixel quality) and REJECTED an in-app custom camera (Option A) because lower photo quality "defeats the whole point" of a better-pictures app. Do not re-propose the in-app camera as the primary capture path.
- Best achievable: overlay floating on top + full quality underneath + calibrate-once alignment + floating controls. Not perfectly integrated, but as close as the platform allows.

## NDK blocker (the hard part — 2026-06-28)
Flutter 3.44 Android debug builds ALWAYS run a native CMake step (`:app:configureCMakeDebug[arm64-v8a]`) using Flutter's own `flutter_tools/gradle/src/main/scripts/CMakeLists.txt`, EVEN with no app/plugin native code. That step requires the real Android NDK `28.2.13676358` (aka r28c) with `ndk/28.2.13676358/build/cmake/android.toolchain.cmake` and the LLVM compilers.

Confirmed by 3 independent LLMs (Perplexity/Gemini/ChatGPT): there is NO supported flag to skip this for a pure-Dart app. These do NOT work (all tried and failed):
- deleting `ndkVersion = flutter.ndkVersion` from app/build.gradle.kts (Flutter re-injects it)
- faking `source.properties` (passes presence check, then CMake fails needing real compilers — `CMAKE_CXX_COMPILER not set`)
- skeleton/empty `android.toolchain.cmake` (CMake probes for the real compiler, fails)
- `flutter config --no-enable-native-assets` + `flutter clean` (task still runs)

ONLY fix: install the real NDK. `sdkmanager "ndk;28.2.13676358"` works but doesn't resume well on a bad connection. If interrupted, use a RESUMABLE downloader next time: `aria2c` or `curl -C -` on `https://dl.google.com/android/repository/android-ndk-r28c-windows.zip` (~713MB, then extract/rename the inner `android-ndk-r28c` folder to `C:\Android\Sdk\ndk\28.2.13676358`). Or copy the whole NDK folder from another machine over USB.

RESOLVED 2026-06-28: NDK `28.2.13676358` fully installed at `C:\Android\Sdk\ndk\28.2.13676358` (toolchain present). Build now passes the CMake step and produces the APK. No longer a blocker.

## Manifest gotcha (fixed 2026-06-28)
The overlay crashed on first run: `MissingForegroundServiceTypeException: Starting FGS without a type` (targetSDK 36 / Android 14+). `flutter_overlay_window`'s OverlayService is a foreground service and needs a typed FGS. FIX (already applied to `android/app/src/main/AndroidManifest.xml`): added perms `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, `WAKE_LOCK`, and gave the `<service>` `android:foregroundServiceType="specialUse"` plus a `<property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE" .../>` child. Copied from the plugin's own example manifest.

## Lessons learnt
- 2026-06-27 — Flutter Windows stable SDK zip is ~1.8GB, not ~600MB. Don't under-quote download sizes to the user. Verify with a HEAD request first.
- 2026-06-28 — Flutter 3.44 Android builds need the real NDK even for pure-Dart apps (CMake step is unavoidable). Don't waste cycles trying to fake/skip it. Install NDK first, then build.
- 2026-06-28 — `OverlayFlag.defaultFlag` blocks ALL touch input including gesture navigation (back/home/recents). ALWAYS use `OverlayFlag.clickThrough`. Any interactive controls must live in the main app, never on the overlay itself.
- 2026-06-28 — Grid calibration: in-app offset controls (SharedPreferences + shareData) are the right approach. Offset shifts both `kVfTop` and `kVfBottom` by the same delta so the grid moves without rescaling.
- 2026-06-29 — Higgsfield API: auth is headers `hf-api-key` + `hf-secret`, endpoint `/v1/text2image/soul`, body `{"params":{"prompt":...,"width_and_height":"2048x1152"}}`, poll `/v1/job-sets/{id}`, image at `jobs[0].results.raw.url`. Max 4 concurrent requests — use 3 workers. Must use `curl_cffi` with `impersonate="chrome"` (Cloudflare blocks plain requests).
- 2026-06-29 — Windows PowerShell / cp1252 terminal: `→` and other Unicode chars in `print()` cause `UnicodeEncodeError`. Use plain ASCII (`->`) in script output.
