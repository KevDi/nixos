{ pkgs, ... }:

{
  networking.networkmanager = {
    enable = true;
    plugins = with pkgs; [
      networkmanager-openvpn
    ];
  };
  # WireGuard wird von NetworkManager (>= 1.16) nativ unterstützt,
  # kein separates Plugin-Paket nötig. wireguard-tools für CLI-Diagnose:
  environment.systemPackages = with pkgs; [ wireguard-tools ];

  networking.firewall.enable = true;

  # WICHTIG: 'networking.wireless.enable' hier NICHT manuell setzen!
  # Das NixOS-Modul services.networkmanager setzt diese Option bereits selbst
  # (im "dbusControlled"-Modus). Eine eigene Zuweisung auf derselben
  # Prioritätsstufe führt zu "conflicting definition values".
}
