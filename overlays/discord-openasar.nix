{ ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      discord = prev.discord.override { withOpenASAR = true; };
    })
  ];
}
