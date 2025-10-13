# 🪟 Windows Build Instructions

## ✅ Prerequisites

1. **Java JDK 11 or 17** (NOT Java 21)
   - Download: https://www.oracle.com/java/technologies/javase/jdk11-archive-downloads.html
   - Set `JAVA_HOME` environment variable
   - Verify: `java -version` should show version 11 or 17

2. **Flutter SDK**
   - Download: https://docs.flutter.dev/get-started/install/windows
   - Add to PATH
   - Verify: `flutter doctor`

3. **Android Studio** (for Android SDK)
   - Download: https://developer.android.com/studio
   - Install Android SDK 26 or higher
   - Accept licenses: `flutter doctor --android-licenses`

---

## 🚀 Step-by-Step Build Process

### **Step 1: Clone Repository**
```bash
git clone https://github.com/dhananjay7781/new_daily_note.git
cd new_daily_note
```

### **Step 2: Clean and Get Dependencies**
```bash
# Clean any existing build artifacts
flutter clean

# Get all dependencies
flutter pub get

# Verify no errors
flutter doctor -v
```

### **Step 3: Delete Generated Plugin Files (IMPORTANT)**
```bash
# Delete the problematic generated file
del android\app\src\main\java\io\flutter\plugins\GeneratedPluginRegistrant.java

# This will be regenerated automatically during build
```

### **Step 4: Build Release APK**
```bash
flutter build apk --release
```

### **Step 5: Build Release App Bundle (for Play Store)**
```bash
flutter build appbundle --release
```

---

## 📦 Build Outputs

After successful build:

- **APK Location**: `build\app\outputs\flutter-apk\app-release.apk`
- **AAB Location**: `build\app\outputs\bundle\release\app-release.aab`

---

## ⚠️ Common Errors & Solutions

### **Error 1: "cannot find symbol AudioplayersPlugin"**
**Solution:**
```bash
flutter clean
flutter pub get
del android\app\src\main\java\io\flutter\plugins\GeneratedPluginRegistrant.java
flutter build apk --release
```

### **Error 2: "requires desugar_jdk_libs version 2.1.4"**
**Solution:** Already fixed in `android/app/build.gradle`:
```gradle
dependencies {
    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'
}
```

### **Error 3: "Unresolved reference ShareSuccessManager"**
**Solution:** Already fixed - `share_plus` downgraded to 10.1.4

### **Error 4: "Gradle build failed"**
**Solutions:**
```bash
# Clear Gradle cache
cd android
gradlew clean
cd ..

# Or use Flutter clean
flutter clean
flutter pub get
```

### **Error 5: "Java version incompatible"**
**Solution:** Use Java 11 or 17 (NOT Java 21):
```bash
java -version
# Should show: java version "11.x.x" or "17.x.x"
```

---

## 🔧 Environment Variables (Windows)

Set these in System Properties → Environment Variables:

```
JAVA_HOME=C:\Program Files\Java\jdk-11.0.x
ANDROID_HOME=C:\Users\YourName\AppData\Local\Android\Sdk
FLUTTER_ROOT=C:\src\flutter
```

Add to PATH:
```
%JAVA_HOME%\bin
%ANDROID_HOME%\platform-tools
%FLUTTER_ROOT%\bin
```

---

## 📱 Features Implemented

- ✅ 4 Daily Notifications (8 AM, 2 PM, 6 PM, 9 PM local time)
- ✅ FL Chart instead of Syncfusion (15-20MB smaller)
- ✅ Android 16KB memory page size support
- ✅ Health tracking
- ✅ Goals, wishlist, expenses
- ✅ Dashboard with beautiful charts
- ✅ Cinematic splash screen

---

## 💡 Build Tips

1. **Always run `flutter clean` before building** if you pulled new changes
2. **Delete GeneratedPluginRegistrant.java** if you get plugin errors
3. **Use Java 11 or 17** - Java 21 has compatibility issues
4. **Check `flutter doctor`** to ensure all tools are properly installed
5. **Accept Android licenses**: `flutter doctor --android-licenses`

---

## 🐛 Still Having Issues?

1. Check Java version: `java -version`
2. Check Flutter version: `flutter --version`
3. Run Flutter doctor: `flutter doctor -v`
4. Clean everything:
   ```bash
   flutter clean
   cd android
   gradlew clean
   cd ..
   flutter pub get
   ```

---

## 📝 Version Information

- **App Version**: 1.0.4+13
- **Flutter SDK**: 3.6.0+
- **Min Android SDK**: 26 (Android 8.0)
- **Target Android SDK**: Latest
- **Java Version**: 11 or 17 (NOT 21)

---

## ✅ Final Checklist

- [ ] Java 11 or 17 installed and in PATH
- [ ] Flutter SDK installed and in PATH
- [ ] Android SDK 26+ installed
- [ ] All Android licenses accepted
- [ ] Run `flutter clean`
- [ ] Run `flutter pub get`
- [ ] Delete GeneratedPluginRegistrant.java
- [ ] Build APK/AAB

---

**Good luck with your build! 🚀**

If you encounter any issues, check the error message carefully and refer to the "Common Errors" section above.
