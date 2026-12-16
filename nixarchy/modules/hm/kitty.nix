{ ... }:

{
  # Omarchy ships foot and binds its terminal key to it. Kitty is installed by
  # nixarchy's apps.kitty; both can coexist. Rebind in
  # ~/.config/hypr/bindings.lua if you want the menu to open kitty.
  home.file.".config/kitty/kitty.conf" = {
    source = ./kitty/kitty.conf;
    force = true;
  };
}
