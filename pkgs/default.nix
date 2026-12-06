# Custom packages, that can be defined similarly to ones from nixpkgs
# You can build them using 'nix build .#example'
pkgs: {
  opencode-browse = pkgs.callPackage ./opencode-browse/package.nix { };
  radar-desktop-bin = pkgs.callPackage ./radar-desktop-bin/package.nix { };
}
