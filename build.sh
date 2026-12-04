#!/usr/bin/env bash
set -e

echo "=== 1. Генерація нового ключа підпису debug.keystore ==="
keytool -genkey -v -keystore debug.keystore -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Kucher Cookbook,O=Android,C=UA"

echo "=== 2. Встановлення Cordova ==="
npm install -g cordova

echo "=== 3. Створення Android-проєкту ==="
cordova create myApp com.kucher.cookbook "Книга рецептів"
cd myApp

echo "=== 4. Налаштування іконки, дозволів та привітального екрана ==="
if [ -f "../icon.png" ]; then
  cp ../icon.png icon.png
fi

# Прозора картинка для системного екрана запуску (замість логотипу Cordova)
echo "iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAYAAABXAvmHAAAAH0lEQVR4nO3BAQEAAACCIP+vbkhAAQAAAAAAAAAALwYkMAAB5ewAXAAAAABJRU5ErkJggg==" | base64 -d > splash_blank.png

python3 -c '
with open("config.xml", "r", encoding="utf-8") as f:
    xml = f.read()

xml = xml.replace("<widget ", "<widget xmlns:android=\"http://schemas.android.com/apk/res/android\" ")

additions = (
    "    <icon src=\"icon.png\" />\n"
    "    <platform name=\"android\">\n"
    "        <preference name=\"AndroidPersistentFileLocation\" value=\"Compatibility\" />\n"
    "        <preference name=\"AndroidWindowSplashScreenBackground\" value=\"#8a3a1b\" />\n"
    "        <preference name=\"AndroidWindowSplashScreenAnimatedIcon\" value=\"splash_blank.png\" />\n"
    "        <preference name=\"AndroidWindowSplashScreenIconBackgroundColor\" value=\"#8a3a1b\" />\n"
    "        <preference name=\"AutoHideSplashScreen\" value=\"true\" />\n"
    "        <config-file target=\"AndroidManifest.xml\" parent=\"/*\">\n"
    "            <uses-permission android:name=\"android.permission.CAMERA\" />\n"
    "            <uses-permission android:name=\"android.permission.READ_EXTERNAL_STORAGE\" />\n"
    "            <uses-permission android:name=\"android.permission.WRITE_EXTERNAL_STORAGE\" />\n"
    "            <uses-permission android:name=\"android.permission.READ_MEDIA_IMAGES\" />\n"
    "            <uses-feature android:name=\"android.hardware.camera\" android:required=\"false\" />\n"
    "        </config-file>\n"
    "        <edit-config file=\"app/src/main/AndroidManifest.xml\" mode=\"merge\" target=\"/manifest/application\">\n"
    "            <application android:requestLegacyExternalStorage=\"true\" />\n"
    "        </edit-config>\n"
    "    </platform>\n"
    "</widget>"
)

xml = xml.replace("</widget>", additions)
with open("config.xml", "w", encoding="utf-8") as f:
    f.write(xml)
'

echo "=== 5. Додавання платформи Android та плагінів ==="
cordova platform add android
cordova plugin add cordova-plugin-camera
cordova plugin add cordova-plugin-file
cordova plugin add cordova-plugin-x-socialsharing

echo "=== 6. Копіювання файлів книги рецептів ==="
rm -rf www/*
cp ../index.html www/index.html
if [ -d "../css" ]; then cp -r ../css www/; fi
if [ -d "../js" ]; then cp -r ../js www/; fi
if [ -d "../img" ]; then cp -r ../img www/; fi

echo "=== 7. Збірка та підпис APK ==="
cordova build android --release -- --packageType=apk \
  --keystore="../debug.keystore" \
  --storePassword="android" \
  --alias="androiddebugkey" \
  --password="android"

echo "=== 8. Збереження готового APK ==="
mkdir -p ../output
APK_PATH=$(find platforms/android/app/build/outputs/apk/release/ -name "*.apk" | head -n 1)
cp "$APK_PATH" ../output/KucherCookbook.apk
ls -lh ../output/KucherCookbook.apk
