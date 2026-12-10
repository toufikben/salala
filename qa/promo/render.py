"""Assemble the promo clips from the captured screenshots.

Runs on the GitHub runner only. Seven clips, four styles, one function (or
one story) each:

- slideshow  — held shots with crossfades (the product tour)
- kenburns   — slow zoom over each shot (the health and puppy stories)
- storycards — full-frame title cards between shots (short narrated arcs)

Every clip is built from real emulator captures of the shipped app; the
title bars are the only graphics added. Output is 1080x1920 (9:16) MP4.
Captions are English: the runner's text tools cannot shape Arabic, and a
caption that renders disconnected letters would be worse than none.
"""

import subprocess
import sys
import textwrap
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

SHOTS = Path(sys.argv[1] if len(sys.argv) > 1 else "promo-shots")
OUT = Path(sys.argv[2] if len(sys.argv) > 2 else "promo-out")
OUT.mkdir(parents=True, exist_ok=True)

W, H = 1080, 1920
FPS = 30
HOLD = 54  # frames per shot (~1.8s at 30fps)
FADE = 14  # crossfade frames between items

BRAND = (154, 52, 18)  # the 2026 seed orange, as a card ground

FONT_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FONT_REG = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"


def font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()


def crop_9x16(img: Image.Image) -> Image.Image:
    target_ratio = W / H
    w, h = img.size
    if w / h > target_ratio:
        new_w = int(h * target_ratio)
        left = (w - new_w) // 2
        img = img.crop((left, 0, left + new_w, h))
    else:
        new_h = int(w / target_ratio)
        top = (h - new_h) // 2
        img = img.crop((0, top, w, top + new_h))
    return img.resize((W, H))


def framed(shot: Path, title: str, subtitle: str) -> Image.Image:
    """One shot as a 9:16 frame: center-cropped, with its title bar."""
    img = crop_9x16(Image.open(shot).convert("RGB"))
    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    bar_h = 300
    for y in range(bar_h):
        alpha = int(190 * (1 - y / bar_h))
        draw.line([(0, H - bar_h + y), (W, H - bar_h + y)], fill=(0, 0, 0, alpha))
    draw = ImageDraw.Draw(overlay)
    draw.text((48, H - 210), title, font=font(FONT_BOLD, 56), fill=(255, 255, 255, 255))
    draw.text((48, H - 110), subtitle, font=font(FONT_REG, 38), fill=(255, 255, 255, 235))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def kenburns_frames(shot: Path, title: str, subtitle: str):
    """A slow push-in over the shot, title bar riding the last frame only."""
    base = crop_9x16(Image.open(shot).convert("RGB"))
    still = framed(shot, title, subtitle)
    frames = []
    for step in range(HOLD):
        scale = 1.0 + 0.12 * (step / max(1, HOLD - 1))
        zoomed = base.resize((int(W * scale), int(H * scale)))
        left = (zoomed.width - W) // 2
        top = (zoomed.height - H) // 2
        frame = zoomed.crop((left, top, left + W, top + H))
        if step >= HOLD - 12:  # title fades in over the closing frames
            blend = (step - (HOLD - 12) + 1) / 13
            frame = Image.blend(frame, still, blend)
        frames.append(frame)
    return frames


def card_frame(big: str, small: str) -> Image.Image:
    """A full-frame story card: brand ground, centered words."""
    img = Image.new("RGB", (W, H), BRAND)
    draw = ImageDraw.Draw(img)
    big_font = font(FONT_BOLD, 72)
    small_font = font(FONT_REG, 40)
    lines = textwrap.wrap(big, width=16)
    y = H // 2 - (len(lines) * 92) // 2 - 40
    for line in lines:
        w = draw.textlength(line, font=big_font)
        draw.text(((W - w) / 2, y), line, font=big_font, fill=(255, 255, 255))
        y += 92
    if small:
        w = draw.textlength(small, font=small_font)
        draw.text(((W - w) / 2, y + 24), small, font=small_font, fill=(255, 235, 220))
    return img


def pan_frames(shot: Path, title: str, subtitle: str):
    """A slow sideways drift across the shot, as if read left to right."""
    base = framed(shot, title, subtitle)
    scaled = base.resize((int(W * 1.15), int(H * 1.15)))
    frames = []
    travel = scaled.width - W
    for step in range(HOLD):
        left = int(travel * step / max(1, HOLD - 1))
        top = (scaled.height - H) // 2
        frames.append(scaled.crop((left, top, left + W, top + H)))
    return frames


def zoompulse_frames(shot: Path, title: str, subtitle: str):
    """Scale breathes in and back out over the hold — a pulse, not a push."""
    import math

    base = framed(shot, title, subtitle)
    frames = []
    for step in range(HOLD):
        scale = 1.0 + 0.12 * math.sin(math.pi * step / max(1, HOLD - 1))
        scaled = base.resize((int(W * scale), int(H * scale)))
        left = (scaled.width - W) // 2
        top = (scaled.height - H) // 2
        frames.append(scaled.crop((left, top, left + W, top + H)))
    return frames


def item_frames(item, style):
    kind = item[0]
    if kind == "card":
        return [card_frame(item[1], item[2])] * HOLD
    _, filename, title, subtitle = item
    shot = SHOTS / filename
    if not shot.exists():
        return None
    if style == "kenburns":
        return kenburns_frames(shot, title, subtitle)
    if style == "pan":
        return pan_frames(shot, title, subtitle)
    if style == "zoompulse":
        return zoompulse_frames(shot, title, subtitle)
    if style == "fastcuts":
        return [framed(shot, title, subtitle)] * 21
    return [framed(shot, title, subtitle)] * HOLD


# Each clip: its style, then its items in order. Shots are the capture
# script's numbered frames; cards carry the story between them.
CLIPS = [
    {
        "name": "companion-herd",
        "style": "slideshow",
        "items": [
            ("shot", "01_onboarding.png", "Meet Companion", "Your kennel ledger, offline"),
            ("shot", "02_animal_form.png", "Every animal, one record", "Breed, chip, lineage, notes"),
            ("shot", "03_animal_created.png", "The herd at a glance", "Search by name, chip or buyer"),
            ("shot", "04_detail.png", "One page per animal", "Health, weights, visits — in order"),
        ],
    },
    {
        "name": "companion-health",
        "style": "kenburns",
        "items": [
            ("shot", "06_calendar.png", "Never miss a dose", "Due dates, whelpings and visits"),
            ("shot", "04_detail.png", "The full history", "Every dose, weigh-in and visit"),
            ("shot", "05_detail_scroll.png", "Symptoms to screenings", "The whole health record"),
            ("shot", "07_litters.png", "Every litter, dated", "Mating to weaning, counted"),
        ],
    },
    {
        "name": "companion-share",
        "style": "slideshow",
        "items": [
            ("shot", "09_settings.png", "Everything in Settings", "Backups, languages, help"),
            ("shot", "10_share_qr.png", "Share the app", "A QR code for the store link"),
            ("shot", "08_buyers.png", "Who took them home", "Buyers and handovers, kept"),
            ("shot", "11_about.png", "Companion", "Offline-first breeder records"),
        ],
    },
    {
        "name": "companion-day",
        "style": "storycards",
        "items": [
            ("card", "6:00 AM. Rounds begin.", ""),
            ("shot", "03_animal_created.png", "The herd, at a glance", ""),
            ("card", "Something is due today.", "The calendar already knows."),
            ("shot", "06_calendar.png", "Today, dotted with due dates", ""),
            ("card", "Records, closed at nightfall.", "Every dose weighed and dated."),
            ("shot", "05_detail_scroll.png", "The day, kept in order", ""),
        ],
    },
    {
        "name": "companion-puppy",
        "style": "kenburns",
        "items": [
            ("shot", "07_litters.png", "Born here", "Every litter, dated"),
            ("shot", "04_detail.png", "Known from day one", "Health, weights, visits"),
            ("shot", "03_animal_created.png", "One of the herd", "Named, chipped, recorded"),
            ("shot", "10_share_qr.png", "Share Companion", "Tell another breeder"),
        ],
    },
    {
        "name": "companion-lostphone",
        "style": "storycards",
        "items": [
            ("card", "Your phone is gone.", "The ledger is not."),
            ("shot", "03_animal_created.png", "The herd, on this phone", ""),
            ("card", "One ZIP carries everything.", "Exported from Settings, kept by you."),
            ("shot", "09_settings.png", "Backups, in your hands", ""),
            ("card", "Companion", "Records live on the phone — and leave only through yours."),
        ],
    },
    {
        "name": "companion-finance",
        "style": "slideshow",
        "items": [
            ("shot", "12_stats.png", "The kennel, in numbers", "What you sold, what care cost"),
            ("shot", "09_settings.png", "One report a year", "Income and costs, per currency"),
            ("shot", "11_about.png", "Companion Pro", "Reports breeders hand over"),
        ],
    },
    {
        "name": "companion-night",
        "style": "storycards",
        "items": [
            ("card", "2:47 AM. The whelping box stirs.", ""),
            ("shot", "07_litters.png", "Every mating, dated", ""),
            ("card", "Companion was awake.", "The window was already counted."),
            ("shot", "06_calendar.png", "The due month, at a glance", ""),
            ("shot", "04_detail.png", "Then the record begins", "Every puppy, weighed and named"),
        ],
    },
    {
        "name": "companion-showday",
        "style": "fastcuts",
        "items": [
            ("shot", "04_detail.png", "Show-ready papers", ""),
            ("shot", "12_stats.png", "The numbers behind the kennel", ""),
            ("shot", "03_animal_created.png", "The herd, tidy", ""),
            ("shot", "10_share_qr.png", "Share the app", ""),
            ("shot", "09_settings.png", "Everything in Settings", ""),
            ("shot", "11_about.png", "Companion", ""),
        ],
    },
    {
        "name": "companion-accountant",
        "style": "storycards",
        "items": [
            ("card", "Tax season.", ""),
            ("shot", "12_stats.png", "What the year brought in", ""),
            ("card", "Per currency. Never summed across.", ""),
            ("shot", "09_settings.png", "One report, by hand", ""),
            ("card", "Companion Pro", "The yearly finance report."),
        ],
    },
    {
        "name": "companion-firstlitter",
        "style": "pan",
        "items": [
            ("shot", "07_litters.png", "A litter, recorded", "Mating to weaning"),
            ("shot", "04_detail.png", "Known from day one", "Health, weights, visits"),
            ("shot", "03_animal_created.png", "One of the herd", "Named, chipped, recorded"),
            ("shot", "10_share_qr.png", "Share Companion", "Tell another breeder"),
        ],
    },
    {
        "name": "companion-offline",
        "style": "zoompulse",
        "items": [
            ("shot", "03_animal_created.png", "No signal in the shed", "It never needed one"),
            ("shot", "06_calendar.png", "Due dates, kept", "Reminders scheduled on this phone"),
            ("shot", "09_settings.png", "Backups, in your hands", "One ZIP, carried by you"),
        ],
    },
]


def render_clip(clip) -> Path | None:
    frames_dir = OUT / f"frames-{clip['name']}"
    frames_dir.mkdir(parents=True, exist_ok=True)
    sequences = []
    for item in clip["items"]:
        frames = item_frames(item, clip["style"])
        if frames is None:
            print(f"SKIP {clip['name']}: missing {item[1]}")
            return None
        sequences.append(frames)

    index = 0
    for i, frames in enumerate(sequences):
        for frame in frames:
            frame.save(frames_dir / f"f{index:05d}.png")
            index += 1
        if i + 1 < len(sequences):
            last, first_next = frames[-1], sequences[i + 1][0]
            for step in range(1, FADE + 1):
                Image.blend(last, first_next, step / (FADE + 1)).save(
                    frames_dir / f"f{index:05d}.png"
                )
                index += 1

    out = OUT / f"{clip['name']}.mp4"
    cmd = [
        "ffmpeg", "-y", "-framerate", str(FPS),
        "-i", str(frames_dir / "f%05d.png"),
        "-c:v", "libx264", "-pix_fmt", "yuv420p",
        "-preset", "medium", "-crf", "20",
        str(out),
    ]
    subprocess.run(cmd, check=True, capture_output=True)
    return out


made = []
for clip in CLIPS:
    result = render_clip(clip)
    if result:
        made.append(result)
        print(f"made {result} ({result.stat().st_size} bytes)")

if not made:
    print("no clips rendered — capture produced no usable shots", file=sys.stderr)
    sys.exit(1)
