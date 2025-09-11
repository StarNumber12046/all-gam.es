import time
from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler
import os

# Paths
TEMPLATE_FILE = "gurt.html"
LUA_FILE = "script.lua"
OUTPUT_FILE = "index.html"

def compile():
    """Recompile out.html by replacing __LUA__ with the Lua file contents."""
    try:
        with open(TEMPLATE_FILE, "r", encoding="utf-8") as f:
            template = f.read()
        with open(LUA_FILE, "r", encoding="utf-8") as f:
            lua_code = f.read()

        result = template.replace("__LUA__", lua_code)

        with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
            f.write(result)

        print(f"[✔] Recompiled {OUTPUT_FILE}")
    except Exception as e:
        print(f"[✘] Failed to compile: {e}")

class WatchHandler(FileSystemEventHandler):
    def on_modified(self, event):
        if os.path.abspath(event.src_path) in [
            os.path.abspath(TEMPLATE_FILE),
            os.path.abspath(LUA_FILE)
        ]:
            compile()

if __name__ == "__main__":
    event_handler = WatchHandler()
    observer = Observer()
    # Watch current directory (covers both files)
    observer.schedule(event_handler, ".", recursive=False)
    observer.start()

    print("👀 Watching for changes... (Ctrl+C to stop)")
    compile()  # initial build

    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        observer.stop()
    observer.join()
