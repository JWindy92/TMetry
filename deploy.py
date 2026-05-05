import shutil
from pathlib import Path

plugin_name = "SpeedPOC"
SRC = Path.home() / "development" / "trackmania" / "poc"
DEST = Path(f"/mnt/f/Ubisoft/Trackmania/Openplanet/Plugins/{plugin_name}")


def deploy():
    if DEST.exists():
        shutil.rmtree(DEST)
    shutil.copytree(SRC, DEST)
    print("Deployed to Openplanet plugin folder")


if __name__ == "__main__":
    deploy()
