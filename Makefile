.PHONY: setup analyze test format run-web run-android build-apk clean

setup:
	flutter pub get

analyze:
	flutter analyze

test:
	flutter test

format:
	dart format lib test

run-web:
	flutter run -d chrome

run-android:
	flutter run -d android

build-apk:
	flutter build apk --release

clean:
	flutter clean
	flutter pub get
