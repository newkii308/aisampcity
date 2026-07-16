# ThinkGeo.Dependency.MicrosoftVisualCRunTime140

App-local redistribution of the **Microsoft Visual C++ 2015–2022 Runtime**
(version 14.44.35211.0) used by ThinkGeo native dependencies.

This package is a foundational component of **ThinkGeo.Gdal.Dependency.Windows**,
**ThinkGeo.Dependency.Cad**, **ThinkGeo.Dependency.Oracle**, and
**ThinkGeo.Dependency.FileGeoDatabase**, and is **not intended to be referenced
directly** by application projects.

## What's inside

x64 native DLLs, under runtimes/win-x64/native/:

- vcruntime140.dll
- vcruntime140_1.dll
- msvcp140.dll
- msvcp140_1.dll
- msvcp140_2.dll
- concrt140.dll
- vccorlib140.dll

x86 native DLLs, under runtimes/win-x86/native/:

- vcruntime140.dll
- msvcp140.dll
- msvcp140_1.dll
- msvcp140_2.dll
- concrt140.dll
- vccorlib140.dll

Note that vcruntime140_1.dll is x64 only by Microsoft's ABI design — the
x86 ABI uses frame-based exception handling that lives in vcruntime140.dll
itself, so Microsoft does not ship an x86 build of vcruntime140_1.dll.

A small MSBuild fallback under build/ is also bundled so that classic
.NET Framework projects receive the DLLs in their build output.

## How it works

When the consuming project runs **dotnet publish --runtime win-x64**
(or --runtime win-x86), the .NET SDK automatically copies the DLLs from
the package's runtimes/&lt;rid&gt;/native/ folder into the published
output, next to the application executable. No manual VC++ Redistributable
install is required on the target machine.

The DLLs also flow into the build output during **dotnet build**: with no
explicit RID they are placed under bin/&lt;config&gt;/&lt;tfm&gt;/runtimes/&lt;rid&gt;/native/
(the .NET runtime resolves them from there at execution time, so F5 / IDE
runs work as-is); with an explicit RID, e.g. **dotnet build --runtime win-x64**,
they are placed flat in bin/&lt;config&gt;/&lt;tfm&gt;/&lt;rid&gt;/, the same
layout publish produces.

For classic .NET Framework projects, which don't process the
runtimes/&lt;rid&gt;/native/ convention, the bundled MSBuild .targets
file copies the DLLs into the build output instead.

## Supported platforms

- **Architectures:** Windows x64, Windows x86
- **Minimum OS:** Windows 10 / Windows Server 2016

## Licensing

The redistributed DLLs are unmodified Microsoft binaries; redistribution
is governed by the
[Microsoft Visual Studio 2022 Distributable Code license terms](https://visualstudio.microsoft.com/license-terms/vs2022-cruntime/).
ThinkGeo's packaging metadata and the bundled .targets file are released
under the MIT License. See LICENSE.txt inside the package for the full
text.
