---
name: resolume-plugin-creator
description: >-
  End-to-end FFGL 2.x C++/OpenGL 4.1 plugin creator for Resolume Arena & Avenue. Use when the
  user wants to create, modify, debug, build, test, package, or release a Resolume FFGL Source,
  Effect, or Mixer plugin (.dll on Windows), add shader parameters, fix FFGL uniform or OpenGL
  state bugs, install to Extra Effects, verify in Resolume Arena via MCP snapshots, or generate
  an Inno Setup automatic .exe installer and GitHub release.
license: MIT
metadata:
  author: Syntetika
  version: "1.0.0"
---

# Resolume FFGL Plugin Creator

Build production-ready **FFGL 2.x (OpenGL 4.1 Core Profile)** plugins for **Resolume Arena / Avenue**, verify them live in Arena, and ship them with an automatic Windows `.exe` installer.

---

## 1. Plugin Architecture Decision Rules

Before writing code, classify the plugin correctly:

| Plugin Type | Base Class (`ffglqs`) | Input Textures | Use Case |
|---|---|---|---|
| **Source** (`FF_SOURCE`) | `ffglqs::Source` | 0 | Generators, 3D loaders (`glTF Loader`), procedural shaders |
| **Effect** (`FF_EFFECT`) | `ffglqs::Effect` | 1 (`inputTexture`) | 2D post-processing, filters, UV warps, audio/FFT visual effects |
| **Mixer / Blend** | `ffglqs::Mixer` | 2 (`inputTexture`, `inputTexture2`) | Custom transitions and two-input compositors |

### Critical Architecture Guardrails
1. **Never put 3D model loading inside a 2D Effect plugin** unless the user explicitly asks for an independent 3D overlay effect.
   - FFGL Effects only receive the host's rendered 2D RGBA texture (`inputTexture`). They do **not** receive 3D vertices, normals, or depth from an upstream Source plugin.
   - If the user wants a 3D model rendered as a point cloud, wireframe, matcap, or stylized pass, add it as a **`Render Mode` inside the 3D Source plugin** so the model is loaded only once.
2. **Unique 4-Character FFGL ID**:
   - Every plugin must have a unique 4-char uppercase alphanumeric ID (e.g., `"YNGL"`, `"YNPC"`, `"YNED"`).
   - Never reuse an ID from another installed plugin in `Extra Effects`—Resolume will silently ignore one of them.

---

## 2. `ffglqs` Shader & Parameter Rules (Prevent Silent Black Output)

When using `ffglqs::Source` or `ffglqs::Effect` with `SetFragmentShader(...)`:

1. **NEVER redeclare parameter uniforms in the GLSL string!**
   - `ffglqs` automatically generates `uniform` declarations for every parameter registered via `AddParam(...)`, `AddHueColorParam(...)`, or `AddRGBColorParam(...)`.
   - Redeclaring `uniform float Density;` or `uniform int Mode;` causes a GLSL duplicate definition error (`shader failed to compile`) and renders a black frame.
2. **`ParamOption` / Choice parameters are `float` in GLSL, NOT `int`**:
   - `ffglqs::ParamOption` generates `uniform float <Name>;`.
   - Always compare option values in GLSL with thresholds:
     ```glsl
     if (Mode > 1.5) { /* option 2 */ }
     else if (Mode > 0.5) { /* option 1 */ }
     else { /* option 0 */ }
     ```
3. **Built-in uniforms and varyings provided by `ffglqs`**:
   - `in vec2 i_uv;` — normalized UV coordinates (`0..1`).
   - `out vec4 fragColor;` — output fragment color.
   - `uniform vec2 resolution;` — viewport width and height in pixels.
   - `uniform float time;` — elapsed seconds.
   - `uniform float phase;` — BPM-synced phase (`0..1`).
   - `uniform sampler2D inputTexture;` — host input texture (for `ffglqs::Effect`).
4. **Dynamic Parameter Visibility (`SetParamVisibility`)**:
   - Never hide the master mode selector itself (`RenderMode`) when hiding sub-parameters at startup! Only push sub-parameter indices into the visibility toggle list.
   - Append new parameters at the **end** of the parameter list so existing Resolume compositions keep stable parameter IDs.

---

## 3. Custom OpenGL 4.1 Renderer Rules (3D / Multi-Pass Plugins)

When overriding `ProcessOpenGL(ProcessOpenGLStruct* pGL)` directly instead of using a pure `ffglqs` fragment shader:

1. **Save and Restore Host OpenGL State**:
   - Resolume shares its OpenGL context with all plugins. Always capture and restore `GL_FRAMEBUFFER_BINDING` (`pGL->HostFBO`), `GL_VIEWPORT`, `GL_DEPTH_TEST`, `GL_CULL_FACE`, `GL_BLEND`, and active texture units before returning `FF_SUCCESS`.
2. **Static Runtime Linkage (`/MT`)**:
   - Link with `/MT` in Release builds (`CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>"`) so end users never need to install Visual C++ Redistributable packages.
3. **Export `plugMain`**:
   - Always pass the module definition file (`ffgl.def` exporting `plugMain`) to the shared library target.
4. **Background / Async File Loading**:
   - Never block `ProcessOpenGL` with disk I/O or heavy parsing (`tinygltf`, `stb_image`, HDRI decoding). Decode on a worker thread and stream GPU texture/VBO uploads across frames.

---

## 4. Standard Build & Verification Workflow (Windows x64)

### Step 1: Build 64-bit Release `.dll`
```powershell
cmake -S . -B build -G "Visual Studio 17 2022" -A x64
cmake --build build --config Release
```
Verify that `<PluginName>.dll` is produced in `bin\`.

### Step 2: Deploy to Resolume `Extra Effects`
1. Resolume locks `.dll` files while running. If replacing an existing `.dll`:
   - Stop `Arena.exe` (`Stop-Process -Name Arena -Force -ErrorAction SilentlyContinue`), copy the new `.dll` to:
     `C:\Users\<USERNAME>\Documents\Resolume Arena\Extra Effects`
     (check `OneDrive\Documents\Resolume Arena\Extra Effects` as well—use `[Environment]::GetFolderPath('MyDocuments')`).
   - Restart `C:\Program Files\Resolume Arena\Arena.exe` and wait ~25–30 seconds for the MCP server to reconnect.

### Step 3: Live Visual Verification in Resolume Arena
If the `resolume-arena` MCP server is available:
1. Open or add the plugin (`clip { action: "open", source_name: "..." }` for Sources, or `effect { action: "add", effect_name: "..." }` for Effects).
2. Trigger the clip and inspect all exposed parameters with `clip { action: "get" }` or `effect { action: "get" }`.
3. Take **one snapshot per verification wave** (`monitor { action: "snapshot" }`) to confirm visual output and test key parameter changes.
4. Update the clip thumbnail (`clip { action: "thumbnail_update", layer: 1, column: 1 }`).

---

## 5. Automatic `.exe` Installer & GitHub Release Pipeline

Always provide an automatic Windows `.exe` installer alongside the portable `.zip` when releasing.

### Inno Setup Template (`installer/<PluginName>.iss`)
Use Inno Setup 6 (`C:\Users\<USER>\AppData\Local\Programs\Inno Setup 6\ISCC.exe` or `C:\Program Files (x86)\Inno Setup 6\ISCC.exe`):
- `DefaultDirName={userdocs}\Resolume Arena\Extra Effects` — automatically resolves the user's `Documents` folder (including OneDrive redirection).
- `CloseApplications=yes` and `CloseApplicationsFilter=*.dll,Arena.exe,Avenue.exe` — prevents locked DLL errors.
- `UninstallFilesDir={app}\_uninstall_<plugin_slug>` with `Attribs: hidden` — keeps `unins000.exe` out of the root `Extra Effects` folder so Resolume does not scan it as a plugin.
- Use `{autopf64}\Resolume Arena\Arena.exe` for optional post-install launch.

### Build & Test the Installer
```powershell
& "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe" "installer\<PluginName>.iss"
Start-Process -FilePath "dist\<InstallerName>.exe" -ArgumentList "/VERYSILENT","/SUPPRESSMSGBOXES","/NORESTART" -Wait
```

### Publish GitHub Release
```powershell
gh release create v<X.Y.Z> "dist\<InstallerName>.exe" "dist\<PortableZip>.zip" `
  --title "<Plugin Title> v<X.Y.Z>" `
  --notes-file "dist\release-notes.md" `
  --latest
```

---

## 6. Confirmation Rules

Ask the user for confirmation before:
- Deleting existing plugins or removing features.
- Saving a Resolume composition (`composition { action: "save", confirmed: true }`).
- Changing repository visibility (public/private) unless explicitly requested.
