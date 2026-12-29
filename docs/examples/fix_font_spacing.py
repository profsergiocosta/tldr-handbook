"""Set the regenerated dialogue font's glyph advances to the handbook's fixed spacing.

Run from the root of your GameMaker project after closing the IDE.
Checks the expected font file and format before making a change.
"""
from pathlib import Path
import re
import sys

path = Path("fonts/font_main_mono/font_main_mono.yy")
if not path.is_file():
    sys.exit(f"Cannot find {path}. Run this script from your game project root.")
source = path.read_bytes().decode("utf-8")
pattern = re.compile(r'("(\d+)":\{"character":\d+,"h":\d+,"offset":\d+,)"shift":\d+,')
replacement, count = pattern.subn(
    lambda m: f'{m.group(1)}"shift":{16 if int(m.group(2)) > 9000 else 8},',
    source,
)
if not count:
    sys.exit("No glyphs matched. No file changed; inspect the generated .yy format.")
path.write_bytes(replacement.encode("utf-8"))
print(f"Set {count} glyph advances in {path}")
