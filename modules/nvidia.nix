{ config, pkgs, lib, ... }:

{
  # Proprietärer Treiber (notwendig für Maxwell-GPUs, kein Open-Kernel-Modul)
  hardware.nvidia = {
    modesetting.enable = true;
    open = false; # Open-Source-Kernel-Modul erst ab Turing (RTX 20xx+) unterstützt

    # Die GeForce 940M ist Maxwell-Generation. Release 580 ist (Stand 2026)
    # der letzte Treiberzweig mit Maxwell/Pascal/Volta-Support.
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;

    powerManagement.enable = true;
    # finegrained Power-Management (Runtime D3) ist offiziell erst ab Turing
    # dokumentiert. Auf Maxwell kann es instabil sein, daher aus.
    powerManagement.finegrained = false;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true; # erzeugt den Befehl 'nvidia-offload'
      };
      sync.enable = false;

      # TODO: Bus-IDs mit 'lspci | grep -E "VGA|3D"' ermitteln (Werte dezimal!)
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:9:0:0";
    };
  };

  # NVIDIA-Treiber für X11/Wayland-Sessions laden
  services.xserver.videoDrivers = [ "modesetting" "nvidia" ];

  # Hyprland soll auf der Intel-GPU rendern; die NVIDIA bleibt für 'nvidia-offload'.
  # Stabiler Symlink auf die Intel-Karte (die card-Nummer kann zwischen Boots wechseln;
  # by-path scheidet aus, weil AQ_DRM_DEVICES Doppelpunkte als Trenner nutzt).
  # PCI-Adresse passend zu prime.intelBusId (PCI:0:2:0 = 0000:00:02.0).
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="card[0-9]*", KERNELS=="0000:00:02.0", SYMLINK+="dri/intel-igpu"
  '';
  environment.sessionVariables.AQ_DRM_DEVICES = "/dev/dri/intel-igpu";

  # Hardware-Videodekodierung auf der Intel-GPU (Broadwell -> i965-Treiber)
  hardware.graphics.extraPackages = [ pkgs.intel-vaapi-driver ];
}
