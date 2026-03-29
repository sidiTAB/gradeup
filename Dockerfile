FROM ghcr.io/cirruslabs/flutter:latest

WORKDIR /app

COPY . .

RUN flutter pub get

RUN flutter build apk --release

CMD ["echo", "Build complete. APK located at /app/build/app/outputs/flutter-apk/app-release.apk"]
