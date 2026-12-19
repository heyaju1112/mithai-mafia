"""Install the debug-only AdMob bridge in Godot 4.3's freshly extracted Gradle template."""
from pathlib import Path
import shutil
import re
import sys
import zipfile
root = Path(__file__).resolve().parents[1]
android = root / "android"
build = android / "build"
if build.exists():
    raise SystemExit("Expected fresh Gradle template directory")
build.mkdir(parents=True)
with zipfile.ZipFile(sys.argv[1]) as template:
    template.extractall(build)
(android / ".build_version").write_text("4.3.stable\n")
(build / ".gdignore").touch()
src = build / "src/com/knockoutshoppy/mittaicrush"
src.mkdir(parents=True, exist_ok=True)
shutil.copy2(root / "native_android/rewarded/MittaiRewardedAds.java", src)
manifest = build / "AndroidManifest.xml"
contents = manifest.read_text()
metadata = '''
        <meta-data android:name="org.godotengine.plugin.v2.MittaiRewardedAds"
                   android:value="com.knockoutshoppy.mittaicrush.MittaiRewardedAds" />
        <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID"
                   android:value="ca-app-pub-3940256099942544~3347511713" />
'''
assert contents.count("</application>") == 1
manifest.write_text(contents.replace("</application>", metadata + "</application>"))
gradle = build / "build.gradle"
contents = gradle.read_text()
# The app's dependencies block is top-level, not buildscript.dependencies.
updated, count = re.subn(r"(?m)^dependencies\s*\{", "dependencies {\n    implementation 'com.google.android.gms:play-services-ads:24.9.0'", contents, count=1)
assert count == 1
gradle.write_text(updated)
config = build / "config.gradle"
contents = config.read_text()
updated, count = re.subn(r"compileSdk\s*:\s*34", "compileSdk         : 35", contents, count=1)
assert count == 1
config.write_text(updated.replace("androidGradlePlugin: '8.2.0'", "androidGradlePlugin: '8.7.3'"))
wrapper = build / "gradle/wrapper/gradle-wrapper.properties"
wrapper.write_text(re.sub(r"gradle-[\d.]+-(bin|all)\.zip", r"gradle-8.9-\1.zip", wrapper.read_text()))
(build / "gradlew").chmod(0o755)
