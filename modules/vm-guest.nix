{ pkgs, ... }:

{
  # Nur für die VM (Ausgabe thinkpad-nixos-vm), nicht auf dem echten ThinkPad.

  # QEMU Guest Agent: Kommunikation mit dem Host (z. B. sauberes Herunterfahren aus virt-manager)
  services.qemuGuest.enable = true;

  # Welche Flake-Ausgabe die Rebuild-Aliase (nrs, nrb, ...) in zsh.nix bauen
  environment.sessionVariables.NIXOS_HOST = "thinkpad-nixos-vm";

  # Suspend (S3) funktioniert in der VM nicht zuverlässig: der Gast wird beim Aufwachen
  # neu gestartet und hängt dann an der LUKS-Abfrage. Daher in der VM komplett deaktiviert;
  # hypridle sperrt weiterhin, nur das anschließende "systemctl suspend" läuft ins Leere.
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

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
