{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Use each host's XDG paths and encode spaces without escaping path separators.
  bookmark =
    directory: "file://${lib.concatMapStringsSep "/" lib.escapeURL (lib.splitString "/" directory)}";
in

{
  xdg = {
    portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gnome ];
      config = {
        niri = {
          default = [ "gnome" ];
        };
      };
    };
    userDirs = {
      enable = true;
      createDirectories = true;
      setSessionVariables = true;
    };
  };

  gtk.gtk3.bookmarks = map bookmark (
    lib.filter (directory: directory != null) (
      with config.xdg.userDirs;
      [
        download
        documents
        projects
        pictures
        music
        videos
        desktop
      ]
    )
  );
}
