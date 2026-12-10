{ ... }:

{
  programs.firefox = {
    enable = true;
    languagePacks = [ "de" ];
    preferences = {
      "intl.locale.requested" = "de";
    };
  };
}
