from pathlib import Path
import subprocess
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent / "_ext"))
extensions = ["method_doc"]

project = "ParameterList"
author = "Neil N. Carlson"
copyright = "2018–2026, Neil N. Carlson"
html_theme = "furo"
html_static_path = ["_static"]
html_css_files = ["custom.css"]

root = Path(__file__).resolve().parents[2]
version = (root / "VERSION").read_text().strip()


def git(*args):
    try:
        return subprocess.check_output(
            ["git", *args], cwd=root, stderr=subprocess.DEVNULL, text=True
        ).strip()
    except (OSError, subprocess.CalledProcessError):
        return ""


# Archives use the numeric version. Only inspect Git in our own checkout.
release = version
if (root / ".git").exists():
    tag = f"v{version}"
    if git("tag", "--points-at", "HEAD", "--list", tag) != tag:
        revision = git("rev-parse", "--short", "HEAD")
        release = f"{version}-dev"
        if revision:
            release += f"+g{revision}"


examples_ref = f"v{version}" if release == version else "master"
rst_epilog = f"""
.. _Examples: https://github.com/nncarlson/parameter-list/tree/{examples_ref}/example
"""
