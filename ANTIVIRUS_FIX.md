# Fix for Antivirus Interference with Flutter Development

## Problem
Your Flutter app is crashing due to antivirus software (ASProxy64.dll) interfering with Java processes during Gradle builds. This is a common issue with antivirus software that intercepts network connections.

## Solutions (Try in Order)

### Solution 1: Add Antivirus Exclusions (Recommended)

1. **Open your antivirus software** (likely Windows Defender, Avast, or similar)
2. **Add exclusions for these directories:**
   - `D:\Project\Developing\VPN\`
   - `D:\Basic\flutter\`
   - `E:\Sdk\`
   - `C:\Users\Monkey\.gradle\`
   - `C:\Users\Monkey\.android\`

3. **Add exclusions for these file types:**
   - `*.jar`
   - `*.gradle`
   - `gradlew*`
   - `java.exe`
   - `javaw.exe`

### Solution 2: Temporarily Disable Real-time Protection

1. **Open Windows Security** (Windows Defender)
2. **Go to Virus & threat protection**
3. **Click "Manage settings"**
4. **Turn off "Real-time protection" temporarily**
5. **Run your Flutter app**
6. **Re-enable protection after building**

### Solution 3: Use the Provided Scripts

#### Option A: Batch File
```bash
# Run as Administrator
run_flutter.bat
```

#### Option B: PowerShell Script
```powershell
# Run in PowerShell
.\run_flutter.ps1
```

### Solution 4: Manual Environment Setup

Set these environment variables before running Flutter:

```bash
set JAVA_OPTS=-Djava.net.preferIPv4Stack=true -Djava.security.egd=file:/dev/./urandom -Dcom.sun.management.jmxremote=false
set GRADLE_OPTS=-Dorg.gradle.daemon=false -Dorg.gradle.parallel=false
flutter run
```

### Solution 5: Alternative Java Version

If the issue persists, try using a different Java version:

1. **Download OpenJDK 11** from https://adoptium.net/
2. **Set JAVA_HOME** to point to the new installation
3. **Update your PATH** to use the new Java version

### Solution 6: Network Configuration

Add these to your `android/gradle.properties`:

```properties
org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m -XX:+HeapDumpOnOutOfMemoryError -Djava.net.preferIPv4Stack=true -Djava.security.egd=file:/dev/./urandom -Dcom.sun.management.jmxremote=false -Dcom.sun.management.jmxremote.ssl=false -Dcom.sun.management.jmxremote.authenticate=false -Djava.awt.headless=true
android.useAndroidX=true
android.enableJetifier=true
org.gradle.daemon=false
org.gradle.parallel=false
org.gradle.configureondemand=false
```

## Prevention

1. **Keep crash logs out of version control** (already added to .gitignore)
2. **Regularly clean build caches:**
   ```bash
   flutter clean
   cd android && ./gradlew clean
   ```
3. **Monitor antivirus exclusions** and update them as needed

## Troubleshooting

If none of the above work:

1. **Check Windows Event Viewer** for more detailed error information
2. **Try running Flutter in a virtual machine** without antivirus
3. **Contact your antivirus vendor** for specific exclusions for development tools
4. **Consider using WSL2** for Flutter development on Windows

## Current Status

- ✅ Modified `gradle.properties` with antivirus-friendly settings
- ✅ Added crash logs to `.gitignore`
- ✅ Created helper scripts (`run_flutter.bat`, `run_flutter.ps1`)
- ✅ Cleaned existing crash logs
- ⚠️ **Still experiencing crashes** - antivirus exclusions needed

## Next Steps

1. **Try Solution 1 first** (add antivirus exclusions)
2. **If that doesn't work**, try Solution 2 (temporarily disable real-time protection)
3. **Use the provided scripts** for easier execution
4. **Consider switching to WSL2** for a more stable development environment 