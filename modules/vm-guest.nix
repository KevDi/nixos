{ pkgs, ... }:

{
  # Nur für die VM (Ausgabe thinkpad-nixos-vm), nicht auf dem echten ThinkPad.

  # QEMU Guest Agent: Kommunikation mit dem Host (z. B. sauberes Herunterfahren aus virt-manager)
  services.qemuGuest.enable = true;

  # SPICE-Gast-Daemon: Zwischenablage zwischen Host und Gast, Auflösung anpassen
  services.spice-vdagentd.enable = true;

  # Der Daemon läuft als root, der Agent muss zusätzlich in der Benutzer-Session laufen
  systemd.user.services.spice-vdagent = {
    description = "SPICE-Gast-Agent (Zwischenablage, Auflösung)";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.spice-vdagent}/bin/spice-vdagent -x";
      Restart = "on-failure";
    };
  };
}
