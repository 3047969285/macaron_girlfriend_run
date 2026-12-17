"""Launch the local web build on a stable origin so browser saves survive restarts."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import sys
import webbrowser


def main():
    directory = Path(__file__).resolve().parents[1] / "build" / "web"
    if not (directory / "main.dart.js").is_file():
        sys.exit("请先运行 python3 scripts/build_web_release.py")
    handler = partial(SimpleHTTPRequestHandler, directory=str(directory))
    port = 18762
    try:
        server = ThreadingHTTPServer(("127.0.0.1", port), handler)
    except OSError as error:
        sys.exit(f"本地端口 {port} 不可用，请检查是否已打开游戏。{error}")
    with server:
        url = f"http://127.0.0.1:{port}/"
        print(f"心跳频率1-1 · Sweet Trek  {url}   按 Ctrl+C 停止", flush=True)
        webbrowser.open(url)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
