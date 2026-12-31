Name:       filidesk
Version:    1.5.7
Release:    0
Summary:    RPM package
License:    GPL-3.0
URL:        https://github.com/lunepot/FiliDesk
Vendor:     FiliDesk
Requires:   gtk3 libxcb1 libXfixes3 alsa-utils libXtst6 libva2 gstreamer-plugins-base gstreamer-plugin-pipewire
Recommends: libayatana-appindicator3-1 xdotool libdrm.so.2()(64bit) libEGL.so.1()(64bit) libGLESv2.so.2()(64bit)
Provides:   libdesktop_drop_plugin.so()(64bit), libdesktop_multi_window_plugin.so()(64bit), libfile_selector_linux_plugin.so()(64bit), libflutter_custom_cursor_plugin.so()(64bit), libflutter_linux_gtk.so()(64bit), libscreen_retriever_plugin.so()(64bit), libtray_manager_plugin.so()(64bit), liburl_launcher_linux_plugin.so()(64bit), libwindow_manager_plugin.so()(64bit), libwindow_size_plugin.so()(64bit), libtexture_rgba_renderer_plugin.so()(64bit)
# libdrmtap is dlopen-ed by the root service only when DRM capture is on, and falls back if it cannot
# load, so its own dependencies (newer glibc, EGL, libdrm) must not become requirements of the package.
%global __requires_exclude_from ^/usr/lib/filidesk/.*$
%global __provides_exclude_from ^/usr/lib/filidesk/.*$

# https://docs.fedoraproject.org/en-US/packaging-guidelines/Scriptlets/

%description
The best open-source remote desktop client software, written in Rust.

%prep
# we have no source, so nothing here

%build
# we have no source, so nothing here

# %global __python %{__python3}

%install

mkdir -p "%{buildroot}/usr/share/filidesk" && cp -r ${HBB}/flutter/build/linux/x64/release/bundle/* -t "%{buildroot}/usr/share/filidesk"
mkdir -p "%{buildroot}/usr/bin"
install -Dm 644 $HBB/res/filidesk.service -t "%{buildroot}/usr/share/filidesk/files"
install -Dm 644 $HBB/res/filidesk.desktop -t "%{buildroot}/usr/share/filidesk/files"
install -Dm 644 $HBB/res/filidesk-link.desktop -t "%{buildroot}/usr/share/filidesk/files"
install -Dm 644 $HBB/res/128x128@2x.png "%{buildroot}/usr/share/icons/hicolor/256x256/apps/filidesk.png"
install -Dm 644 $HBB/res/scalable.svg "%{buildroot}/usr/share/icons/hicolor/scalable/apps/filidesk.svg"
mkdir -p "%{buildroot}/usr/lib/filidesk"
so=$(find "${DRMTAP_PREBUILT_DIR:-${HBB}/third_party/libdrmtap/build-pkg}" -maxdepth 1 -type f -name 'libdrmtap.so.0.*' 2>/dev/null || true)
if [ -n "$so" ]; then install -Dm 755 "$so" -t "%{buildroot}/usr/lib/filidesk"; ln -s "$(basename "$so")" "%{buildroot}/usr/lib/filidesk/libdrmtap.so.0"; fi

%files
/usr/share/filidesk/*
/usr/lib/filidesk
/usr/share/filidesk/files/filidesk.service
/usr/share/icons/hicolor/256x256/apps/filidesk.png
/usr/share/icons/hicolor/scalable/apps/filidesk.svg
/usr/share/filidesk/files/filidesk.desktop
/usr/share/filidesk/files/filidesk-link.desktop

%changelog
# let's skip this for now

%pre
# can do something for centos7
case "$1" in
  1)
    # for install
  ;;
  2)
    # for upgrade
    systemctl stop filidesk || true
  ;;
esac

%post
cp /usr/share/filidesk/files/filidesk.service /etc/systemd/system/filidesk.service
cp /usr/share/filidesk/files/filidesk.desktop /usr/share/applications/
cp /usr/share/filidesk/files/filidesk-link.desktop /usr/share/applications/
ln -sf /usr/share/filidesk/filidesk /usr/bin/filidesk
systemctl daemon-reload
systemctl enable filidesk
systemctl start filidesk
update-desktop-database

%preun
case "$1" in
  0)
    # for uninstall
    systemctl stop filidesk || true
    systemctl disable filidesk || true
    rm /etc/systemd/system/filidesk.service || true
  ;;
  1)
    # for upgrade
  ;;
esac

%postun
case "$1" in
  0)
    # for uninstall
    rm /usr/bin/filidesk || true
    rmdir /usr/lib/filidesk || true
    rmdir /usr/local/filidesk || true
    rmdir /usr/share/filidesk || true
    rm /usr/share/applications/filidesk.desktop || true
    rm /usr/share/applications/filidesk-link.desktop || true
    update-desktop-database
  ;;
  1)
    # for upgrade
    rmdir /usr/lib/filidesk || true
    rmdir /usr/local/filidesk || true
  ;;
esac
