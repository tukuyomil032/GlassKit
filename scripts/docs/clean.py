"""Makes the frames in argv[1] differ from the first one only where something
moves, which keeps the webp small: pixels that match it up to video noise are
copied from it. Writes the frames to argv[2]."""

import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

NOISE = 5


def clean(path: Path) -> None:
    first = Image.open(path.parent / "0001.png").convert("RGB")
    image = Image.open(path).convert("RGB")
    moved = np.abs(np.asarray(image, np.int16) - np.asarray(first, np.int16)).max(axis=2) > NOISE
    # The median drops lone noisy pixels; growing keeps the soft edge of the glass.
    mask = Image.fromarray((moved * 255).astype(np.uint8))
    mask = mask.filter(ImageFilter.MedianFilter(3)).filter(ImageFilter.MaxFilter(9))
    Image.composite(image, first, mask).save(Path(sys.argv[2]) / path.name)


if __name__ == "__main__":
    with ProcessPoolExecutor(6) as pool:
        list(pool.map(clean, sorted(Path(sys.argv[1]).glob("*.png"))))
