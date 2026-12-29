# TODO: (added 2026-12) once on kernel 7.5, delete this file and its line in main.nix
# Power modes driver from 7.5, the first kernel to support the Book Pro 14
_: {
  flake.modules.nixos.nixmi-bitland-mifs-wmi =
    { config, pkgs, ... }:
    let
      inherit (config.boot.kernelPackages) kernel;
      modules = "lib/modules/${kernel.modDirVersion}";
    in
    {
      boot.extraModulePackages = [
        (pkgs.stdenv.mkDerivation {
          pname = "bitland-mifs-wmi";
          inherit (kernel) version;
          src = pkgs.fetchurl {
            url = "https://raw.githubusercontent.com/torvalds/linux/82fcec964621184cb84f5bd5eb91793fd47ad1c4/drivers/platform/x86/bitland-mifs-wmi.c";
            hash = "sha256-9LOd77OvMxdkt1CS//3VKGJYUPSHrE0Na2ELbDEGZvY=";
          };
          dontUnpack = true;
          nativeBuildInputs = kernel.moduleBuildDependencies;
          buildPhase = ''
            cp $src bitland-mifs-wmi.c
            echo "obj-m := bitland-mifs-wmi.o" > Makefile
            make -C ${kernel.dev}/${modules}/build M=$PWD modules
          '';
          installPhase = "install -Dm644 -t $out/${modules}/updates bitland-mifs-wmi.ko";
        })
      ];
    };
}
