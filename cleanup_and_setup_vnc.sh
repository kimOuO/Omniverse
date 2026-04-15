#!/bin/bash
# 清理不需要的服務 + 設定 VNC
# 執行方式: chmod +x cleanup_and_setup_vnc.sh && ./cleanup_and_setup_vnc.sh

echo "=== Step 1: 停掉不需要的服務 ==="
pkill -f "node.*vite" 2>/dev/null
pkill -f "kit" 2>/dev/null
echo "已停掉 kit 和 web viewer"

echo ""
echo "=== Step 2: 移除 coturn ==="
sudo systemctl stop coturn 2>/dev/null
sudo systemctl disable coturn 2>/dev/null
sudo apt remove -y coturn
echo "coturn 已移除"

echo ""
echo "=== Step 3: 設定 VNC ==="
vncserver -kill :2 2>/dev/null
mkdir -p ~/.vnc
cat > ~/.vnc/xstartup << 'XEOF'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
export XKL_XMODMAP_DISABLE=1
exec dbus-launch gnome-session
XEOF
chmod +x ~/.vnc/xstartup
vncserver :2 -geometry 1920x1080 -localhost no
echo ""
echo "=== 完成 ==="
echo "用 TigerVNC Viewer 連: 10.3.0.217:5902"
echo "進桌面後開 Terminal 執行:"
echo "  cd ~/omniverse/kit-app-template"
echo "  ./repo.sh launch"
