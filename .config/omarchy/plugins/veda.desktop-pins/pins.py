"""Watch the desktop directory and manage links to installed launchers."""
import json
from pathlib import Path
import sys
from gi.repository import Gio, GioUnix, GLib

folder = Path.home() / "Desktop"
marker = folder / ".omarchy-pins-hidden"


def snapshot(*_):
    ids = sorted(p.stem for p in folder.glob("*.desktop")
                 if not p.name.startswith(".") and p.is_file())
    print(json.dumps(dict(hidden=marker.exists(), ids=ids)), flush=True)
    return False


def main(action, app_id=None):
    folder.mkdir(exist_ok=True)
    if action == "watch":
        monitor = Gio.File.new_for_path(str(folder)).monitor_directory(
            Gio.FileMonitorFlags.NONE, None)
        monitor.connect("changed", snapshot)
        snapshot()
        GLib.MainLoop().run()
    elif action == "hide":
        marker.touch(exist_ok=False)
    elif action == "show":
        marker.unlink(missing_ok=True)
    elif action == "open":
        Gio.AppInfo.launch_default_for_uri(folder.as_uri(), None)
    else:
        if not app_id or "/" in app_id or app_id.startswith("."):
            raise ValueError("Invalid app ID")
        target = folder / (app_id + ".desktop")
        if action == "pin":
            entry = GioUnix.DesktopAppInfo.new(target.name)
            if not entry:
                raise ValueError("Unknown app")
            target.symlink_to(entry.get_filename())
        elif action == "unpin":
            # Preserve user-supplied copies in the trash.
            Gio.File.new_for_path(str(target)).trash(None)
        else:
            raise ValueError("Unknown action")


if __name__ == "__main__":
    main(*sys.argv[1:])
