{
  outputs = inputs: import ./nix inputs;
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
}
