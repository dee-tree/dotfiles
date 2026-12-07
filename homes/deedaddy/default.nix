{
  config,
  pkgs,
  cfg,
  lib,
  ...
}: let
  username = "deetree";
in {
  imports = [
    ../../profiles/core.nix
    ../../profiles/dev.nix
  ];

  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (pkgs.lib.getName pkg) [
      "bws"
    ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.05";

    packages = with pkgs; [
      bws
    ];
  };
  programs.bash = {
    enable = true;
    # on login shell, bashrc is not always called. Profile is
    profileExtra = ''
        [[ -f ~/.bashrc ]] && . ~/.bashrc
      '';
    initExtra = ''
      if [[ $- == *i* && -z "''${BASH_EXECUTION_STRING}" \
            && $(${pkgs.procps}/bin/ps --no-header --pid=$PPID --format=comm) != "fish" ]]; then
        shopt -q login_shell && LOGIN_OPTION="--login" || LOGIN_OPTION=""
        exec ${lib.getExe pkgs.fish} $LOGIN_OPTION
      fi
    '';
  };
}
