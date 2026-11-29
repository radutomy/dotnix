_: {
  flake.modules.nixos.atakserver = {
    virtualisation.oci-containers = {
      backend = "docker";
      containers.atakserver = {
        image = "ghcr.io/grangedevgroup-code/golangtakserver:latest";
        ports = [ "8088:8087" ];
        volumes = [ "golangtakserver-data:/data" ];
      };
    };
  };
}
