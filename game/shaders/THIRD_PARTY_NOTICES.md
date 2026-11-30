# Third-Party Shader & Procedural Graphics Notices

Procedural shaders and baked textures in `game/shaders/` and `game/assets/art/textures/` adapt techniques and formulas from the following MIT-licensed sources:

## 1. gokayfem/glsl-studies
- Source: https://github.com/gokayfem/glsl-studies
- License: MIT License, Copyright (c) 2026 Gökay Aydoğan
- Adapted studies:
  - `print/lib/09_graphite_catching_on_paper_tooth.glsl` — paper pulp height, cellulose strands, directional relief lighting, and paper-tooth graphite hatching (`paper_tooth.png`, `paper_grain.gdshader`, `hand_drawn.gdshader`).
  - `print/lib/07_watercolor_pigment_gathering_at_a_drying_edge.glsl` & `print/lib/08_watercolor_backrun_bloom.glsl` — domain-warped pigment-gathering drying rims on the wake front and sleep haze edges (`hand_drawn.gdshader`, `sleep_haze.gdshader`).
  - `print/lib/05_offset_halftone_rosette.glsl` & `print/lib/06_misregistered_colour_separations.glsl` — rotated halftone dot screens and slight plate misregistration for Mug Roasters Co. corporate visuals (`halftone_print.gdshader`).
  - `print/lib/10_dry_brush_bristle_skips.glsl` — dry-brush bristle skip breaks along strokes (`dry_brush_trail.gdshader`).
  - `liquids/lib/14_rain_rings_on_a_pond.glsl` — 3×3 cell expanding damped capillary rain rings distorting reflections (`rain_puddle.gdshader`).
  - `wear/lib/07_hard_water_rings.glsl` — pinned rim and inner terrace coffee-ring stain generation (`coffee_ring.png`).
  - `common/wind.glsl` — steady periodic damped-spring harmonic gust response and persistent spatial wave lag (`noise.gdshaderinc`, `wind_gust.gd`, `wind_sway.gdshader`).
  - `food/lib/06_espresso_crema_and_latte_art.glsl`, `foams/lib/10_cappuccino_microfoam_drainage.glsl`, `granular/lib/08_roasted_coffee_grounds_heap.glsl`, `thermal/lib/04_laminar_to_turbulent_candle_flame.glsl` — 2D stylized minigame surface shaders (`brew_bed.gdshader`, `foam_boil.gdshader`, `chalk_flame.gdshader`).
  - `vfx_stylized/lib/02_emerald_venom_acid_splash.glsl` & `vfx_palette/lib/04_arcane_ground_slam_sigil.glsl` — 2D cel-stepped ink-outlined splash crown and radial burst (`wake_splash.gdshader`).

## 2. David Hoskins — Hash without Sine
- Source: https://www.shadertoy.com/view/4djSRW (as referenced in `gokayfem/glsl-studies/THIRD_PARTY_NOTICES.md`)
- License: MIT License
- Used for sine-free hash primitives (`ab_hash`, `ab_hash2`) in `noise.gdshaderinc` and derived shaders to avoid mobile GPU precision banding.
