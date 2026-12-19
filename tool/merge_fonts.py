"""Adds Central European, Turkish and Cyrillic letters to the app's Nunito.

Fredoka has no such letters, so FeltTextStyles switches headings to Nunito for those languages.

Run from the repo root: python tool/merge_fonts.py <dir holding @fontsource/nunito, e.g. the dashboard's node_modules/@fontsource>
Re-running is safe: a font that already has the letters is left alone.
"""
import os
import sys
import tempfile

from fontTools.merge import Merger
from fontTools.ttLib import TTFont

SUBSETS = {'Nunito': ['latin-ext', 'cyrillic']}
WEIGHTS = {'Nunito': [400, 500, 600, 700, 800, 900]}

root = sys.argv[1]
for family, weights in WEIGHTS.items():
    for weight in weights:
        target = f'assets/fonts/{family}-{weight}.ttf'
        base = TTFont(target)
        if 0x142 in base.getBestCmap():
            print(target, 'already has them')
            continue
        with tempfile.TemporaryDirectory() as tmp:
            parts = [target]
            for subset in SUBSETS[family]:
                f = TTFont(f'{root}/{family.lower()}/files/{family.lower()}-{subset}-{weight}-normal.woff')
                assert f['head'].unitsPerEm == base['head'].unitsPerEm, (target, subset)
                f.flavor = None
                parts.append(os.path.join(tmp, f'{subset}.ttf'))
                f.save(parts[-1])
            merged = Merger().merge(parts)
        # Names, line metrics and weight class stay the original's, so no layout moves.
        for field in ('ascent', 'descent', 'lineGap'):
            setattr(merged['hhea'], field, getattr(base['hhea'], field))
        for field in ('sTypoAscender', 'sTypoDescender', 'sTypoLineGap', 'usWinAscent', 'usWinDescent', 'usWeightClass', 'fsSelection'):
            setattr(merged['OS/2'], field, getattr(base['OS/2'], field))
        merged['name'] = base['name']
        widths = lambda f: {c: f['hmtx'][g][0] for c, g in f.getBestCmap().items()}
        old, new = widths(base), widths(merged)
        assert all(new.get(c) == w for c, w in old.items()), f'{target}: an existing letter changed'
        base.close()
        merged.save(target)
        print(target, len(old), '->', len(new), os.path.getsize(target) // 1024, 'KB')
