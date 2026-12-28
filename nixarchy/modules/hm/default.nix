{ ... }:

{
  imports = [
    ../../../common/hm/default.nix

    # Reused verbatim from the hydenix host — none of these touch a hydenix
    # option. firefox.nix guards its one hydenix line on `config ? hydenix`.
    ../../../hydenix/modules/hm/firefox.nix
    ../../../hydenix/modules/hm/helium.nix
    ../../../hydenix/modules/hm/remmina.nix
    # vscode.nix is dropped here: nixarchy's apps.vscode owns installing VS Code
    # (hydenix still imports its own copy).
    ../../../hydenix/modules/hm/wolf.nix

    ./kitty.nix
    ./kraftgift.nix
    ./fcitx5.nix
    ./printer.nix
  ];
}
