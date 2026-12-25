"""Resize the approved PNGs for Flutter, Android launchers, and system splash."""

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageStat

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "src" / "Identidade"
FLUTTER = ROOT / "assets" / "identity"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
ARTWORK = {
    "original": "LOGO.png",
    "black": "LOGO-ESCURA.png",
    "white": "LOGO-BRANCA.png",
}
DENSITIES = {
    "mdpi": 1,
    "hdpi": 1.5,
    "xhdpi": 2,
    "xxhdpi": 3,
    "xxxhdpi": 4,
}

# Android layers are 108 dp, with a 72 dp viewport and a 66 dp safe zone.
LAYER_SIZE = 108
LAYER_SCALE = 4
VIEWPORT = 72
MARK_SIZE = 48


def write_png(image, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, optimize=True)


def resize(image, size):
    return image.resize((size, size), Image.Resampling.LANCZOS)


def centered(image, size, artwork_size):
    canvas = Image.new("RGBA", (size, size))
    offset = (size - artwork_size) // 2
    canvas.paste(resize(image, artwork_size), (offset, offset))
    return canvas


def entrance_mark(image):
    # Extract the original light monogram for movement. The resting asset
    # always uses the complete artwork above, with no color adjustment.
    image = resize(image, 360)
    pixels = image.load()
    mark = Image.new("RGBA", image.size)
    output = mark.load()
    for y in range(77, 283):
        for x in range(76, 284):
            r, g, b, a = pixels[x, y]
            opacity = round(max(0, min(1, (min(r, g, b) - 140) / 77)) * a)
            if opacity:
                output[x, y] = (r, g, b, opacity)
    write_png(mark, FLUTTER / "opening_mark.png")


def opaque_gradient(image):
    """Extend the color and lighting of the interior across the entire layer."""
    extent = LAYER_SIZE * LAYER_SCALE
    palette = Image.new("RGB", (2, 19))
    for row in range(palette.height):
        # Sample the left and right of the monogram, clear of the rounded rim.
        y = .12 + .76 * row / (palette.height - 1)
        for col, x in enumerate((.175, .825)):
            at_x, at_y = round(x * image.width), round(y * image.height)
            region = image.crop((at_x - 6, at_y - 6, at_x + 7, at_y + 7))
            color = ImageStat.Stat(region.convert("RGB")).median
            palette.putpixel((col, row), tuple(map(int, color)))
    return palette.resize((extent, extent), Image.Resampling.BICUBIC)


def transparent_mark(image, background, variant):
    """Recover the colored mark from the flattened source and clean its edges."""
    # The supplied white variant uses a dark blue symbol on a light surface.
    # Both other symbols are pale on dark surfaces.
    reverse = variant == "white"
    crop = image.crop(tuple(round(fraction * image.width)
                            for fraction in (.20, .22, .80, .81)))
    reds = crop.getchannel("R")
    solid_at = 92 if reverse else 165
    start_at = 181 if reverse else 77
    mask = reds.point([
        round(255 * min(1, max(0, (value - start_at) / (solid_at - start_at))))
        for value in range(256)
    ])
    bounds = mask.getbbox()
    if not bounds or not .85 < (bounds[2] - bounds[0]) / (bounds[3] - bounds[1]) < 1.15:
        raise ValueError(f"Could not isolate the monogram: {variant}")
    pixels = crop.load()
    opacity = mask.load()
    for y in range(bounds[1], bounds[3]):
        source_y = y + round(.22 * image.height)
        progress = (source_y / image.height - .12) / .76
        bg_y = max(0, min(background.height - 1, round(progress * (background.height - 1))))
        for x in range(bounds[0], bounds[2]):
            alpha = opacity[x, y] / 255
            if not 0 < alpha < 1:
                continue
            source_x = x + round(.20 * image.width)
            across = (source_x / image.width - .175) / .65
            bg_x = round(across * (background.width - 1))
            matte = background.getpixel((bg_x, bg_y))
            unblended = tuple(
                round(max(0, min(255, (channel - under * (1 - alpha)) / alpha)))
                for channel, under in zip(pixels[x, y][:3], matte)
            )
            pixels[x, y] = (*unblended, 255)
    crop.putalpha(mask)
    mark = crop.crop(bounds)
    mark.thumbnail((MARK_SIZE * LAYER_SCALE,) * 2, Image.Resampling.LANCZOS)
    extent = LAYER_SIZE * LAYER_SCALE
    layer = Image.new("RGBA", (extent, extent))
    layer.paste(mark, ((extent - mark.width) // 2, (extent - mark.height) // 2))
    return layer


def launcher_assets(image, variant):
    icon = f"nevkey_{variant}"
    background = opaque_gradient(image)
    foreground = transparent_mark(image, background, variant)
    write_png(background, RES / "drawable-nodpi" / f"{icon}_background.png")

    inset = (LAYER_SIZE - VIEWPORT) * LAYER_SCALE // 2
    extent = LAYER_SIZE * LAYER_SCALE
    composite = Image.alpha_composite(background.convert("RGBA"), foreground)
    legacy = composite.crop((inset, inset, extent - inset, extent - inset))
    mask = Image.new("L", legacy.size)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, legacy.width - 1, legacy.height - 1), radius=legacy.width // 5, fill=255
    )
    legacy.putalpha(mask)
    for density, scale in DENSITIES.items():
        write_png(resize(legacy, round(48 * scale)),
                  RES / f"mipmap-{density}" / f"{icon}.png")
        write_png(resize(foreground, round(LAYER_SIZE * scale)),
                  RES / f"drawable-{density}" / f"{icon}_foreground.png")

    directory = RES / "mipmap-anydpi-v26"
    directory.mkdir(parents=True, exist_ok=True)
    (directory / f"{icon}.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        f'    <background android:drawable="@drawable/{icon}_background" />\n'
        f'    <foreground android:drawable="@drawable/{icon}_foreground" />\n'
        '</adaptive-icon>\n',
        encoding="utf-8",
    )


def generate(*, launcher_only=False):
    for name, filename in ARTWORK.items():
        with Image.open(SOURCE / filename) as source:
            image = source.convert("RGBA")
        if image.width != image.height:
            raise ValueError(f"Expected a square original: {filename}")
        launcher_assets(image, name)
        if launcher_only:
            continue
        write_png(resize(image, 360), FLUTTER / f"{name}.png")
        if name == "original":
            for density, scale in DENSITIES.items():
                directory = RES / f"drawable-{density}"
                write_png(
                    centered(image, round(288 * scale), round(98 * scale)),
                    directory / "nevkey_system_splash.png",
                )
                write_png(
                    resize(image, round(90 * scale)),
                    directory / "nevkey_legacy_splash.png",
                )
            entrance_mark(image)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--launcher-only", action="store_true")
    generate(launcher_only=parser.parse_args().launcher_only)
