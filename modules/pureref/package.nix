{ appimageTools, makeDesktopItem, writeText }:
let
  pname = "pureref";
  version = "2.1.4";   # bump this and the AppImage filename on update

  # The AppImage committed next to this file (flakes only see git-tracked files)
  src = ./PureRef-${version}_x64.Appimage;

  # Unpacked copy of the AppImage, used here only to borrow its icons
  extracted = appimageTools.extract { inherit pname version src; };

  # Launcher entry (rofi, menus, "Open with"). MimeType declares which file
  # types this app can open, but not what a .pur file is: that is the XML below
  desktopItem = makeDesktopItem {
    name = "pureref";
    desktopName = "PureRef";
    comment = "Reference image viewer";
    exec = "pureref %F";                      # %F = pass opened files as arguments
    icon = "pureref";                         # must match an icon name in the AppImage
    categories = [ "Graphics" ];
    mimeTypes = [ "application/x-pureref" ];
  };

  # Teaches the system's MIME database that *.pur files are
  # application/x-pureref, so a default application can be assigned to them
  mimeXml = writeText "pureref-mime.xml" ''
    <?xml version="1.0" encoding="UTF-8"?>
    <mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
      <mime-type type="application/x-pureref">
        <comment>PureRef board</comment>
        <glob pattern="*.pur"/>
      </mime-type>
    </mime-info>
  '';
in
# Wrap the AppImage so it runs on NixOS (provides the libraries it expects)
appimageTools.wrapType2 {
  inherit pname version src;

  # Force X11 rendering via XWayland; PureRef's Qt build misbehaves on native Wayland
#  profile = "export QT_QPA_PLATFORM=xcb";

  # Files copied into the final package. Only files inside this package's output
  # are linked into /run/current-system/sw/share, which is where launchers look
  extraInstallCommands = ''
    mkdir -p $out/share/applications $out/share/mime/packages

    # launcher entry, .pur MIME definition & Borrow the app's own icons
    cp ${desktopItem}/share/applications/*.desktop $out/share/applications/
    cp ${mimeXml} $out/share/mime/packages/pureref.xml
    cp -r ${extracted}/usr/share/icons $out/share/ 2>/dev/null || true
  '';
}