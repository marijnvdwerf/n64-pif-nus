"""Decode McMaster's 100x PIF ROM JPEG. Requires numpy and opencv-python-headless."""
from pathlib import Path
import hashlib
import cv2
import numpy as np

root = Path(__file__).resolve().parent
source = root / 'nintendo_pif-nus_mcmaster_2013-07-07_rom_mit100x.jpg'
if hashlib.sha256(source.read_bytes()).hexdigest() != '5bd838caa4a2be002b0a70c4698a3840ebee0e210988a3de844e5bfad46230d7':
    raise ValueError('Grid calibrated for the original 100x JPEG only')
gray = cv2.imread(str(source), cv2.IMREAD_GRAYSCALE)
mean = cv2.blur(gray, (13, 21))


def read_array(x0, y0, dx, dy, slope, columns, threshold):
    # Each vertical rail has two facing bit sites. Correct for slight die rotation.
    row, col = np.indices((128, columns))
    x = x0 + ((col + 1) // 2) * dx + np.where(col % 2, -15, 15) - row * .06
    y = y0 + row * dy + col * slope
    bits = mean[np.rint(y).astype(int), np.rint(x).astype(int)] >= threshold
    # Eight vertical bit planes, 16 word lines per plane.
    return bits.reshape(8, 16, columns).transpose(1, 2, 0)


sm5 = read_array(303, 248, 127.4, 52.13, .061, 64, 102)[:, ::-1, :]
boot = read_array(7011, 1036, 127.56, 52.12, .11, 128, 108)[::-1, :, ::-1]
# Restore logical address order from interleaved 32-byte blocks.
sm5 = np.packbits(sm5.reshape(8, 2, 2, 32, 8).transpose(0, 2, 1, 3, 4)).tobytes()
boot = np.packbits(boot.reshape(8, 2, 4, 32, 8).transpose(0, 2, 1, 3, 4)).tobytes()
if boot[1984:] != b'\xff' * 64:
    raise ValueError('Unexpected unused array contents')
for name, data, algorithm, expected in [
    ('pif.sm5.ntsc.rom', sm5, 'sha256', 'ad92d22509e8267cedb3c8a6e48b46a96022e281fabf2c4dc00c1066ab74c801'),
    ('pif.boot.bin', boot[:1984], 'sha1', 'b7a0070cbe4b9bcaa08ec0b76b8c4955b2ae535a'),
]:
    if hashlib.new(algorithm, data).hexdigest() != expected:
        raise ValueError(f'{name} failed verification')
    (root / name).write_bytes(data)
    print(name, len(data), hashlib.sha256(data).hexdigest())
