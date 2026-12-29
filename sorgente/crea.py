"""Ricrea ../lavagna.html da lavagna.src.html, mettendo i caratteri dentro il file.
Uso: python crea.py"""
import base64
from pathlib import Path

qui = Path(__file__).resolve().parent
testo = (qui / "lavagna.src.html").read_text(encoding="utf-8")
for segno, nome in {
    "@@BARLOW500@@": "barlow-semi-condensed-latin-500-normal.woff2",
    "@@BARLOW700@@": "barlow-semi-condensed-latin-700-normal.woff2",
}.items():
    testo = testo.replace(segno, base64.b64encode((qui / "caratteri" / nome).read_bytes()).decode())
(qui.parent / "lavagna.html").write_text(testo, encoding="utf-8", newline="\n")
print("Creato", qui.parent / "lavagna.html")
