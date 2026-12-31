Name:       filidesk
Version:    1.5.7
Release:    0
Summary:    RPM package
License:    GPL-3.0
URL:        https://github.com/lunepot/FiliDesk
Vendor:     FiliDesk
Requires:   gtk3 libxcb libXfixes alsa-lib libva2 gstreamer1-plugins-base
Recommends: libayatana-appindicator-gtk3 libxdo

# https://docs.fedoraproject.org/en-US/packaging-guidelines/Scriptlets/

%description
The best open-source remote desktop client software, written in Rust.

%prep
# we have no source, so nothing here

%build
# we have no source, so nothing here

%global __python %{__python3}

%install
mkdir -p %{buildroot}/usr/bin/
mkdir -p %{buildroot}/usr/share/filidesk/
mkdir -p %{buildroot}/usr/share/filidesk/files/
mkdir -p %{buildroot}/usr/share/icons/hicolor/256x256/apps/
mkdir -p %{buildroot}/usr/share/icons/hicolor/scalable/apps/
install -m 755 $HBB/target/release/filidesk %{buildroot}/usr/bin/filidesk
install $HBB/libsciter-gtk.so %{buildroot}/usr/share/filidesk/libsciter-gtk.so
install $HBB/res/filidesk.service %{buildroot}/usr/share/filidesk/files/
install $HBB/res/128x128@2x.png %{buildroot}/usr/share/icons/hicolor/256x256/apps/filidesk.png
install $HBB/res/scalable.svg %{buildroot}/usr/share/icons/hicolor/scalable/apps/filidesk.svg
install $HBB/res/filidesk.desktop %{buildroot}/usr/share/filidesk/files/
install $HBB/res/filidesk-link.desktop %{buildroot}/usr/share/filidesk/files/

%files
/usr/bin/filidesk
/usr/share/filidesk/libsciter-gtk.so
/usr/share/filidesk/files/filidesk.service
/usr/share/icons/hicolor/256x256/apps/filidesk.png
/usr/share/icons/hicolor/scalable/apps/filidesk.svg
/usr/share/filidesk/files/filidesk.desktop
/usr/share/filidesk/files/filidesk-link.desktop
/usr/share/filidesk/files/__pycache__/*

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
    rm /usr/share/applications/filidesk.desktop || true
    rm /usr/share/applications/filidesk-link.desktop || true
    update-desktop-database
  ;;
  1)
    # for upgrade
  ;;
esac
