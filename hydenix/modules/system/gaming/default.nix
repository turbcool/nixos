{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.local.features.gaming;
in

{
  imports = [
    ./vr.nix
  ];

  config = lib.mkIf cfg.enable {
    # steam and prismlauncher now come from nixarchy's apps selection
    # (programs.nixarchy.apps.{steam,minecraft}); removed here so they are not
    # duplicated.
    environment.systemPackages = with pkgs; [
      pkgs.lutris
    ];
  };
}
