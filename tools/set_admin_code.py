"""Admin kodunu degistirir (ESC'nin altindaki tusla acilan pencere).

    python -X utf8 tools/set_admin_code.py

Kod sorulur ve projeye yalnizca ozeti yazilir. Sonra oyunu yeniden disa aktar.
"""
import hashlib
import re
import secrets
import sys
from pathlib import Path

TARGET = Path(__file__).resolve().parent.parent / "scripts" / "admin_lock_ui.gd"


def main() -> None:
    code = (sys.argv[1] if len(sys.argv) > 1 else input("Yeni kod: ")).strip()
    if not 6 <= len(code) <= 32 or any(c.isspace() for c in code):
        sys.exit("Kod 6-32 karakter olmali ve bosluk icermemeli.")
    source = TARGET.read_text(encoding="utf-8")
    rounds = int(re.search(r"const ROUNDS := (\d+)", source).group(1))
    salt = secrets.token_hex(16)
    # admin_lock_ui.gd _digest ile ayni olmali.
    digest = code.replace("İ", "i").replace("ı", "i").lower()
    for _ in range(rounds):
        digest = hashlib.sha256((salt + digest).encode("utf-8")).hexdigest()
    source = re.sub(r'const SALT := ".*"', f'const SALT := "{salt}"', source)
    source = re.sub(r'const CODE_HASH := ".*"', f'const CODE_HASH := "{digest}"', source)
    TARGET.write_text(source, encoding="utf-8", newline="\n")
    print("Kod degisti. Oyunu yeniden disa aktarmayi unutma.")


main()
