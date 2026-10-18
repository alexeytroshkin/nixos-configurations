{ unityhub, fetchurl }:
unityhub.overrideAttrs (old: {
  version = "3.22.2";
  src = fetchurl {
    url = "https://hub-dist.unity3d.com/artifactory/hub-debian-prod-local/pool/main/u/unity/unityhub_amd64/UnityHubSetup-3.22.2-amd64.deb";
    hash = "sha256-oFI6YvxvIhqc6icso0dxlnH81Rm4sdn/gzo5FN7BIiA=";
  };

  # Hub 3.22 ships under /usr/lib and includes a standalone CLI binary.
  # Reuse nixpkgs' FHS environment for both launchers and their Editor children.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib $out/bin
    mv usr/lib/unityhub $out/lib/
    mv usr/share $out/share

    makeWrapper ${old.fhsEnv}/bin/unityhub-fhs-env $out/lib/unityhub/unityhub \
      --add-flags $out/lib/unityhub/unityhub-bin \
      --prefix PATH : $out/bin \
      --argv0 unityhub
    ln -s ../lib/unityhub/unityhub $out/bin/unityhub

    makeWrapper ${old.fhsEnv}/bin/unityhub-fhs-env $out/bin/unity \
      --add-flags $out/lib/unityhub/resources/unity \
      --set UNITY_NO_UPDATE_CHECK 1 \
      --argv0 unity

    substituteInPlace $out/share/applications/unityhub.desktop \
      --replace-fail "Exec=unityhub %U" "Exec=$out/bin/unityhub %U"

    # Nix owns Hub updates; keep the upstream auto-updater disabled.
    rm $out/lib/unityhub/resources/package-type

    runHook postInstall
  '';

  # The upstream updater targets the nixpkgs tree, not this local override.
  passthru = builtins.removeAttrs old.passthru [ "updateScript" ];
  meta = old.meta // {
    changelog = "https://unity.com/unity-hub/release-notes#3.22.2";
  };
})
