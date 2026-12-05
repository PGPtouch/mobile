_obfuscation := "--obfuscate --split-debug-info=build/symbols"

# List available recipes
default:
    @just --list

# Install dependencies
get:
    flutter pub get

# Run the code generation and image generation tasks
gen: gitbaker codegen

# Regenerate the git metadata file (lib/generated/gitbaker.g.dart)
gitbaker:
    dart run gitbaker

# Run code generation (drift, etc.)
codegen:
    dart run build_runner build

# Static analysis
analyze:
    flutter analyze --no-fatal-infos

# Run tests
test:
    flutter test

# Format Dart sources
format:
    dart format lib test

# Remove build artifacts and refetch dependencies
clean:
    flutter clean
    flutter pub get

# Build a release APK; pass Flutter options after --
[arg("obfuscation", long, pattern="true|false")]
build-apk obfuscation="true" *args: gen
    flutter build apk --release {{ if obfuscation == "true" { _obfuscation } else { "" } }} {{ args }}

# Build a release APK per ABI
[arg("obfuscation", long, pattern="true|false")]
build-apk-split obfuscation="true" *args: gen
    flutter build apk --release --split-per-abi {{ if obfuscation == "true" { _obfuscation } else { "" } }} {{ args }}

# Build a release app bundle (Play Store)
[arg("obfuscation", long, pattern="true|false")]
build-aab obfuscation="true" *args: gen
    flutter build appbundle --release {{ if obfuscation == "true" { _obfuscation } else { "" } }} {{ args }}

# Default Android build: release APK
[arg("obfuscation", long, pattern="true|false")]
build obfuscation="true" *args: (build-apk obfuscation args)
