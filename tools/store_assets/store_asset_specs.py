"""Configuration for App Store & Google Play screenshot composition."""

from dataclasses import dataclass
from typing import Dict, List, Tuple


@dataclass(frozen=True)
class PlatformTarget:
    key: str
    width: int
    height: int
    chrome: str
    raw_dir: str
    output_subdir: str
    headline_px: int
    subtitle_px: int
    header_top_px: int
    device_top_px: int
    device_width_ratio: float


PLATFORM_TARGETS: Dict[str, PlatformTarget] = {
    "ios_iphone67": PlatformTarget(
        key="ios_iphone67",
        width=1290,
        height=2796,
        chrome="iphone_dynamic_island",
        raw_dir="raw",
        output_subdir="ios_iphone67",
        headline_px=112,
        subtitle_px=42,
        header_top_px=120,
        device_top_px=540,
        device_width_ratio=0.80,
    ),
    "ios_ipad13": PlatformTarget(
        key="ios_ipad13",
        width=2064,
        height=2752,
        chrome="ipad_bezel",
        raw_dir="raw_ipad",
        output_subdir="ios_ipad13",
        headline_px=126,
        subtitle_px=46,
        header_top_px=110,
        device_top_px=510,
        device_width_ratio=0.79,
    ),
    "android_phone": PlatformTarget(
        key="android_phone",
        width=1080,
        height=1920,
        chrome="android_punch_hole",
        raw_dir="raw",
        output_subdir="android_phone",
        headline_px=76,
        subtitle_px=28,
        header_top_px=64,
        device_top_px=330,
        device_width_ratio=0.64,
    ),
    "android_tablet7": PlatformTarget(
        key="android_tablet7",
        width=1200,
        height=1600,
        chrome="android_tablet_bezel",
        raw_dir="raw_ipad",
        output_subdir="android_tablet7",
        headline_px=74,
        subtitle_px=28,
        header_top_px=64,
        device_top_px=296,
        device_width_ratio=0.79,
    ),
    "android_tablet10": PlatformTarget(
        key="android_tablet10",
        width=1600,
        height=2134,
        chrome="android_tablet_bezel",
        raw_dir="raw_ipad",
        output_subdir="android_tablet10",
        headline_px=98,
        subtitle_px=36,
        header_top_px=86,
        device_top_px=396,
        device_width_ratio=0.79,
    ),
}


@dataclass(frozen=True)
class SlideSpec:
    slide_id: str
    raw_filename: str
    theme: str  # "light" or "dark"
    titles: Dict[str, Tuple[str, str]]  # locale -> (line1, accent_line2)
    subtitles: Dict[str, str]


SLIDES: List[SlideSpec] = [
    SlideSpec(
        slide_id="01_talk_to_track",
        raw_filename="01_talk_to_track.png",
        theme="light",
        titles={
            "en": ("Talk to", "track spending."),
            "tr": ("Konuşarak", "anında kaydet."),
        },
        subtitles={
            "en": "Speak one or multiple expenses in any language",
            "tr": "Tek seferde bir veya daha fazla harcama ekle",
        },
    ),
    SlideSpec(
        slide_id="02_snap_receipt",
        raw_filename="02_snap_receipt.png",
        theme="light",
        titles={
            "en": ("Snap any", "paper receipt."),
            "tr": ("Fişini çek,", "otomatik işle."),
        },
        subtitles={
            "en": "Detects merchant, category, date & line items",
            "tr": "Mağaza, kategori, tarih ve kalemler otomatik",
        },
    ),
    SlideSpec(
        slide_id="03_monthly_dashboard",
        raw_filename="03_monthly_dashboard.png",
        theme="light",
        titles={
            "en": ("See every", "dollar clearly."),
            "tr": ("Aylık özet", "tek bakışta net."),
        },
        subtitles={
            "en": "Clean monthly balance, income & expense overview",
            "tr": "Gelir, gider ve net bakiye her an elinin altında",
        },
    ),
    SlideSpec(
        slide_id="04_visual_reports",
        raw_filename="04_visual_reports.png",
        theme="light",
        titles={
            "en": ("Know where", "money goes."),
            "tr": ("Paranın yönünü", "kolayca gör."),
        },
        subtitles={
            "en": "Visual spending trends & category breakdowns",
            "tr": "Gelir-gider grafikleri ve kategori dağılımı",
        },
    ),
    SlideSpec(
        slide_id="05_export_share",
        raw_filename="05_export_share.png",
        theme="light",
        titles={
            "en": ("Export PDF", "& CSV anytime."),
            "tr": ("PDF ve CSV", "anında dışa aktar."),
        },
        subtitles={
            "en": "Crisp multi-page statements & spreadsheets in one tap",
            "tr": "Çok sayfalı raporlar ve tablolar tek dokunuşta",
        },
    ),
    SlideSpec(
        slide_id="06_dark_mode",
        raw_filename="06_dark_mode.png",
        theme="dark",
        titles={
            "en": ("Calm, ad-free", "& Dark Mode."),
            "tr": ("Reklamsız", "Karanlık Mod."),
        },
        subtitles={
            "en": "Local-first speed, 5 free smart logs & optional sync",
            "tr": "Cihaz öncelikli hız, 5 ücretsiz akıllı kayıt ve yedekleme",
        },
    ),
]


FEATURE_GRAPHIC_COPY: Dict[str, Tuple[str, str, str]] = {
    "en": (
        "Super Simple Accountant",
        "Talk or snap.",
        "Budget tracked. Zero ads.",
    ),
    "tr": (
        "Kolay Muhasebe",
        "Konuş veya çek.",
        "Bütçen kontrol altında.",
    ),
}

SUPPORTED_LOCALES = ("en", "tr")
