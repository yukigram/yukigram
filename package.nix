{
  lib,
  stdenv,
  telegram-desktop,
  cmark-gfm,
  gst_all_1,
  pango,
  cairo,
  tlottie,
  rustPlatform,
}:
telegram-desktop.overrideAttrs (final: prev: {
  pname = "yukigram";
  unwrapped = prev.unwrapped.overrideAttrs (final: prev: {
    pname = "yukigram-unwrapped";
    version = "7.5.4.0-rc.1+wip";
    src = prev.src.overrideAttrs {
      rev = "v7.5.4"; # tdesktop-source-rev
      hash = "sha256-vOXTihFfhmasCY24KZi+3meZ2Y278gE2X8MeW0LdU/I="; # tdesktop-source-hash
    };
    # XXX: fetchCargoVendor does not support overriding
    # TODO: autoupdate? `nix-build --no-out-link -A packages.nonisolated.unwrapped.cargoDeps`
    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit (final) pname version src cargoRoot;
      hash = "sha256-LTUfEx0W4Zse7n8Yuvo6M8xz1qaw138JEifl5MsBbfI=";
    };
    cmakeFlags =
      prev.cmakeFlags
      ++ [
        (lib.cmakeBool "DEVEL" true)
      ];
    patches = let
      readDir' = d: lib.pipe d [builtins.readDir builtins.attrNames (map (lib.path.append d))];
    in
      (prev.patches or []) ++ (readDir' ./tdesktop/cur);
    meta = {
      description = "Telegram Desktop, minus the bullshit, plus the features";
      homepage = "https://github.com/yukigram/yukigram";
      changelog = "https://github.com/yukigram/yukigram/releases";
      mainProgram = "io.github.yukigram.devel";
    };
  });

  # webkitgtk requires gstreamer for audio support
  buildInputs =
    (prev.buildInputs or [])
    ++ [
      gst_all_1.gstreamer
      gst_all_1.gst-plugins-base
      gst_all_1.gst-plugins-good
      gst_all_1.gst-plugins-bad
    ];

  # Disable substitution in `share/dbus-1/services/` as there is no absolute path now
  postFixup =
    if stdenv.hostPlatform.isLinux
    then ""
    else prev.postFixup;
})
