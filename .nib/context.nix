{ flake, ... }:
{
  nixvim = flake.nixvimConfig builtins.currentSystem;
}
