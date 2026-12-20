{ pkgs, ... }:

let
  # Eigenes SDDM-Theme mit Hintergrund-, Profilbild und Benutzer-/Passwortfeld
  loginTheme = pkgs.runCommand "sddm-theme-login" { } ''
    dir=$out/share/sddm/themes/login
    mkdir -p $dir
    cp ${../home/kev/wallpaper/login.jpg} $dir/login.jpg
    cp ${../home/kev/profile/profile.jpeg} $dir/profile.jpeg
    cp ${./sddm-theme/Main.qml} $dir/Main.qml
    cat > $dir/metadata.desktop <<'EOF'
    [SddmGreeterTheme]
    Name=login
    Description=Einfaches Login-Theme mit Hintergrund- und Profilbild
    Author=kev
    Version=1.0
    Type=sddm-theme
    MainScript=Main.qml
    ConfigFile=theme.conf
    QtVersion=6
    EOF
    touch $dir/theme.conf
  '';
in
{
  environment.systemPackages = [ loginTheme ];
  services.displayManager.sddm.theme = "login";
}
