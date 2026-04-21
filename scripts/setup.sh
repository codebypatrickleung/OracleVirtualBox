#!/bin/bash
#
# Oracle VirtualBox + TigerVNC Setup Script
#
# Designed to run as an OCI cloud-init user-data script on Oracle Linux 9.
# All variables enclosed in $${...} are injected by Terraform's templatefile()
# at plan time. Shell variables use the $VAR form (no braces) to avoid conflicts.
#
# Injected by Terraform templatefile():
#   vnc_password       – Password for the TigerVNC session (6-8 characters)
#   virtualbox_version – VirtualBox major.minor version to install (e.g. "7.2")
#   vnc_resolution     – VNC display resolution (e.g. "1280x1024")
#   vnc_display        – VNC display number (e.g. ":1")
#   vnc_port           – VNC TCP port (e.g. "5901")
#
set -euo pipefail

LOGFILE="/var/log/vbox-setup.log"
exec > >(tee -a "$LOGFILE") 2>&1

echo "=== Oracle VirtualBox + VNC Setup: $(date) ==="

VNC_USER="opc"
VNC_DISPLAY="${vnc_display}"
VNC_PORT="${vnc_port}"
VNC_RESOLUTION="${vnc_resolution}"
VNC_PASSWORD="${vnc_password}"
VBOX_VERSION="${virtualbox_version}"

# ── GNOME desktop environment ─────────────────────────────────────────────────
echo "--- Installing Server with GUI ---"
dnf groupinstall -y "Server with GUI"
systemctl set-default graphical.target

# ── TigerVNC server ───────────────────────────────────────────────────────────
echo "--- Installing TigerVNC ---"
dnf install -y tigervnc-server

# Set the VNC password for the opc user.
# vncpasswd -f reads from stdin and writes the hashed password to stdout.
# mktemp creates a private temporary file (0600) to avoid /tmp race conditions.
VNC_HOME=$(getent passwd "$VNC_USER" | cut -d: -f6)
install -d -o "$VNC_USER" -g "$VNC_USER" -m 0700 "$VNC_HOME/.vnc"
VNC_TMP=$(mktemp)
chmod 0600 "$VNC_TMP"
printf '%s' "$VNC_PASSWORD" | vncpasswd -f > "$VNC_TMP"
install -o "$VNC_USER" -g "$VNC_USER" -m 0600 "$VNC_TMP" "$VNC_HOME/.vnc/passwd"
rm -f "$VNC_TMP"

# Map display to user (avoid duplicate entries).
if ! grep -qxF "$VNC_DISPLAY=$VNC_USER" /etc/tigervnc/vncserver.users; then
  echo "$VNC_DISPLAY=$VNC_USER" >> /etc/tigervnc/vncserver.users
fi

# Set default session and resolution.
printf 'session=gnome\ngeometry=%s\n' "$VNC_RESOLUTION" \
  > /etc/tigervnc/vncserver-config-defaults

# Enable VNC server to start after reaching the graphical target.
systemctl enable "vncserver@$VNC_DISPLAY"

# ── VirtualBox prerequisites ──────────────────────────────────────────────────
echo "--- Installing VirtualBox build prerequisites ---"
dnf install -y kernel-uek-devel gcc make perl

# EPEL provides dkms, which is required for the VirtualBox kernel modules.
dnf install -y oracle-epel-release-el9
dnf config-manager --set-enable ol9_developer_EPEL
dnf install -y dkms

# ── Firewall ──────────────────────────────────────────────────────────────────
echo "--- Configuring firewall ---"
firewall-cmd --add-port="$VNC_PORT/tcp" --permanent
firewall-cmd --reload

# ── Grow root file system ──────────────────────────────────────────────────────
# oci-utils provides oci-growfs, which expands the root partition and file system
# to use the full boot volume size provisioned in OCI.
echo "--- Installing oci-utils and growing root file system ---"
dnf install -y oci-utils
/usr/libexec/oci-growfs -y

# ── VirtualBox repository and installation ────────────────────────────────────
echo "--- Adding VirtualBox repository ---"
cat > /etc/yum.repos.d/virtualbox.repo << 'REPOEOF'
[oracle-virtualbox]
name=Oracle VirtualBox
baseurl=https://download.virtualbox.org/virtualbox/rpm/el/$releasever/$basearch
enabled=1
gpgcheck=1
gpgkey=https://www.virtualbox.org/download/oracle_vbox_2016.asc
REPOEOF

echo "--- Installing VirtualBox $VBOX_VERSION ---"
dnf install -y "VirtualBox-$VBOX_VERSION"

# Add the opc user to the vboxusers group (required for USB passthrough).
usermod -aG vboxusers "$VNC_USER"

# ── Final status ──────────────────────────────────────────────────────────────
echo "=== Setup complete: $(date) ==="
echo "VNC port : $VNC_PORT"
echo "VNC user : $VNC_USER"
echo "Log file : $LOGFILE"
echo ""
echo "Reboot the instance to start the graphical environment and VNC server:"
echo "  sudo reboot"
echo ""
echo "Then connect via a VNC client to: <public-ip>:$VNC_PORT"
