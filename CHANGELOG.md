# Changelog

All notable changes in **NevlyaRX** (derived from [LumeGX-RDNA1](https://github.com/gabztoo/LumeGX-RDNA1) `1.0.17`, `GPL-3.0-or-later`).

For the upstream history prior to this fork, see [LumeGX-RDNA1](https://github.com/gabztoo/LumeGX-RDNA1/blob/main/CHANGELOG.md).

## [0.1.0] - 2026-12-31

### Added
- **`launch-rx5500m.cmd`**: verified direct-launch script for 4 GB RX 5500M (RDNA 1) + Ryzen 5 5600H (`--console series-s --stream-budget 2000`, `LARP_LOCAL_SHADOW_CAP=1`, `LARP_ALIAS_CLEAR_UAV=all`, `LARP_KEPT_MIPS_MB=512`, `LARP_POOL_TELL_LOADS=0`, XeSS upscaler only, no launcher/FG).
- **4 GiB kept-mip cap and working-set floor** (`crates/larp-gpu/src/mips.rs`, `crates/larp-gpu/src/mips/compact.rs`): preserves a 96 MiB reusable mip floor during compaction and pressure trimming on adapters under 5 GiB VRAM; default cap set to 128 MiB (`LARP_KEPT_MIPS_MB=512` used in the launch profile).
- **4 GiB card-copy placement ceiling** (`crates/larp-gpu/src/cardmem.rs`): lowers early buffer-copy placement ceiling from 80% to 68% on adapters under 5 GiB VRAM.
- **English-only NevlyaRX `README.md`** with measured RX 5500M benchmarks, optimized `settings.ini` preset, build guide, and full upstream credits.

### Changed
- **Hard-disabled all frame-generation backends** (`crates/larp-gpu/src/dlssfg.rs`, `DISABLE_ALL_FG = true`) — DLSS FG, FSR FG, MVFG, and HelixSR — to eliminate severe texture flickering, missing assets, and stalls on 4 GB VRAM.
- Replaced the upstream `CHANGELOG.md` and removed `CLAUDE.md` to keep the repository root clean and English-only.

### Measured Results (RX 5500M 4 GB, Ryzen 5 5600H)
- **47m55s** continuous session without a crash or GPU hang (`exit code 0x0`).
- **720p native (no FG):** locked **30.0 fps**, **0 MB** paged to system RAM (`3,720–3,732 MB` VRAM reported vs `3,445 MB` WDDM budget).
- **1080p XeSS Quality (`720p → 1080p`, `LARP_LOCAL_SHADOW_CAP=1`, no FG):** ~**4,427 MB** VRAM used / **484 MB** paged (~200 MB saved vs native 1080p), `DrawableStore` max hold **0.81 s** (`Archive`: **1.32 s**, `waiting=0`).
