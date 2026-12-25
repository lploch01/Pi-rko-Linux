"""Run in Linux with a simulated panel, without touching hardware or D-Bus."""
import os
from pathlib import Path
import tempfile
import subprocess
from unittest.mock import patch

source = Path(__file__).parent / 'profile/includes.chroot/usr/local/bin/piorko-jasnosc'
ns = {}
exec(source.read_text().split('panels = sorted')[0], ns)
with tempfile.TemporaryDirectory() as tmp, patch.dict(os.environ, XDG_RUNTIME_DIR=tmp):
    panel = Path(tmp)/'fake'
    panel.mkdir()
    (panel/'max_brightness').write_text('100')
    (panel/'brightness').write_text('100')
    writes, osd = [], []
    def capture(args, **kw):
        (writes if 'SetBrightness' in args else osd).append(int(args[-1]))
    with patch.object(subprocess,'run',capture):
        for i in range(32):
            ns['adjust'](panel,'-')  # stale reading remains 100
        assert writes == list(range(95,0,-5)), writes
        assert osd == writes + [5]*13, osd
        (panel/'brightness').write_text('5')
        writes.clear()
        for i in range(32):
            ns['adjust'](panel,'+')
        assert writes == list(range(10,101,5)) and osd[-1] == 100
        (panel/'brightness').write_text('2')
        ns['adjust'](panel,'-')
        assert osd[-1] == 2 and writes[-1] == 100
print('OK: 65 events')
