# Virtualisation: NVIDIA container toolkit (Docker is rootless via nixarchy on
# the desktop, rooted for hydenix from common/modules/docker.nix).
{ config, lib, ... }:

let
  cfg = config.local.features.work;
in

{
  config = lib.mkIf cfg.enable {
    hardware.nvidia-container-toolkit.enable = true;
  };
}
