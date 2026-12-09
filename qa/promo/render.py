"""Assemble the promo clips from the captured screenshots.

Runs on the GitHub runner only. Each clip is one function area of the app,
told in four real screens from the emulator: hold each shot, crossfade to
the next, and carry a title bar with the function's name. Output is
1080x1920 (9:16) MP4 — the shape the stores and the short-video feeds take.
"""

import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

SHOTS = Path(sys.argv[1] if len(sys.argv) > 1 else "promo-shots")
OUT = Path(sys.argv[2] if len(sys.argv) > 2 else "promo-out")
OUT.mkdir(parents=True, exist_ok=True)

W, H = 1080, 1920
FPS = 30
HOLD = 54  # frames per shot (~1.8s)
FADE = 14  # crossfade frames between shots

CLIPS = {
    "companion-herd": [
        ("01_onboarding.png", "Meet Companion", "Your kennel ledger, offline"),
        ("02_animal_form.png", "Every animal, one record", "Breed, chip, lineage, notes"),
        ("03_animal_created.png", "The herd at a glance", "Search by name, chip or buyer"),
        ("04_detail.png", "One page per animal", "Health, weights, visits — in order"),
    ],
    "companion-health": [
        ("06_calendar.png", "Never miss a dose", "Due dates, whelpings and visits"),
        ("04_detail.png", "The full history", "Every dose, weigh-in and visit"),
        ("05_detail_scroll.png", "Symptoms to screenings", "The whole health record"),
        ("07_litters.png", "Every litter, dated", "Mating to weaning, counted"),
    ],
    "companion-share": [
        ("09_settings.png", "Everything in Settings", "Backups, languages, help"),
        ("10_share_qr.png", "Share the app", "A QR code for the store link"),
        ("08_buyers.png", "Who took them home", "Buyers and handovers, kept"),
        ("11_about.png", "Companion", "Offline-first breeder records"),
    ],
}

FONT_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FONT_REG = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"


def font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()


def framed(shot: Path, title: str, subtitle: str) -> Image.Image:
    """One shot as a 9:16 frame: center-cropped, with its title bar."""
    img = Image.open(shot).convert("RGB")
    # Center-crop to 9:16 without distorting the real screens.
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
    img = img.resize((W, H))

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


def render_clip(name, shots):
    frames_dir = OUT / f"frames-{name}"
    frames_dir.mkdir(parents=True, exist_ok=True)
    prepared = []
    for filename, title, subtitle in shots:
        shot = SHOTS / filename
        if not shot.exists():
            print(f"SKIP {name}: missing {filename}")
            return None
        prepared.append(framed(shot, title, subtitle))

    index = 0
    for i, frame in enumerate(prepared):
        for _ in range(HOLD):
            frame.save(frames_dir / f"f{index:05d}.png")
            index += 1
        if i + 1 < len(prepared):
            nxt = prepared[i + 1]
            for step in range(1, FADE + 1):
                blended = Image.blend(frame, nxt, step / (FADE + 1))
                blended.save(frames_dir / f"f{index:05d}.png")
                index += 1

    out = OUT / f"{name}.mp4"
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
for clip_name, shots in CLIPS.items():
    result = render_clip(clip_name, shots)
    if result:
        made.append(result)
        print(f"made {result} ({result.stat().st_size} bytes)")

if not made:
    print("no clips rendered — capture produced no usable shots", file=sys.stderr)
    sys.exit(1)
