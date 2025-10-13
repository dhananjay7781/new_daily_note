# 🪟 Building APK on Windows After Git Pull

## ✅ **Prerequisites**
- Flutter SDK installed on Windows
- Android Studio installed
- Git installed

---

## 📋 **Step-by-Step Build Instructions**

### **1. Clone/Pull the Repository**
```bash
# If first time
git clone https://github.com/dhananjay7781/new_daily_note.git
cd new_daily_note

# If updating existing repo
cd new_daily_note
git pull origin master
```

### **2. Clean Previous Build (Important!)**
```bash
flutter clean
```

### **3. Get Flutter Dependencies**
```bash
flutter pub get
```

### **4. Check Flutter Doctor**
```bash
flutter doctor
```

Make sure you see:
- ✅ Flutter (Channel stable)
- ✅ Android toolchain
- ✅ Android Studio

### **5. Build Release APK**
```bash
flutter build apk --release
```

Or build split APKs (smaller size):
```bash
flutter build apk --split-per-abi --release
```

### **6. Find Your APK**

**Universal APK:**
```
build/app/outputs/flutter-apk/app-release.apk
```

**Split APKs:**
```
build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
build/app/outputs/flutter-apk/app-x86_64-release.apk
```

---

## 🔧 **Common Windows Build Errors & Solutions**

### **Error: "Execution failed for task ':app:lintVitalRelease'"**
**Solution:**
```bash
# Add this to android/build.gradle
lintOptions {
    checkReleaseBuilds false
    abortOnError false
}
```

### **Error: "AAPT: error: resource android:attr/lStar not found"**
**Solution:** Update Android SDK in Android Studio
- Tools → SDK Manager → Update all

### **Error: "Gradle sync failed"**
**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

### **Error: "Could not find or load main class org.gradle.wrapper.GradleWrapperMain"**
**Solution:**
```bash
cd android
# Download gradle wrapper again
gradle wrapper
cd ..
flutter build apk --release
```

### **Error: "SDK location not found"**
**Solution:** Create `android/local.properties`:
```properties
sdk.dir=C:\\Users\\YourUsername\\AppData\\Local\\Android\\Sdk
```

---

## 📦 **What's Included in This Build**

### ✅ **Features:**
- 4 Daily Notifications (8 AM, 2 PM, 6 PM, 9 PM IST)
- FL Chart (replaced Syncfusion - 15-20MB lighter)
- Latest package versions
- All bug fixes applied
- Android 16KB memory page size support

### ✅ **Platform Support:**
- Android 8.0+ (API 26+)
- All architectures (arm64-v8a, armeabi-v7a, x86_64)

---

## 🎯 **Quick Build Commands**

```bash
# One-liner to build from scratch
flutter clean && flutter pub get && flutter build apk --release

# Build with verbose output (for debugging)
flutter build apk --release --verbose

# Build and check size
flutter build apk --release && dir build\app\outputs\flutter-apk
```

---

## 📊 **Expected Build Output**

```
✓ Built build/app/outputs/flutter-apk/app-release.apk (67.5MB)
```

**Actual user download size:** ~25-35MB (Google Play optimizes this)

---

## 🚀 **After Building Successfully**

1. **Test the APK:**
   ```bash
   flutter install
   ```

2. **Or transfer to phone manually:**
   - Copy APK to phone
   - Enable "Install from Unknown Sources"
   - Install the APK

3. **Build AAB for Play Store:**
   ```bash
   flutter build appbundle --release
   ```
   Output: `build/app/outputs/bundle/release/app-release.aab`

---

## 🆘 **Still Having Issues?**

1. **Update Flutter:**
   ```bash
   flutter upgrade
   ```

2. **Update dependencies:**
   ```bash
   flutter pub upgrade
   ```

3. **Check Java version:**
   ```bash
   java -version
   ```
   (Should be Java 11 or higher)

4. **Clear Gradle cache:**
   ```bash
   cd android
   ./gradlew clean
   rmdir /s /q .gradle
   cd ..
   ```

---

## 📝 **Important Notes**

- **Do NOT commit** `build/`, `.dart_tool/`, `android/.gradle/` folders
- **Always run** `flutter clean` before building after `git pull`
- **Windows path separators** use `\` instead of `/`
- **Android SDK path** must be set correctly in environment variables

---

## 🎉 **Success Checklist**

- [ ] Git pull successful
- [ ] `flutter clean` executed
- [ ] `flutter pub get` executed
- [ ] `flutter doctor` shows no errors
- [ ] APK built successfully
- [ ] APK size is ~67-70MB
- [ ] APK installs on Android device
- [ ] App launches without crashes
- [ ] Notifications work at scheduled times
- [ ] Dashboard charts display correctly

---

**Version:** 1.0.4+13  
**Last Updated:** October 13, 2025  
**Build Tested On:** Windows 10/11 with Flutter 3.6.0+
