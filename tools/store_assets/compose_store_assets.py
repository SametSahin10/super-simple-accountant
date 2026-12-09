#!/usr/bin/env python3
"""Render App Store & Google Play screenshots, Feature Graphics, and contact sheets."""

from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import html
import os
from pathlib import Path
import subprocess
import tempfile
from typing import List, Tuple

from PIL import Image

from store_asset_specs import (
    FEATURE_GRAPHIC_COPY,
    PLATFORM_TARGETS,
    PlatformTarget,
    SLIDES,
    SUPPORTED_LOCALES,
    SlideSpec,
)

CHROME_BIN = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
REPO_ROOT = Path(__file__).resolve().parents[2]
ARTIFACT_DIR = Path(
    "/Users/sametsahin/.gemini/antigravity/brain/b9ef3208-e0cb-4901-8a34-0f316ea54c99"
)


def _font_faces_css() -> str:
    fonts_dir = (REPO_ROOT / "google_fonts").resolve()
    weights = [
        ("PlusJakartaSans-Regular.ttf", 400),
        ("PlusJakartaSans-Medium.ttf", 500),
        ("PlusJakartaSans-SemiBold.ttf", 600),
        ("PlusJakartaSans-Bold.ttf", 700),
        ("PlusJakartaSans-ExtraBold.ttf", 800),
    ]
    blocks = []
    for filename, weight in weights:
        uri = (fonts_dir / filename).as_uri()
        blocks.append(
            f"""
@font-face {{
  font-family: 'PlusJakartaSans';
  src: url('{uri}') format('truetype');
  font-weight: {weight};
  font-style: normal;
}}"""
        )
    return "\n".join(blocks)


def _status_bar_html(chrome_type: str, dark_screen: bool, locale: str, scale: float) -> str:
    fg = "#F3F4F6" if dark_screen else "#101828"
    bar_h = int(round(46 * scale))
    font_sz = int(round(17 * scale))
    pad_x = int(round(30 * scale))
    date_text = "Cum 4 Ara" if locale == "tr" else "Fri Dec 4"

    signal_svg = f"""
<svg width="{int(22*scale)}" height="{int(14*scale)}" viewBox="0 0 22 14" fill="none">
  <rect x="0" y="9" width="4" height="5" rx="1" fill="{fg}"/>
  <rect x="6" y="6" width="4" height="8" rx="1" fill="{fg}"/>
  <rect x="12" y="3" width="4" height="11" rx="1" fill="{fg}"/>
  <rect x="18" y="0" width="4" height="14" rx="1" fill="{fg}"/>
</svg>"""
    wifi_svg = f"""
<svg width="{int(19*scale)}" height="{int(14*scale)}" viewBox="0 0 20 14" fill="none">
  <path d="M1 4.5C6.2 -0.2 13.8 -0.2 19 4.5" stroke="{fg}" stroke-width="2" stroke-linecap="round"/>
  <path d="M4.5 8C7.8 5 12.2 5 15.5 8" stroke="{fg}" stroke-width="2" stroke-linecap="round"/>
  <circle cx="10" cy="12" r="1.7" fill="{fg}"/>
</svg>"""
    battery_svg = f"""
<svg width="{int(28*scale)}" height="{int(14*scale)}" viewBox="0 0 28 14" fill="none">
  <rect x="0.75" y="0.75" width="23.5" height="12.5" rx="3.2" stroke="{fg}" stroke-opacity="0.45" stroke-width="1.5"/>
  <rect x="2.6" y="2.6" width="19.8" height="8.8" rx="2" fill="{fg}"/>
  <path d="M25.5 4.5V9.5C26.5 9.1 27 8.2 27 7C27 5.8 26.5 4.9 25.5 4.5Z" fill="{fg}" fill-opacity="0.5"/>
</svg>"""

    if chrome_type == "iphone_dynamic_island":
        island_w = int(round(122 * scale))
        island_h = int(round(34 * scale))
        return f"""
<div class="status-bar" style="height:{bar_h}px;padding:0 {pad_x}px;color:{fg};font-size:{font_sz}px;">
  <span style="font-weight:700;letter-spacing:-0.02em;">9:41</span>
  <div style="width:{island_w}px;height:{island_h}px;background:#090B0E;border-radius:999px;box-shadow:inset 0 0 0 1px rgba(255,255,255,0.08);"></div>
  <div style="display:flex;align-items:center;gap:{int(7*scale)}px;">{signal_svg}{wifi_svg}{battery_svg}</div>
</div>"""

    if chrome_type == "ipad_bezel":
        return f"""
<div class="status-bar" style="height:{bar_h}px;padding:0 {pad_x}px;color:{fg};font-size:{font_sz}px;">
  <div style="display:flex;align-items:center;gap:{int(12*scale)}px;font-weight:600;">
    <span>9:41</span>
    <span style="opacity:0.75;">{html.escape(date_text)}</span>
  </div>
  <div style="display:flex;align-items:center;gap:{int(9*scale)}px;font-weight:600;">
    {wifi_svg}<span>100%</span>{battery_svg}
  </div>
</div>"""

    if chrome_type == "android_tablet_bezel":
        return f"""
<div class="status-bar" style="height:{bar_h}px;padding:0 {pad_x}px;color:{fg};font-size:{font_sz}px;">
  <span style="font-weight:600;">9:41</span>
  <div style="display:flex;align-items:center;gap:{int(7*scale)}px;">{signal_svg}{wifi_svg}{battery_svg}</div>
</div>"""

    # android_punch_hole
    dot_sz = int(round(18 * scale))
    return f"""
<div class="status-bar" style="height:{bar_h}px;padding:0 {pad_x}px;color:{fg};font-size:{font_sz}px;">
  <span style="font-weight:600;">9:41</span>
  <div style="width:{dot_sz}px;height:{dot_sz}px;background:#0D1117;border-radius:50%;box-shadow:0 0 0 {int(2*scale)}px rgba(255,255,255,0.08);"></div>
  <div style="display:flex;align-items:center;gap:{int(7*scale)}px;">{signal_svg}{wifi_svg}{battery_svg}</div>
</div>"""


def _build_slide_html(
    target: PlatformTarget,
    slide: SlideSpec,
    locale: str,
    raw_png_path: Path,
) -> str:
    is_dark_backdrop = slide.theme == "dark"
    backdrop_path = REPO_ROOT / "tools" / "store_assets" / "backdrops" / (
        "backdrop_dark.jpg" if is_dark_backdrop else "backdrop_light.jpg"
    )
    line1, line2 = slide.titles[locale]
    subtitle = slide.subtitles[locale]

    if is_dark_backdrop:
        scrim = "linear-gradient(180deg, rgba(13,17,23,0.90) 0%, rgba(13,17,23,0.72) 34%, rgba(13,17,23,0.14) 60%, rgba(13,17,23,0.24) 100%)"
        title_color = "#F9FAFB"
        accent_color = "#8B74FF"
        sub_color = "#CBD5E1"
        screen_bg = "#0D1117"
    else:
        scrim = "linear-gradient(180deg, rgba(247,248,250,0.94) 0%, rgba(247,248,250,0.76) 34%, rgba(247,248,250,0.12) 62%, rgba(247,248,250,0.20) 100%)"
        title_color = "#101828"
        accent_color = "#6344E8"
        sub_color = "#475467"
        screen_bg = "#F7F8FA"

    scale = (target.width * target.device_width_ratio) / 430.0
    frame_w = int(round(target.width * target.device_width_ratio))
    is_tablet = target.chrome in ("ipad_bezel", "android_tablet_bezel")
    bezel = int(round((18 if is_tablet else 14) * scale))
    outer_radius = int(round((34 if is_tablet else 54) * scale))
    inner_radius = int(round((22 if is_tablet else 40) * scale))

    status_bar = _status_bar_html(
        chrome_type=target.chrome,
        dark_screen=is_dark_backdrop,
        locale=locale,
        scale=scale,
    )

    return f"""<!doctype html>
<html>
<head>
<meta charset="utf-8">
<style>
{_font_faces_css()}
* {{ box-sizing: border-box; margin: 0; padding: 0; }}
body {{
  width: {target.width}px;
  height: {target.height}px;
  overflow: hidden;
  position: relative;
  font-family: 'PlusJakartaSans', -apple-system, sans-serif;
  background-color: {screen_bg};
}}
.backdrop {{
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
}}
.scrim {{
  position: absolute;
  inset: 0;
  background: {scrim};
}}
.header {{
  position: absolute;
  top: {target.header_top_px}px;
  left: 64px;
  right: 64px;
  text-align: center;
  z-index: 3;
}}
.headline {{
  font-size: {target.headline_px}px;
  line-height: 1.06;
  font-weight: 800;
  letter-spacing: -0.03em;
  color: {title_color};
}}
.headline .accent {{
  display: block;
  color: {accent_color};
}}
.subtitle {{
  margin-top: {int(round(target.subtitle_px * 0.55))}px;
  font-size: {target.subtitle_px}px;
  line-height: 1.3;
  font-weight: 500;
  color: {sub_color};
}}
.device-wrap {{
  position: absolute;
  top: {target.device_top_px}px;
  left: 50%;
  transform: translateX(-50%);
  width: {frame_w}px;
  padding: {bezel}px;
  border-radius: {outer_radius}px;
  background: linear-gradient(155deg, #2D333B 0%, #161B22 50%, #0B0E14 100%);
  box-shadow:
    0 52px 110px rgba(8, 15, 22, 0.36),
    0 18px 38px rgba(8, 15, 22, 0.20),
    inset 0 0 0 2px rgba(255, 255, 255, 0.14);
  z-index: 2;
}}
.screen {{
  width: 100%;
  border-radius: {inner_radius}px;
  overflow: hidden;
  background: {screen_bg};
  display: flex;
  flex-direction: column;
}}
.status-bar {{
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: {screen_bg};
  width: 100%;
  flex-shrink: 0;
}}
.raw-img {{
  width: 100%;
  height: auto;
  display: block;
}}
</style>
</head>
<body>
  <img class="backdrop" src="{backdrop_path.as_uri()}" />
  <div class="scrim"></div>
  <div class="header">
    <h1 class="headline">{html.escape(line1)}<span class="accent">{html.escape(line2)}</span></h1>
    <p class="subtitle">{html.escape(subtitle)}</p>
  </div>
  <div class="device-wrap">
    <div class="screen">
      {status_bar}
      <img class="raw-img" src="{raw_png_path.resolve().as_uri()}" />
    </div>
  </div>
</body>
</html>"""


def _build_feature_graphic_html(locale: str) -> str:
    backdrop_path = REPO_ROOT / "tools" / "store_assets" / "backdrops" / "play_feature_bg.jpg"
    icon_path = REPO_ROOT / "assets" / "icons" / "app_icon_rounded.png"
    brand, line1, line2 = FEATURE_GRAPHIC_COPY[locale]

    return f"""<!doctype html>
<html>
<head>
<meta charset="utf-8">
<style>
{_font_faces_css()}
* {{ box-sizing: border-box; margin: 0; padding: 0; }}
body {{
  width: 1024px;
  height: 500px;
  overflow: hidden;
  position: relative;
  font-family: 'PlusJakartaSans', -apple-system, sans-serif;
  background: #0D1117;
}}
.bg {{
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
}}
.scrim {{
  position: absolute;
  inset: 0;
  background: linear-gradient(90deg, rgba(16,13,34,0.92) 0%, rgba(16,13,34,0.76) 55%, rgba(16,13,34,0.24) 100%);
}}
.content {{
  position: relative;
  z-index: 2;
  height: 100%;
  padding: 58px 66px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  max-width: 720px;
}}
.brand-row {{
  display: flex;
  align-items: center;
  gap: 18px;
  margin-bottom: 24px;
}}
.app-icon {{
  width: 74px;
  height: 74px;
  border-radius: 18px;
  box-shadow: 0 12px 30px rgba(0, 0, 0, 0.45);
}}
.brand-name {{
  font-size: 28px;
  font-weight: 700;
  color: #F3F4F6;
  letter-spacing: -0.02em;
}}
.tagline {{
  font-size: 62px;
  line-height: 1.08;
  font-weight: 800;
  letter-spacing: -0.03em;
  color: #FFFFFF;
}}
.tagline .accent {{
  display: block;
  color: #8B74FF;
}}
</style>
</head>
<body>
  <img class="bg" src="{backdrop_path.as_uri()}" />
  <div class="scrim"></div>
  <div class="content">
    <div class="brand-row">
      <img class="app-icon" src="{icon_path.as_uri()}" />
      <span class="brand-name">{html.escape(brand)}</span>
    </div>
    <h1 class="tagline">{html.escape(line1)}<span class="accent">{html.escape(line2)}</span></h1>
  </div>
</body>
</html>"""


def _render_chrome(html_content: str, width: int, height: int, out_png: Path) -> Path:
    out_png.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as tmp:
        tmp.write(html_content)
        tmp_path = Path(tmp.name)

    try:
        subprocess.run(
            [
                CHROME_BIN,
                "--headless=new",
                "--disable-gpu",
                "--hide-scrollbars",
                "--no-sandbox",
                "--allow-file-access-from-files",
                "--force-device-scale-factor=1",
                f"--window-size={width},{height}",
                f"--screenshot={out_png}",
                tmp_path.as_uri(),
            ],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    finally:
        tmp_path.unlink(missing_ok=True)

    # Convert to strict RGB PNG (App Store Connect rejects alpha channels).
    with Image.open(out_png) as img:
        if img.size != (width, height):
            img = img.resize((width, height), Image.Resampling.LANCZOS)
        rgb = img.convert("RGB")
        rgb.save(out_png, format="PNG", optimize=True)

    return out_png


def _build_contact_sheet(
    image_paths: List[Path],
    out_path: Path,
    cols: int = 3,
    thumb_width: int = 560,
    pad: int = 24,
) -> Path:
    thumbs: List[Image.Image] = []
    for path in image_paths:
        with Image.open(path) as img:
            ratio = thumb_width / img.width
            thumb = img.convert("RGB").resize(
                (thumb_width, int(round(img.height * ratio))),
                Image.Resampling.LANCZOS,
            )
            thumbs.append(thumb)

    rows = (len(thumbs) + cols - 1) // cols
    cell_h = max(t.height for t in thumbs)
    sheet_w = cols * thumb_width + (cols + 1) * pad
    sheet_h = rows * cell_h + (rows + 1) * pad

    sheet = Image.new("RGB", (sheet_w, sheet_h), (240, 243, 245))
    for idx, thumb in enumerate(thumbs):
        r = idx // cols
        c = idx % cols
        x = pad + c * (thumb_width + pad)
        y = pad + r * (cell_h + pad)
        sheet.paste(thumb, (x, y))

    out_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out_path, format="PNG", optimize=True)
    return out_path


def _verify_png(path: Path, expected_size: Tuple[int, int]) -> None:
    with Image.open(path) as img:
        if img.size != expected_size:
            raise AssertionError(
                f"{path}: expected size {expected_size}, got {img.size}"
            )
        if img.mode != "RGB":
            raise AssertionError(f"{path}: expected RGB mode, got {img.mode}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--locales",
        nargs="+",
        default=list(SUPPORTED_LOCALES),
        choices=list(SUPPORTED_LOCALES),
    )
    parser.add_argument(
        "--targets",
        nargs="+",
        default=list(PLATFORM_TARGETS.keys()),
        choices=list(PLATFORM_TARGETS.keys()),
    )
    args = parser.parse_args()

    out_root = REPO_ROOT / "store_assets"
    jobs: List[Tuple[str, int, int, Path]] = []
    expected_checks: List[Tuple[Path, Tuple[int, int]]] = []

    for target_key in args.targets:
        target = PLATFORM_TARGETS[target_key]
        for locale in args.locales:
            for slide in SLIDES:
                raw_png = (
                    REPO_ROOT
                    / "test"
                    / "screenshots"
                    / target.raw_dir
                    / locale
                    / slide.raw_filename
                )
                if not raw_png.exists():
                    raise FileNotFoundError(f"Missing raw capture: {raw_png}")

                out_png = (
                    out_root
                    / target.output_subdir
                    / locale
                    / f"{slide.slide_id}.png"
                )
                html_doc = _build_slide_html(target, slide, locale, raw_png)
                jobs.append((html_doc, target.width, target.height, out_png))
                expected_checks.append((out_png, (target.width, target.height)))

    for locale in args.locales:
        fg_png = out_root / "play_feature" / locale / "feature_graphic.png"
        fg_html = _build_feature_graphic_html(locale)
        jobs.append((fg_html, 1024, 500, fg_png))
        expected_checks.append((fg_png, (1024, 500)))

    print(f"Rendering {len(jobs)} store creatives with Chrome...")
    with ThreadPoolExecutor(max_workers=6) as pool:
        futures = [
            pool.submit(_render_chrome, html_doc, w, h, path)
            for html_doc, w, h, path in jobs
        ]
        for future in as_completed(futures):
            future.result()

    for path, size in expected_checks:
        _verify_png(path, size)
    print(f"Verified {len(expected_checks)} PNG exports (exact dimensions & RGB).")

    contact_dir = out_root / "contact_sheets"
    for target_key in args.targets:
        target = PLATFORM_TARGETS[target_key]
        for locale in args.locales:
            slide_paths = [
                out_root / target.output_subdir / locale / f"{s.slide_id}.png"
                for s in SLIDES
            ]
            sheet_path = contact_dir / f"contact_sheet_{target_key}_{locale}.png"
            _build_contact_sheet(slide_paths, sheet_path)
            if ARTIFACT_DIR.exists():
                (ARTIFACT_DIR / sheet_path.name).write_bytes(sheet_path.read_bytes())

    if ARTIFACT_DIR.exists():
        for locale in args.locales:
            fg_src = out_root / "play_feature" / locale / "feature_graphic.png"
            fg_dst = ARTIFACT_DIR / f"play_feature_{locale}.png"
            fg_dst.write_bytes(fg_src.read_bytes())

    print("Built contact sheets and synced copies to artifact directory.")


if __name__ == "__main__":
    main()
