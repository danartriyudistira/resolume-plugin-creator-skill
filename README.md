# Resolume Plugin Creator — AI Skill

End-to-end AI skill (`SKILL.md` + C++/Inno Setup templates) for building, verifying, packaging, and releasing **FFGL 2.x (OpenGL 4.1 Core)** plugins for **Resolume Arena & Avenue**.

## Quick Install on Any Machine

### Windows (PowerShell)
```powershell
git clone https://github.com/danartriyudistira/resolume-plugin-creator-skill.git "$env:USERPROFILE\.config\opencode\skills\resolume-plugin-creator"
```

Or run the included installer script:
```powershell
git clone https://github.com/danartriyudistira/resolume-plugin-creator-skill.git
cd resolume-plugin-creator-skill
.\install-skill.ps1
```

## What This Skill Enforces

1. **Source vs Effect Architecture**:
   - 2D Effects (`ffglqs::Effect`) only process `inputTexture` and never duplicate 3D model loading.
   - 3D rendering styles (Point Cloud, Wireframe, Matcap) belong as `Render Mode` options inside the 3D Source plugin (`ffglqs::Source`).
2. **Zero Shader Compile Traps**:
   - Never redeclare `ffglqs` auto-generated parameter uniforms in GLSL.
   - `ParamOption` uniforms are `float` in GLSL (compared via `> 0.5`, `> 1.5`).
   - Master mode selectors are excluded from hidden sub-parameter index lists (`SetParamVisibility`).
3. **OpenGL 4.1 State Hygiene & `/MT` Static Linking**:
   - Restores Resolume's host FBO, viewport, blend, cull, and depth state.
   - Builds self-contained 64-bit `.dll` binaries without requiring VC++ Redistributable installs.
4. **Live Resolume Arena Verification**:
   - Copies `.dll` to `Documents\Resolume Arena\Extra Effects`, restarts Arena when locked, and verifies output via MCP snapshots.
5. **Inno Setup `.exe` Auto-Installer + GitHub Release**:
   - Generates an automatic `.exe` installer targeting `{userdocs}\Resolume Arena\Extra Effects` with hidden uninstaller metadata (`_uninstall_<slug>`).

## Repository Contents

- `SKILL.md` — Main skill instruction file automatically loaded by OpenCode / AI agents.
- `templates/EffectPluginTemplate.cpp` — Clean `ffglqs::Effect` starter template.
- `templates/InstallerTemplate.iss` — Inno Setup 6 auto-installer script for Resolume `Extra Effects`.
- `install-skill.ps1` — One-command installer for new machines (`.config\opencode\skills` and `.agents\skills`).
