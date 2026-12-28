{
  self,
  inputs,
  withSystem,
  ...
}:
{
  flake = {
    nixosModules.systemPackages =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          #: formulae, CLI
          imagemagick
          ffmpeg
          gawk
          wget

          #: linux, CLI
          bc
          file
          gcc
          gnumake
          openfoam
          openfoam14
          pigz
          toybox
          unzip
          vim
          zlib
        ];

        environment.interactiveShellInit = ''
          source ${pkgs.openfoam}/etc/profile.d/foam.sh
          source ${pkgs.openfoam14}/etc/profile.d/foam.sh
        '';
      };

    nixosModules.system =
      { pkgs, ... }:
      {
        programs.nix-ld.enable = true;
        time.timeZone = "Europe/Helsinki";
        users.defaultUserShell = pkgs.zsh;
      };

    nixosModules.syncthing =
      {
        config,
        userName,
        syncthing,
        ...
      }:
      let
        # This host's syncthing view, derived by name == its system hostname.
        inherit (syncthing.settingsFor config.networking.hostName) devices folders;
      in
      {
        sops = {
          defaultSopsFile = ../../secrets/syncthing.yaml;
          # Host age key used to decrypt at activation; create it before rebuild.
          age.keyFile = "/var/lib/sops-nix/key.txt";
          secrets = {
            "syncthing/key".owner = userName;
            "syncthing/cert".owner = userName;
          };
        };

        services.syncthing = {
          enable = true;
          user = userName;
          dataDir = "/home/${userName}";
          configDir = "/home/${userName}/.config/syncthing";
          overrideDevices = true;
          overrideFolders = true;
          key = config.sops.secrets."syncthing/key".path;
          cert = config.sops.secrets."syncthing/cert".path;
          settings = {
            inherit devices folders;
            gui.address = "127.0.0.1:8384";
            options.relaysEnabled = false;
            options.urAccepted = -1;
          };
        };
      };

    nixosConfigurations.wsl = withSystem "x86_64-linux" (
      { pkgs, ... }:
      inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          { nixpkgs.pkgs = pkgs; }
          self.commonModule
          self.nixosModules.systemPackages
          self.nixosModules.system
          self.nixosModules.syncthing
          inputs.nixos-wsl.nixosModules.default
          inputs.sops-nix.nixosModules.sops
          (
            { userName, ... }:
            {
              networking.hostName = "wsl";
              system.stateVersion = "27.05";
              wsl.defaultUser = userName;
              wsl.enable = true;
            }
          )
        ];
      }
    );
  };
}
