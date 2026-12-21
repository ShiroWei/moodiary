# Windows preview build

Use Windows x64, Flutter 3.50.1, Rust 1.99.1 and Visual Studio with Desktop development with C++, a Windows SDK, CMake and x64/x86 ATL for the selected MSVC toolset. Put Flutter, PowerShell 7, Git and Cargo on PATH, and enable Windows Developer Mode for Flutter's plugin symlinks.

Install the license manifest generator and run the build from the repository root in PowerShell.

```powershell
cargo +1.99.1 install cargo-about --version 0.9.2 --locked --features cli
$env:TEMP = 'C:\Temp'
$env:TMP = $env:TEMP
$env:TMPDIR = $env:TEMP
.\tool\build-windows-preview.ps1
```

Use a short writable temporary directory that already exists. The script checks out the project's pinned `sqlite3_simple` revision, applies the included [build patch](sqlite3-simple-windows.patch), resolves packages, generates the third-party license manifest and builds the x64 release bundle. The SQLite patch preserves the dependency range and supplies the Windows compiler flags used for the preview.

The ZIP contains the contents of `mobile/build/windows/x64/runner/Release/` (including its DLLs and `data/` directory) and the project's [license](../LICENSE). Debug symbols are optional. The release tag identifies the corresponding source, including the scripts and dependency patch.
