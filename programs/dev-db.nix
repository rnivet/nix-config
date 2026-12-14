{pkgs, ...}: {
  home.packages = with pkgs; [
    mongosh
    mongodb-tools
    postgresql_18
  ];
}
