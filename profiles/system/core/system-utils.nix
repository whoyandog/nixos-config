{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    # neovim
    git
    ouch
    fastfetch
    tree
  ];
}
