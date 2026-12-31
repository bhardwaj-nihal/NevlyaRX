# NevlyaRX

**NevlyaRX** is a **4 GB VRAM / AMD Radeon RX 5000 (RDNA 1)** focused fork derived from [LumeGX-RDNA1](https://github.com/gabztoo/LumeGX-RDNA1) (`1.0.17`), tuned and tested on an **AMD Radeon RX 5500M (4 GB VRAM)** + **Ryzen 5 5600H (6C/12T)**.

Based on [LumeGX](https://github.com/gabztoo/LumeGX-RDNA1) and its contributors (`GPL-3.0-or-later`).

**This repository contains no game files, code, or assets.** You need your own copy of the game. It is not affiliated with or endorsed by the game's developer or publisher.

---

## Status (RX 5500M 4 GB, Ryzen 5 5600H, Windows 11)

- **Windows WDDM VRAM budget:** `3,445 MB` (no mesh shaders, no barycentrics, no RT 1.1)
- **Stability:** **47m55s** longest continuous run without a crash or GPU hang (`exit code 0x0`)
- **720p native (no FG):** locked **30.0 fps** (`33.3 ms`), **0 MB** paged to system RAM (`3,720–3,732 MB` used)
- **1080p native TAA2 (no FG):** **20.9–21.4 fps** (~3.2k draws/frame), **28m41s** clean run
- **1080p with XeSS Quality (`720p → 1080p`, no FG, `LARP_LOCAL_SHADOW_CAP=1`):** ~**4,427 MB** used / **484 MB** paged (~170–200 MB less VRAM than native 1080p), **15–16 fps** in heavy 6.7k–7.6k draw scenes (**17–20 fps** typical)
- **Asset streaming:** `DrawableStore` max loader hold reduced from **119.5 s → 0.81 s** (`Archive`: `1.32 s`, `waiting=0`)
- **Known remaining limitation:** rare minor texture flicker in a few spots (expected tradeoff from `LARP_PS_NONUNIFORM_FIRST_LANE=1`, which must stay enabled on RDNA 1 to prevent `DXGI_ERROR_DEVICE_HUNG`).

> **Note:** A custom **NevlyaRX Launcher** is planned next. For now, launch directly using [`launch-rx5500m.cmd`](launch-rx5500m.cmd).

---

## Changes Made in NevlyaRX (2026-12-30 – 2026-12-31)

Derived from `LumeGX-RDNA1` v1.0.17:

1. **4 GiB card-copy placement ceiling (`crates/larp-gpu/src/cardmem.rs`):** lowered from **80% → 68%** on adapters reporting `< 5 GiB` dedicated VRAM (leaves more room for streamed textures and render targets).
2. **4 GiB kept-mip cap & working-set floor (`crates/larp-gpu/src/mips.rs`, `crates/larp-gpu/src/mips/compact.rs`):** preserves a **96 MiB kept-mip floor** during compaction and pressure trimming so persistent VRAM pressure does not wipe the reusable texture cache. Default cap is `128 MiB` on `< 5 GiB` cards (overridden to `512 MiB` via `LARP_KEPT_MIPS_MB=512` in the launch script).
3. **Frame generation hard-disabled (`crates/larp-gpu/src/dlssfg.rs`):** disabled all FG backends (`DISABLE_ALL_FG = true`) — DLSS FG, FSR FG, MVFG, and HelixSR — because FG caused severe texture flickering, asset disappearance, and stalls on 4 GB VRAM.
4. **Direct launch script (`launch-rx5500m.cmd`):** runs `larp.exe` directly without extra launcher/FG runtimes (`target\ffx-fg-v2.4.0\`, `dlss\`, `helixsr\`, `amd_fidelityfx_framegeneration_dx12.dll`, `libxess_fg.dll`, `libxell.dll` removed).

---

## Quick Start

### 1. Build

Requirements: Windows 10/11 x64, Rust `1.98.1` (pinned in [`rust-toolchain.toml`](rust-toolchain.toml)), Visual Studio 2022 C++ Build Tools, and Windows 10/11 SDK (`dxc.exe`).

```powershell
.\build-windows.cmd -Package larp
```

This builds `target\release\larp.exe` and compiles replacement shaders into `target\shader-replace\`.

### 2. Required Runtime Files

- **Agility SDK (`D3D12Core.dll`, `d3d12SDKLayers.dll` 1.620):** place in `target\release\D3D12\`
- **XeSS upscaler only (`libxess.dll`):** place in `target\release\xess\` *(do **not** add `libxess_fg.dll` or `libxell.dll`)*

### 3. Launch

Edit `GAME=` in [`launch-rx5500m.cmd`](launch-rx5500m.cmd) to point to your `game_scarlett_master.exe`, then run:

```cmd
launch-rx5500m.cmd
```

---

## Optimized Preset (RX 5500M 4 GB)

### Launch Flags (`launch-rx5500m.cmd`)

| Variable / Flag | Value | Purpose |
|---|---|---|
| `--console` | `series-s` | Lighter memory & shader target |
| `--stream-budget` | `2000` | Prevents loader deadlocks seen at `1500` auto |
| `LARP_XESS_PATH` | `target\release\xess` | XeSS upscaler (`libxess.dll` only) |
| `LARP_SHADER_REPLACE` | `target\shader-replace` | Compiled RDNA 1 replacement shaders |
| `LARP_LOCAL_SHADOW_CAP` | `1` | Caps local lamp shadow maps from 12 → 1 (~201 MB VRAM saved, holds dropped to ~0.8 s) |
| `LARP_ALIAS_CLEAR_UAV` | `all` | Zero-clears discarded pooled textures to stop stale-data flicker |
| `LARP_KEPT_MIPS_MB` | `512` | Keeps reusable texture mip cache warm (with 96 MiB floor) |
| `LARP_POOL_TELL_LOADS` | `0` | Prevents texture detail from wedging at 100% pool (fixes flat clay road seams) |
| `LARP_MESH_RECORDS_MB` | `128` | Prevents large mesh batches from dropping geometry |
| `LARP_MESH_RECORDS_BATCH` | `32` | Batched indirect mesh execution for RDNA 1 |
| `LARP_DRAWN_CAP` | `0` | Keeps all previously drawn pipelines ready |
| `LARP_GEOMETRY_CHUNK_MB` | `0.25` | Smaller geometry allocations for 4 GB VRAM |
| `LARP_TEXHEAP_LEAN` | `1` | Keeps less unused space in streamed texture heaps |
| `LARP_SHARE_WRITTEN` | `auto` | Shares small GPU-written buffers |
| `LARP_SHARE_UPLOADED` | `auto` | Packs small uploaded copies |

### Recommended `settings.ini`

Path: `%LOCALAPPDATA%\larp\data\7952987A\settings.ini`

```ini
[picture]
resolution = 1920x1080
upscaler = xess
upscaler_mode = quality
upscaler_sharpening = 0.4
frame_rate = 30
frame_generation = off
field_of_view = 90%
antilag2 = on
taa = 2
lighting = simple
motion_blur = off
vignette = off
film_grain = off
lens_flares = off
scaling_mode = 29/30
texture_detail = 2 levels down
manual_mip_bias = -1
crowd_density = 25%
traffic_density = 25%
lod_scale = default
grass_lod = 0.5

[untested]
# Shadows (all minimized / off)
directional_shadow_quality = low
shadow_soft_shadows = low
local_shadow_quality = low
directional_screen_space_shadow_quality = 0
world_height_shadow_quality = 0
rt_directional_shadows = low
rt_local_shadows = low
rt_lod_light_shadows = off
rt_dynamic_shadows = off
shadow_alpha_shadow_quality = low
shadow_alpha_tinted_shadows = off
shadow_grass_shadows = low
shadow_long_shadows = off
shadow_particle_shadows = off

# Lighting, reflections, occlusion, volumetrics
global_illumination_quality = low
lighting_quality = medium
reflection_quality = low
mirror_quality = low
alpha_transmission = low
ssro_sample_count = 2
subsurface_scatter_quality = low
volumetrics_quality = low
volumetrics_lighting_quality = low
volumetrics_raymarch_resolution_unclamped = off
timecycle_quality = low
bvh_quality = low

# Geometry, foliage, hair, particles, effects
tessellation = low
tree_tessellation_enabled = off
pom_quality = low
deepsurface_quality = low
decal_quality = medium
tree_quality = medium
imposter_quality = medium
particle_quality = low
fur_display_quality = low
hair_gpu_memory_budget = low
hair_simulation_quality = low
damage_models_enabled = on
vehicle_hd_count = 0
map_msaa = off
vrs_enabled = off

# Water
water_quality = low
water_lighting_quality = low
water_reflection_res_x = 256
water_reflection_res_y = 128
water_reflection_ssr = off
water_simulation_quality = low
water_surface_wave_sim_quality = low
water_tessellation_quality = low

# 4 GB VRAM asset caps
decoration_resolution_shift = 1
ped_max_texture_quality = low
ped_prop_max_texture_quality = low
vehicle_max_texture_quality = low
weapon_max_texture_quality = low
max_tex_upgrades_per_frame = 5
lens_flares_screen_res_div_exponent = 4
draw_scale = 80%
borderless = on
```

> **Tip for 0 MB paged RAM / locked 30 FPS:** change `resolution = 1280x720` and `upscaler = off`.

---

## Credits & License

NevlyaRX is derived from **[LumeGX-RDNA1](https://github.com/gabztoo/LumeGX-RDNA1)** and carries over all upstream attribution:

- **[LumeGX-RDNA1](https://github.com/gabztoo/LumeGX-RDNA1)** and its contributors (`GPL-3.0-or-later`, with additional terms under sections 7(b) and 7(c) — see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
- **[AMER](https://github.com/MorizBrasco/amer)** (v6.1.4) — design reference for the 4 GiB copy-placement ceiling and kept-mip working-set floor.
- **[VIctory](https://github.com/Marvisak/VIctory)** by Marvisak and contributors (`GPL-3.0-or-later`).
- **[gamingwithhomie/larp](https://github.com/gamingwithhomie/larp)**, **[larp-amd](https://github.com/iceboerg00/larp-amd)**, and **[larpcity/larp](https://github.com/larpcity/larp)** and their contributors (including c0ldpiston, MrHumanRebel, and AMD's **[FidelityFX SDK](https://github.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK)**, `MIT`, see [NOTICE](NOTICE)).
- **[clancy-larp](https://github.com/ka1qux/clancy-larp)** by ka1qux and contributors.
- **[Darner](https://github.com/tyr0nsur/Darner)** and contributors (`GPL-3.0-or-later`).
- **[Old Wolf](https://github.com/bymsec/victory-rx580)** (VIctory for the RX 580).
- **[Larp-Navi](https://github.com/kazin1898/Larp-Navi)** by kazin1898 and contributors (`GPL-3.0-or-later`).
- **[AURIX RX](https://github.com/1Pinex/AURIX-RX)** (`GPL-3.0`).
- **[PengVIn](https://git.gtahub.st/joshdude/PengVIn)** (`GPL-3.0`).
- **[VODKA](https://github.com/skuza-oss/vodka)** (`GPL-3.0`).
- **[Mandy](https://git.gtahub.st/Mandy/Mandy)** (`GPL-3.0-or-later`).
- **icyFri** for the low-VRAM memory ordering study.
- **[VIda-LARP](https://github.com/Zelbrad/VIda-LARP)** (`GPL-3.0`) by Zelbrad.
- **[Whiskey](https://github.com/nerofrizzy/Whiskey)** (`GPL-3.0`) by frizzynero.
- **[ReVIctory](https://github.com/ReTerryDavis/ReVIctory)** (`GPL-3.0`).
- **[ravana](https://github.com/iamsandakelum/ravana)** (`GPL-3.0`) by Sandakelum Senevirathna.
- **[XCL](https://github.com/ivall/xcl)** by ivall and contributors (`GPL-2.0-only`) as behavioral reference.
- **[LumeGX Vista](https://github.com/dgm21/LumeGX-Vista)** launcher by [dgm21](https://github.com/dgm21) (`GPL-3.0-or-later`, see `apps/larp-launcher/CREDITS.md`).

Licensed under **GPL-3.0-or-later** with the additional terms in [NOTICE](NOTICE). See [LICENSE](LICENSE) for full details.
