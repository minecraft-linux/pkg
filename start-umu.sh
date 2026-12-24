#!/usr/bin/env bash
set -e

GDK_DIR="/opt/mcpelauncher-gdk"
PROTON_NAME="GE-Proton-11-19-5-g775c5f2d-x-api-devel"
PROTON_DIR="$GDK_DIR/$PROTON_NAME"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"

# workaround in very early testing to always have the env var set
export WINE_EXE_FILE_MAP="${WINE_EXE_FILE_MAP}"
# python umu start helper needs this path to run original umu
export UMU_EXECUTABLE="$GDK_DIR/umu/umu-run"
# avoid compat i386 and multiarch permission
export PROTON_USE_WOW64="1"
# specify our proton directly on the host
export PROTONPATH="$PROTON_DIR"
# override umu data folder if XDG_DATA_HOME is customized
export UMU_FOLDERS_PATH="$DATA_DIR"

# Install additional dependencies for GDK
if [ -d "$WINEPREFIX/drive_c/windows/system32" ]; then
    XRT="$GDK_DIR/lib/xgameruntime/xgameruntime.dll"
    XRT_DST="$WINEPREFIX/drive_c/windows/system32/xgameruntime.dll"
    XXRT="$GDK_DIR/lib/xgameruntime/xgameruntime.gdk.dll"
    XXRT_DST="$WINEPREFIX/drive_c/windows/system32/xgameruntime.gdk.dll"

    if [ "$(readlink "$XRT_DST")" != "$XRT" ] || [ "$(readlink "$XXRT_DST")" != "$XXRT" ]; then
        rm -rf "$XRT_DST" "$XXRT_DST"
        ln -s "$XRT" "$XRT_DST"
        ln -s "$XXRT" "$XXRT_DST"
    fi
    
    # GameInputRedist dependency workaround for installer freeze in current used proton
    parent=$(dirname "$1")
    if [ -f "$parent/Installers/GameInputRedist.msi" ] && ! [ -f "$WINEPREFIX/drive_c/windows/system32/GameInputRedist.dll" ]; then
        rm -rf "$WINEPREFIX/drive_c/mcpelauncher-gameinput-installer"
        mkdir -p "$WINEPREFIX/drive_c/mcpelauncher-gameinput-installer"
        cp "$parent/Installers/GameInputRedist.msi" "$WINEPREFIX/drive_c/mcpelauncher-gameinput-installer/"
        "$GDK_DIR/start-umu.py" cmd /c msiexec /a 'C:\mcpelauncher-gameinput-installer\GameInputRedist.msi' /qn 'TARGETDIR=C:\mcpelauncher-gameinput-installer\install' '&&' dir 'C:\mcpelauncher-gameinput-installer\install\Microsoft GameInput\x64' '&&' copy 'C:\mcpelauncher-gameinput-installer\install\Microsoft GameInput\x64\*' 'C:\windows\system32\'
    fi
fi

exec "$GDK_DIR/start-umu.py" "${@}"
