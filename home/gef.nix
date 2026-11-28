{ pkgs, lib, ... }:

let
  # --- GEF fork ---
  gef-bata = pkgs.stdenv.mkDerivation rec {
    pname = "gef-bata";
    version = "unstable-2025-11-06";
    src = pkgs.fetchFromGitHub {
      owner  = "ysf";
      repo   = "gef-bata";
      rev    = "dev";
      sha256 = "sha256-zW61REQILzDwWqOC3dif9xsHBdbvCAF7IseHXbSWaZk="; # your known-good SRI
    };
    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/gef-bata
      cp -r . $out/share/gef-bata/
      runHook postInstall
    '';
  };

  # --- Python dep: py-timeout (module name `timeout`) ---
  pyTimeout = pkgs.python3Packages.buildPythonPackage rec {
    pname = "py-timeout";
    version = "0.0.1";
    src = pkgs.fetchPypi {
      inherit pname version;
      sha256 = "sha256-gZ9dXtGzIN0vXLXwGmI7i+rZIxvpqhaq0ZP8tMonvCc="; # build once to get SRI, then replace
    };
    pyproject = true;
    build-system = [ pkgs.python3Packages.setuptools ];
    doCheck = false;
  };

  # feature toggles for heavy/optional stuff
  enableVoltron = false;  # set true if you want it and your nixpkgs has it
  enableAngr    = false;  # very large; enable only if needed
  enableRetdec  = false;  # large toolchain

  # --- Python packages for GEF ---
  basePy = with pkgs.python3Packages; [
    rpyc psutil pygments capstone keystone-engine unicorn
    ropper ropgadget lief pyelftools requests rich pwntools
  ]
  ++ [ pyTimeout ]
  ++ lib.optionals (enableVoltron && (pkgs.python3Packages ? voltron)) [ pkgs.python3Packages.voltron ]
  ++ lib.optionals (enableAngr    && (pkgs.python3Packages ? angr))    [ pkgs.python3Packages.angr ];

  pythonSite = pkgs.python3.sitePackages;
  pythonPath = lib.concatStringsSep ":" (map (p: "${p}/${pythonSite}") basePy);

  # wrapper that sets PYTHONPATH and sources GEF
  gdb-gef = pkgs.writeShellScriptBin "gdb-gef" ''
    export PYTHONPATH="${pythonPath}${"$"}{PYTHONPATH:+:}${"$"}{PYTHONPATH}"
    exec ${pkgs.gdb}/bin/gdb -ex 'source ${gef-bata}/share/gef-bata/gef.py' "$@"
  '';

  # native tools (guard retdec)
  nativeTools = [
    pkgs.binutils pkgs.patchelf pkgs.file pkgs.radare2 pkgs.binwalk
  ] ++ lib.optionals enableRetdec [ pkgs.retdec ];
in
{
  home.packages = [ pkgs.gdb gef-bata gdb-gef ] ++ nativeTools ++ basePy;

  xdg.configFile."gdb/gdbinit".text = ''
  set auto-load local-gdbinit on
    python
import sys
for p in "${pythonPath}".split(":"):
    if p and p not in sys.path:
        sys.path.insert(0, p)
end
    source ${gef-bata}/share/gef-bata/gef.py
  '';

  home.file.".gdbinit".text = ''source ~/.config/gdb/gdbinit'';
}
