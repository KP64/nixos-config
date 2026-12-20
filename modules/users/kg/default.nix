{ den, lib, ... }:
let
  user = "kg";
in
{
  den = {
    users.${user} = {
      hosts = [ (den.lib.cond.predicate "allHosts") ];
      classes = [ "homeManager" ];

      isAdmin = true;

      yubikeys = [
        {
          name = "alibaba";
          vendorID = "1050";
          modelID = "0407";
          mapping = ":RZgKw7D6wIsCJxDZi0Nzhq06+lq+/WxbtxSziVpwsUHlePCvvoivUqXMB2QHGVmxvPFzUSxOinNakd5Bxa/I2w==,y5bw+xpm49Fb012rbCO6k9hlzcsLvzA0FKjqX68dxizYIHFw/gJavZnT9SPA5jauuyPsOEE2iMYeZ9KiQe6L4g==,es256,+presence";
          ageplugin = "AGE-PLUGIN-YUBIKEY-12HU2SQV9QTMNDFTLMMRL67V8JWDYQG4HDFAVP28JDJZZ766PTUKQU4L2Q9AYC476ZNSQQW7E4S";
          usbguard = {
            name = "YubiKey OTP+FIDO+CCID";
            hash = "2msOvGX5iCToX2LqCqPIO9H6KxlnnkuQgfKCOZkGzNg=";
          };
          interfaces = [
            "03:01:01"
            "03:00:00"
            "0b:00:00"
          ];
        }
        {
          name = "morgiana";
          usbguard = {
            name = "YubiKey OTP+FIDO+CCID";
            hash = "Q+A8QQReKclmBSaDIYja0w4Bx6ld2IU6wF7HFKdtJ3Q=";
          };
          vendorID = "1050";
          modelID = "0407";
          mapping = ":yVHdK9qjRwBI0ljQpJNdsDSlAKatmvMFiB5H5RaWjgebzGEiTEp5dDtOk2EqnxWB48uL0F1sQAXwd/mHO9Syyw==,6FxqcIXEjnh/KA6Bjy5BhrFl8jMnsLpJ+Ph0s1XhuyQ0FJXewL3l0b0EXQ7DudMsAy7Vy0pRatsG3+AdGmMnjw==,es256,+presence";
          ageplugin = "AGE-PLUGIN-YUBIKEY-1UZUXKQVZQ27S6N503MQ6DRZ5ZM4FYUE3SDVRZLXNCYDGV7F0HT2Z7EE36Z4MR800YGES0SDUAV";
          interfaces = [
            "03:01:01"
            "03:00:00"
            "0b:00:00"
          ];
        }
      ];
    };

    aspects.${user} = { host, ... }: {
      includes =
        (with den; [
          (batteries.unfree [
            "cccl"
            "cuda_crt"
            "cuda_cudart"
            "cuda_nvcc"
            "cuda_nvrtc"
            "cudnn"
            "libcublas"
            "libcufft"
            "libcurand"
            "libcusparse"
            "libnpp"
            "libnvjitlink"
            "libnvvm"
          ])
          aspects.catppuccin
        ])
        ++ (with den.aspects.gaming._; [
          steam
          lutris
        ]);

      user = { config, user, ... }: {
        openssh.authorizedKeys.keyFiles = map (
          yk: ./keys/id_ed25519_sk_${yk.name}_servers.pub
        ) user.yubikeys;
        hashedPasswordFile = config.sops.secrets."${user.name}_password".path;
        extraGroups = map (group: group.name) (
          with config.users.groups;
          [
            input
            video
          ]
        );
      };

      provides.to-hosts.nixos = {
        programs = lib.optionalAttrs (!host.isServer) {
          ausweisapp = {
            enable = true;
            openFirewall = true;
          };
          localsend = {
            enable = true;
            openFirewall = true;
          };
          thunar.enable = true;
        };

        sops.secrets."${user}_password" = {
          neededForUsers = true;
          key = "password";
          sopsFile = ./secrets/system.yaml;
        };
      };

      homeManager = { pkgs, ... }: {
        home = {
          shellAliases.c = "clear";
          keyboard = {
            layout = "de";
            options = [ "caps:escape" ];
          };
          language.base = lib.mkIf (!host.isServer) "ru_RU.UTF-8";
          packages =
            (with pkgs; [
              igrep
              systemctl-tui
            ])
            ++ (lib.optionals (!host.isServer && host.isGraphical) (
              with pkgs;
              [
                kicad
                signal-desktop
                yubioath-flutter
              ]
            ))
            ++ (lib.optionals (!host.isServer) (
              with pkgs;
              [
                bluetui
                caligula
                kubernix
              ]
            ));
        };

        sops.defaultSopsFile = ./secrets/user.yaml;

        programs = {
          bat.enable = true;
          cava.enable = !host.isServer;
          fastfetch.enable = true;
          ripgrep.enable = true;
          skim.enable = true;
        };
      };
    };
  };
}
