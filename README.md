<div align="center">

<img src="website/assets/icon.png" width="112" alt="Sysarch app icon">

# Sysarch

### The complete system design course that fits in your pocket and works at 35,000 feet.

**337 original lessons · 57 modules · 24 design exercises · 4 classic books · 0 servers**

[**Website**](https://jeevansai-k.github.io/sysarch/) ·
[**Download**](https://github.com/jeevansai-k/sysarch/releases/latest) ·
[**Build from source**](#-build-from-source) ·
[**Course map**](#-the-course)

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/Android%20·%20Windows%20·%20macOS%20·%20Linux-supported-34C759)
![Offline](https://img.shields.io/badge/network%20calls-zero-1d1d1f)
![Tests](https://img.shields.io/badge/tests-192%20passing-34C759)

</div>

---

```text
   ┌──────────┐      ┌──────────┐      ┌────────────┐
   │   READ   │ ───▶ │  RECALL  │ ───▶ │  PRACTICE  │ ───┐
   │ lessons  │      │  spaced  │      │  quizzes & │    │
   │ diagrams │      │  reviews │      │  designs   │    │
   └──────────┘      └──────────┘      └────────────┘    │
        ▲                                                 │
        └──────────── a few minutes, every day ◀──────────┘
```

Most system design material is a pile of diagrams you skim once and forget.
Sysarch is a **course**: you read a lesson, the app quizzes you on it right
before you would forget, and then you design the real thing yourself. All of
it runs on your device, with no account and no internet.

<div align="center">
<img src="website/assets/shots/today_phone_light.webp" width="200" alt="Today screen">&nbsp;
<img src="website/assets/shots/reader_phone_light.webp" width="200" alt="A lesson with a diagram">&nbsp;
<img src="website/assets/shots/quiz_phone_light.webp" width="200" alt="A module quiz">&nbsp;
<img src="website/assets/shots/insights_phone_light.webp" width="200" alt="Insights">
</div>

## ✦ What's inside

| | |
|---|---|
| 📖 **Read** | 337 lessons written from scratch, with zoomable diagrams, worked numbers, trade-off callouts and check-yourself questions. A lesson counts as read only when you have actually read it. |
| 🔁 **Recall** | Spaced-repetition cards (SM-2) from every lesson you start. A few minutes a day keeps months of reading in your head. |
| 🛠 **Practice** | 57 module quizzes with explanations, part exams, a final exam and 24 guided design exercises with model answers and a self-check rubric. |
| ✍️ **Notes** | Highlight in five colors, save figures, review in recall mode, export everything as Markdown. |
| 🔎 **Search** | <kbd>Ctrl</kbd>/<kbd>⌘</kbd>+<kbd>K</kbd> across lessons, figures, cards, exercises and your notes. |
| 🔥 **Habit** | Daily goal with a finish date, honest streaks, one daily reminder and an Insights screen. |
| 🔒 **Private** | No account, no sync, no ads, no trackers. Optional usage sharing is off by default and sends nothing in this version. |
| ♿ **Accessible** | Light and dark, adjustable text size, Reduce Motion and Reduce Transparency, screen-reader labels everywhere. |

## ✦ The course

Nine parts take you from a single server to how large organizations build software.

| Part | Title | Lessons |
|:---:|---|---:|
| 0 | Orientation | 3 |
| 1 | Foundations | 24 |
| 2 | Data on one machine | 25 |
| 3 | Data across machines | 56 |
| 4 | Building blocks and classic designs | 45 |
| 5 | Derived data and data infrastructure | 53 |
| 6 | Advanced designs | 55 |
| 7 | Engineering at scale | 72 |
| 8 | Capstone | 4 |

The course is built on *Designing Data-Intensive Applications*, *System Design
Interview* Vol. 1 and Vol. 2 and *Software Engineering at Google*. **Every
section of every book maps to a lesson**, and the build fails if one is
missing. The lessons are original writing that cites the books by chapter. No
book text, figures or close paraphrases are copied; a checker scans for shared
8-word runs before anything ships.

## ✦ Install

Grab the file for your platform from the
[latest release](https://github.com/jeevansai-k/sysarch/releases/latest).

<details open>
<summary><b>Android</b> (7.0 or later)</summary>

1. Download `Sysarch-<version>-arm64-v8a.apk` (most phones; use `armeabi-v7a` for older 32-bit devices).
2. Open it and allow *Install unknown apps* for your browser or file manager when asked.
3. Or, from a computer with USB debugging on:

   ```bash
   adb install Sysarch-<version>-arm64-v8a.apk
   ```
</details>

<details>
<summary><b>Windows</b> (10 and 11)</summary>

- **MSIX (recommended):** double-click `Sysarch-<version>.msix` and choose *Install*. Reminders work best from the installed package.
- **Portable:** unzip `Sysarch-<version>-windows-x64.zip` and run `sysarch.exe`. Keep the `data` folder and DLLs next to it.

Unsigned builds may show a SmartScreen prompt: choose *More info → Run anyway*.
</details>

<details>
<summary><b>macOS</b> (Apple silicon and Intel)</summary>

1. Open `Sysarch-<version>.dmg` and drag **Sysarch** to **Applications**.
2. If the build is not notarized, right-click the app and choose *Open* the first time.
</details>

<details>
<summary><b>Linux</b> (x86_64)</summary>

**Debian, Ubuntu, Pop!_OS:**

```bash
sudo apt install ./sysarch_<version>_amd64.deb
```

**Any distribution (AppImage):**

```bash
chmod +x Sysarch-<version>-x86_64.AppImage
./Sysarch-<version>-x86_64.AppImage
```

Daily reminders appear while Sysarch is running.
</details>

Verify a download with `sha256sum -c SHA256SUMS`.

## ✦ Build from source

**You need:** [Flutter 3.50](https://docs.flutter.dev/get-started/install)
(Dart 3.14+), Git, and the toolchain for your target:

| Target | Extra requirements |
|---|---|
| Android | JDK 21 and the Android SDK (compileSdk 37) |
| Linux | `clang cmake ninja-build pkg-config libgtk-3-dev` |
| Windows | Visual Studio 2022 with *Desktop development with C++* |
| macOS | A current Xcode with command-line tools |

```bash
git clone https://github.com/jeevansai-k/sysarch.git
cd sysarch
flutter pub get
flutter run -d linux        # or windows, macos, or a connected Android phone
```

Release builds and installers:

```bash
flutter build apk --release --split-per-abi     # Android APKs
flutter build appbundle --release               # Google Play
flutter build linux --release && packaging/linux/build_deb.sh
flutter build macos --release && packaging/macos/build_dmg.sh
flutter build windows --release && dart run msix:create --build-windows false
```

Signing, notarization and the tag-driven release workflow are covered in
[docs/RELEASE.md](docs/RELEASE.md).

## ✦ Develop

```bash
flutter analyze                     # lints, must be clean
flutter test                        # 192 unit, widget, accessibility and golden tests
flutter test integration_test/app_flow_test.dart -d linux   # end-to-end on a real window

cd tool/content_pipeline
dart run bin/build_course.dart      # rebuild course content from content/
dart run bin/build_course.dart --check
```

> Android is tested on a physical phone or the CI emulator, never a local emulator ([ADR-005](docs/adr)).

```text
lib/
├── app/           providers, startup, reminders
├── design/        tokens, theme, glass, springs, components
├── domain/        pure logic: reading rule, SM-2, streaks, reminder planner
├── data/          Drift database, repositories, content importer
└── features/      today · learn · reader · review · practice · notes
                   search · insights · onboarding · settings
content/           course source: course.yaml, modules, lessons (Markdown)
tool/              content pipeline (build, coverage, originality checks)
website/           the GitHub Pages site
```

## ✦ Project docs

| Doc | What it covers |
|---|---|
| [docs/CONTEXT.md](docs/CONTEXT.md) | Everything a new contributor needs, in one page |
| [docs/CURRICULUM.md](docs/CURRICULUM.md) | The course design and book coverage |
| [plan.md](plan.md) | The full product plan and phase checklist |
| [docs/RELEASE.md](docs/RELEASE.md) | Building, signing and publishing |
| [docs/adr](docs/adr) | Architecture decisions |

## ✦ Privacy

Sysarch makes **no network calls**. Your progress, notes and settings live in
the app's own folder on your device. Optional anonymous usage events are
queued only after you opt in, carry no personal content, and in this version
go nowhere. There is no crash reporting.

## ✦ Credits

The course stands on the shoulders of Martin Kleppmann, Alex Xu, Sahn Lam,
Titus Winters, Tom Manshreck and Hyrum Wright, whose books are cited
throughout. Sysarch is not affiliated with them or their publishers.
Interface type: Inter and JetBrains Mono (SIL Open Font License).

No license has been chosen yet, so all rights are reserved.

<div align="center"><sub>Read. Recall. Practice. Repeat.</sub></div>
