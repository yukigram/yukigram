{system ? builtins.currentSystem}: let
  # SPDX-SnippetBegin
  # SPDX-SnippetCopyrightText: Contributors to the Sprinkles project
  # SPDX-License-Identifier: MIT OR Apache-2.0
  fix = f: let x = f x; in x;
  fixWithOverride = m: o: f: final: let prev = f final; in m prev (o final prev);
  toOverride = x:
    if builtins.isFunction x
    then
      final: prev: let
        xWithPrev = x prev;
      in
        if builtins.isFunction xWithPrev
        then x final prev
        else xWithPrev
    else final: prev: x;
  fixOverridableWith = e: f: let
    override' = m: o: fixOverridableWith e (fixWithOverride m (toOverride o) f);
  in
    (fix f)
    // e
    // {
      override = override' (x: o: x // o);
      # https://git.afnix.fr/sprinkles/sprinkles/pulls/14#issuecomment-8171
      follows = override' (x: o: x // builtins.mapAttrs (k: v: x.${k} // v) o);
    };
  new = fixOverridableWith {type = "sprinkle";};
  # SPDX-SnippetEnd
  makeOverridable = func: defargs:
    (func defargs)
    // {
      override = args: makeOverridable func (defargs // args);
    };
in
  new (self: {
    sources = import ./npins {};

    inputs = {
      pkgs' = import self.sources.nixpkgs {inherit system;};
      pkgs = import (self.inputs.pkgs'.applyPatches {
        src = self.sources.nixpkgs;
        patches = with self.inputs.pkgs'; [
          # XXX: https://github.com/NixOS/nixpkgs/pull/595331
          (fetchpatch2 {
            url = "https://github.com/NixOS/nixpkgs/commit/24bccb1940b2210e3d07a1effa3f16491063bd7a.diff?full_index=1";
            hash = "sha256-o3yCit/AKNSifc19MQVOXp5sKP8MGGQH92Wd1K9M3AY=";
          })
          (fetchpatch2 {
            url = "https://github.com/NixOS/nixpkgs/commit/0824115ed3e1526f33ea79e270cdb6166ac083ec.diff?full_index=1";
            hash = "sha256-f8NacYd4HB9xw7lmUKQ0dbLVQVssqHLdfdir/z/lstI=";
          })
          (fetchpatch2 {
            url = "https://github.com/NixOS/nixpkgs/commit/d7322d7f58c6abfe160de1188325820f0f2952fe.diff?full_index=1";
            hash = "sha256-bF5E6BaJmYPpAeN5hv37Gr+2sIHR+5dN53L2oZ9jyfU=";
          })
        ];
      }) {inherit system;};
      nixpak = import self.sources.nixpak;
    };

    packages = {
      default = self.packages.nixpak;
      nonisolated = self.inputs.pkgs.callPackage ./package.nix {};
      nixpak = self.nixpak.yukigram.config.env;
    };

    nixpak.yukigram = makeOverridable (import ./nixpak.nix) {
      inherit (self.inputs) pkgs nixpak;
      yukigram = self.packages.nonisolated;
    };
  })
