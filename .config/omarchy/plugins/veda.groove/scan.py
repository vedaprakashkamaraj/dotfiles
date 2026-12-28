import json
import subprocess
from pathlib import Path

folder = Path.home() / "Music"
try:
    path = Path(subprocess.check_output(["xdg-user-dir", "MUSIC"], text=True).strip())
    if path.is_absolute() and path != Path.home():
        folder = path
except (OSError, subprocess.CalledProcessError):
    pass

folder.mkdir(exist_ok=True, parents=True)
formats = {".mp3", ".flac", ".opus", ".ogg", ".wav", ".m4a", ".aac", ".oga", ".wma"}
songs = [{"name": p.stem, "url": p.as_uri()} for p in folder.rglob("*")
         if p.suffix.lower() in formats and p.is_file() and not p.is_symlink()]
print(json.dumps({"folder": str(folder), "songs": sorted(songs, key=lambda s: s["name"].casefold())}))
