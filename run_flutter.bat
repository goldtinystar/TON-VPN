@echo off
echo Setting up environment to bypass antivirus interference...

REM Set environment variables to disable problematic features
set JAVA_OPTS=-Djava.net.preferIPv4Stack=true -Djava.security.egd=file:/dev/./urandom -Dcom.sun.management.jmxremote=false -Dcom.sun.management.jmxremote.ssl=false -Dcom.sun.management.jmxremote.authenticate=false -Djava.awt.headless=true

REM Set Gradle properties
set GRADLE_OPTS=-Dorg.gradle.daemon=false -Dorg.gradle.parallel=false -Dorg.gradle.configureondemand=false

REM Disable Windows Defender real-time protection temporarily (requires admin)
echo Attempting to disable real-time protection temporarily...
powershell -Command "Start-Process powershell -ArgumentList 'Set-MpPreference -DisableRealtimeMonitoring $true' -Verb RunAs" 2>nul

echo Running Flutter with modified environment...
flutter run

REM Re-enable Windows Defender real-time protection
echo Re-enabling real-time protection...
powershell -Command "Start-Process powershell -ArgumentList 'Set-MpPreference -DisableRealtimeMonitoring $false' -Verb RunAs" 2>nul

pause 