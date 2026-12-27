"""Fork only: a GTK 3 window to drag files out of, as a file manager offers them.

Usage: x11-drop-source.py COUNT DIR
"""

import pathlib
import sys

import gi

gi.require_version("Gtk", "3.0")
from gi.repository import Gdk, Gtk  # noqa: E402

count = int(sys.argv[1])
folder = pathlib.Path(sys.argv[2])
folder.mkdir(parents=True, exist_ok=True)
files = [folder / f"IMG_20261227_{i:04}.jpg" for i in range(1, count + 1)]
for file in files:
    file.touch()
uris = [file.as_uri() for file in files]


def data_get(_widget, _context, data, _info, _time):
    data.set_uris(uris)
    size = len(data.get_data())
    print(f"SOURCE sent {count} files, {size} bytes", flush=True)


window = Gtk.Window(title="drop-source")
window.set_default_size(260, 160)
box = Gtk.EventBox()
box.add(Gtk.Label(label=f"Drag {count} files"))
box.drag_source_set(Gdk.ModifierType.BUTTON1_MASK, [], Gdk.DragAction.COPY)
box.drag_source_add_uri_targets()
box.connect("drag-data-get", data_get)
window.add(box)
window.connect("destroy", Gtk.main_quit)
window.show_all()
Gtk.main()
