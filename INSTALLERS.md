# Carlos Okupa packaging and CI instructions

This repository now includes packaging helper scripts to create macOS DMG and Windows NSIS installers from locally-built artifacts.

Inferred build outputs (from CMakeLists.txt):
- macOS app bundle: build/bin/CarlosOkupa.app
- Windows executable: build/bin/CarlosOkupa.exe
- Project version (CMake): 0.1.0

Files added
- scripts/macos/create-dmg.sh  - create a DMG from an .app bundle (uses create-dmg if available, falls back to hdiutil)
- scripts/windows/create-nsis.sh - generate an NSIS installer from a template (requires makensis)
- scripts/windows/installer.nsi.template - NSIS installer template used by the script

Usage
1) Build the project with CMake. Example (macOS/Linux):

   mkdir -p build && cd build
   cmake -DCMAKE_BUILD_TYPE=Release ..
   cmake --build . --config Release -- -j$(nproc)

After building, you should have the .app (mac) or .exe (Windows) under build/bin/.

2) Create a DMG (macOS):

   ./scripts/macos/create-dmg.sh build/bin/CarlosOkupa.app 0.1.0

Output: dist/CarlosOkupa-0.1.0.dmg

3) Create an NSIS installer (Windows, on a machine with NSIS installed):

   ./scripts/windows/create-nsis.sh build\\bin\\CarlosOkupa.exe 0.1.0

Output: dist/CarlosOkupa-0.1.0-win-installer.exe

Notes and next steps
- CI: Building this Qt/C++ project on GitHub Actions requires installing Qt, libsndfile and other system deps. I can add a workflow that attempts to build on macOS and Windows runners, but it will need explicit steps to install Qt (brew / vcpkg / chocolatey) and may require caching or self-hosted runners for large Qt toolchains.
- Code signing / notarization: macOS notarization and Windows code signing are not handled by these scripts. If you want automated signing, provide certs or instructions and I can add steps to the workflow.
- Icons: the DMG script tries to use Contents/Resources/app.icns if present. Ensure your .app bundle contains an .icns file for a nicer DMG.

If you want, I can now:
- Add a GitHub Actions workflow that builds on macOS and Windows and runs these packaging scripts (I will need to add Qt install steps or you can confirm you're OK with the workflow assuming Qt is available), or
- Add signing/notarization steps, or
- Adjust paths if your build outputs are different.
