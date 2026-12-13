{
  description = "WhichSpace no animation";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};
      inherit (pkgs) lib;
    in
    {
      packages.${system} = rec {
        default = whichspace-noanim;

        whichspace-noanim = pkgs.stdenvNoCC.mkDerivation {
          pname = "whichspace-noanim";
          version = "1.5.1";

          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./Package.resolved
              ./Vendor
              ./WhichSpace
              ./WhichSpace.xcodeproj
            ];
          };

          __noChroot = true;

          buildPhase = ''
            runHook preBuild

            export HOME=$TMPDIR/home CFFIXED_USER_HOME=$TMPDIR/home
            mkdir -p "$HOME"
            export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
            export PATH=$PATH:/usr/bin:/bin:/usr/sbin:/sbin

            xcodebuild build \
              -project WhichSpace.xcodeproj \
              -scheme WhichSpace \
              -configuration Release \
              -destination 'generic/platform=macOS' \
              -derivedDataPath "$TMPDIR/derived" \
              -clonedSourcePackagesDirPath "$TMPDIR/packages" \
              -onlyUsePackageVersionsFromResolvedFile \
              -skipMacroValidation \
              -skipPackagePluginValidation \
              -IDEPackageSupportDisableManifestSandbox=YES \
              -IDEPackageSupportDisablePluginExecutionSandbox=YES \
              ARCHS=arm64 \
              CODE_SIGN_IDENTITY=- \
              DEVELOPMENT_TEAM= \
              ENABLE_HARDENED_RUNTIME=NO \
              ENABLE_USER_SCRIPT_SANDBOXING=NO \
              OTHER_SWIFT_FLAGS='$(inherited) -disable-sandbox'

            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            mkdir -p $out/Applications
            cp -R "$TMPDIR/derived/Build/Products/Release/WhichSpace.app" $out/Applications/
            runHook postInstall
          '';

          dontFixup = true;

          meta = {
            description = "WhichSpace no animation";
            homepage = "https://github.com/etaconv/WhichSpace-NoAnim";
            license = lib.licenses.mit;
            platforms = [ system ];
          };
        };
      };

      formatter.${system} = pkgs.nixfmt;
    };
}
