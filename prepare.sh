mkdir -p staging/opt/mcpelauncher-gdk/lib/native
mkdir -p staging/opt/mcpelauncher-gdk/lib/xgameruntime
mkdir -p staging/usr/share/mcpelauncher/lib/native

# Install payload into /opt
install -Dm644 libx_api.so staging/opt/mcpelauncher-gdk/lib/native/libx_api.so
install -Dm644 xgameruntime.dll staging/opt/mcpelauncher-gdk/lib/xgameruntime/xgameruntime.dll
install -Dm644 xgameruntime.gdk.dll staging/opt/mcpelauncher-gdk/lib/xgameruntime/xgameruntime.gdk.dll
install -Dm644 gdk.config.json staging/opt/mcpelauncher-gdk/gdk.config.json
install -Dm755 start-umu.py staging/opt/mcpelauncher-gdk/start-umu.py
install -Dm755 start-umu.sh staging/opt/mcpelauncher-gdk/start-umu.sh

tar xf GE-Proton-11-19-5-g775c5f2d-x-api-devel.tar.gz -C staging/opt/mcpelauncher-gdk
tar xf umu-launcher-1.4.4-zipapp.tar -C staging/opt/mcpelauncher-gdk
# only owner can execute is not enough if owner is root
chmod ugoa+x staging/opt/mcpelauncher-gdk/umu/umu-run

# Symlink discovery files into /usr/share/mcpelauncher
ln -s /opt/mcpelauncher-gdk/gdk.config.json staging/usr/share/mcpelauncher/gdk.config.json
ln -s /opt/mcpelauncher-gdk/lib/native/libx_api.so staging/usr/share/mcpelauncher/lib/native/libx_api.so
