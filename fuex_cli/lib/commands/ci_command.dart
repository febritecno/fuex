import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

class CiCommand extends Command<void> {
  @override
  final String name = 'ci';

  @override
  final String description = 'Scaffolds a complete CI/CD pipeline (GitHub Actions, GitLab CI, Fastlane, and Drive Upload).';

  @override
  void run() {
    final rootDir = Directory.current.path;

    // 1. GitHub Actions Main Deploy
    final githubDir = Directory(p.join(rootDir, '.github', 'workflows'));
    if (!githubDir.existsSync()) githubDir.createSync(recursive: true);
    final githubFile = File(p.join(githubDir.path, 'deploy.yml'));
    githubFile.writeAsStringSync(_githubTemplate);

    // 2. GitLab CI
    final gitlabFile = File(p.join(rootDir, '.gitlab-ci.yml'));
    gitlabFile.writeAsStringSync(_gitlabTemplate);

    // 3. Fastlane Android
    final fastlaneAndroidDir = Directory(p.join(rootDir, 'android', 'fastlane'));
    if (!fastlaneAndroidDir.existsSync()) fastlaneAndroidDir.createSync(recursive: true);
    final fastlaneAndroidFile = File(p.join(fastlaneAndroidDir.path, 'Fastfile'));
    fastlaneAndroidFile.writeAsStringSync(_fastlaneAndroidTemplate);

    // 4. Fastlane iOS
    final fastlaneIosDir = Directory(p.join(rootDir, 'ios', 'fastlane'));
    if (!fastlaneIosDir.existsSync()) fastlaneIosDir.createSync(recursive: true);
    final fastlaneIosFile = File(p.join(fastlaneIosDir.path, 'Fastfile'));
    fastlaneIosFile.writeAsStringSync(_fastlaneIosTemplate);

    stdout.writeln('✅ CI/CD Scaffolds generated successfully!');
    stdout.writeln('Files created:');
    stdout.writeln('  - .github/workflows/deploy.yml');
    stdout.writeln('  - .gitlab-ci.yml');
    stdout.writeln('  - android/fastlane/Fastfile');
    stdout.writeln('  - ios/fastlane/Fastfile');
    stdout.writeln('\\n💡 Be sure to setup your repository Secrets for FASTLANE and GOOGLE_DRIVE_CREDENTIALS!');
  }

  // --- Templates ---

  static const _githubTemplate = '''name: Fuex CI/CD

on:
  push:
    branches:
      - main

jobs:
  build_and_upload:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-java@v3
        with:
          distribution: 'zulu'
          java-version: '17'
      - uses: subosito/flutter-action@v2
        with:
          channel: 'stable'
      
      # Build APK
      - run: flutter pub get
      - run: flutter build apk --release

      # Setup Python for drive-cli
      - name: Setup Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.10'
      
      # Install and Upload via drive-cli
      - name: Upload to Google Drive
        env:
          DRIVE_CREDS: \\\${{ secrets.GOOGLE_DRIVE_CREDENTIALS }}
        run: |
          pip install git+https://github.com/nurdtechie98/drive-cli.git
          echo "\\\$DRIVE_CREDS" > credentials.json
          # Note: Initial auth might require interactive browser, which needs Service Account config.
          drive push build/app/outputs/flutter-apk/app-release.apk

      # Setup Fastlane
      - name: Setup Fastlane
        uses: ruby/setup-ruby@v1
        with:
          ruby-version: '3.0'
      - run: bundle install
        working-directory: android
      - run: bundle exec fastlane deploy
        working-directory: android
''';

  static const _gitlabTemplate = '''stages:
  - build
  - deploy

build_apk:
  stage: build
  image: mobiledevops/flutter-sdk-image:latest
  script:
    - flutter pub get
    - flutter build apk --release
  artifacts:
    paths:
      - build/app/outputs/flutter-apk/app-release.apk

upload_drive:
  stage: deploy
  image: python:3.10
  script:
    - pip install git+https://github.com/nurdtechie98/drive-cli.git
    - echo "\\\$GOOGLE_DRIVE_CREDENTIALS" > credentials.json
    - drive push build/app/outputs/flutter-apk/app-release.apk
  only:
    - main

fastlane_deploy:
  stage: deploy
  image: mobiledevops/fastlane-android:latest
  script:
    - cd android
    - bundle install
    - bundle exec fastlane deploy
  only:
    - main
''';

  static const _fastlaneAndroidTemplate = '''default_platform(:android)

platform :android do
  desc "Deploy a new version to the Google Play Store"
  lane :deploy do
    gradle(task: "clean bundleRelease")
    upload_to_play_store(
      track: "alpha",
      # json_key: "path/to/service_account.json",
      # package_name: "com.example.app"
    )
  end
end
''';

  static const _fastlaneIosTemplate = '''default_platform(:ios)

platform :ios do
  desc "Push a new beta build to TestFlight"
  lane :deploy do
    build_app(workspace: "Runner.xcworkspace", scheme: "Runner")
    upload_to_testflight
  end
end
''';
}
