{ inputs }:

[
  inputs.hyprcapture.overlays.default
  (final: _prev: {
    wallr = inputs.wallr.packages.${final.stdenv.hostPlatform.system}.wallr;
  })
]
