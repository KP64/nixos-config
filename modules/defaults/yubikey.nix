{ den, ... }: {
  den = {
    schema.user = { lib, ... }: {
      options.yubikeys = lib.mkOption {
        default = [ ];
        type =
          let
            inherit (lib) types;
          in
          types.listOf (
            types.submodule {
              options = {
                name = lib.mkOption {
                  readOnly = true;
                  type = types.nonEmptyStr;
                  description = "Your arbitrary friendly name for the yubikey";
                  example = "Alibaba";
                };
                usbguard = lib.mkOption {
                  readOnly = true;
                  type = lib.types.submodule {
                    options = {
                      name = lib.mkOption {
                        readOnly = true;
                        type = types.nonEmptyStr;
                        description = "The name produced by usbguard.";
                        example = "YubiKey OTP+FIDO+CCID";
                      };
                      hash = lib.mkOption {
                        readOnly = true;
                        type = types.strMatching ".{44}";
                        description = "Hash produced by usbguard.";
                        example = "2msOvGX5iCToX2LqCqPIO9H6KxlnnkuQgfKCOZkGzNg=";
                      };
                    };
                  };
                };
                vendorID = lib.mkOption {
                  readOnly = true;
                  type = types.strMatching ".{4}";
                  description = "Vendor ID. Typically 1050 for yubico.";
                  example = "1050";
                };
                modelID = lib.mkOption {
                  readOnly = true;
                  type = types.strMatching ".{4}";
                  description = "Yubikey model ID.";
                  example = "0407";
                };
                mapping = lib.mkOption {
                  readOnly = true;
                  type = types.strMatching ":.{193}";
                  description = ''The mapping gotten from pam2ufcfg including the prefix ":".'';
                  example = ":RZgKw7D6wIsCJxDZi0Nzhq06+lq+/WxbtxSziVpwsUHlePCvvoivUqXMB2QHGVmxvPFzUSxOinNakd5Bxa/I2w==,y5bw+xpm49Fb012rbCO6k9hlzcsLvzA0FKjqX68dxizYIHFw/gJavZnT9SPA5jauuyPsOEE2iMYeZ9KiQe6L4g==,es256,+presence";
                };
                age = lib.mkOption {
                  default = null;
                  description = "The age identity of this yubikey. Null if it is not used with age.";
                  type = types.nullOr (
                    types.submodule {
                      options = {
                        handle = lib.mkOption {
                          readOnly = true;
                          type = types.strMatching "AGE-PLUGIN-YUBIKEY-.{75}";
                          description = "The AGE-PLUGIN-YUBIKEY-* string from the age-plugin-yubikey --identity command.";
                          example = "AGE-PLUGIN-YUBIKEY-12HU2SQV9QTMNDFTLMMRL67V8JWDYQG4HDFAVP28JDJZZ766PTUKQU4L2Q9AYC476ZNSQQW7E4S";
                        };
                        recipient = lib.mkOption {
                          readOnly = true;
                          type = types.strMatching "age1tagpq.{2006}";
                          description = "Public age recipient of this yubikey.";
                          example = "age1tagpqyubikey1q2w3e4r5t6y7u8i9o0p";
                        };
                      };
                    }
                  );
                };
                interfaces = lib.mkOption {
                  readOnly = true;
                  type = types.listOf (types.strMatching ".{2}:.{2}:.{2}");
                  description = "Interfaces the yubikey uses.";
                  example = [
                    "03:01:01"
                    "03:00:00"
                    "0b:00:00"
                  ];
                };
              };
            }
          );
      };
    };

    default.includes = [ den.aspects.yubikey ];
    aspects.yubikey = { lib, ... }: {
      settings.lockOnRemoval = lib.mkOption {
        default = true;
        type = lib.types.bool;
        example = false;
        description = "Whether to lock the session on yubikey removal";
      };

      homeManager =
        { config, user, ... }:
        let
          ageKeys = user.yubikeys |> builtins.filter (yubi: yubi.age != null) |> map (yubi: yubi.age.handle);
          keyPath = "sops/age/keys.txt";
        in
        lib.mkIf (ageKeys != [ ]) {
          sops.age.keyFile = "${config.xdg.configHome}/${keyPath}";
          xdg.configFile.${keyPath} = {
            force = true;
            text = lib.concatLines ageKeys;
          };
        };

      nixos =
        {
          host,
          config,
          pkgs,
          ...
        }:
        let
          usersWithKeys = host.users |> lib.attrValues |> builtins.filter (user: user.yubikeys != [ ]);

          mappings = map (
            user: user.name + lib.concatMapStrings (yubi: yubi.mapping) user.yubikeys
          ) usersWithKeys;
        in
        lib.mkMerge [
          {
            security.pam.u2f = {
              enable = mappings != [ ];
              settings = {
                cue = true;
                control = "required";
                cue_prompt = "Touch security key to continue";
                origin = "pam://nixos-yubi";
                authfile =
                  lib.mkIf config.security.pam.u2f.enable
                  <| pkgs.writeText "u2f-mappings"
                  <| lib.concatLines
                  <| mappings;
              };
            };
          }
          (lib.mkIf config.security.pam.u2f.enable {
            programs.yubikey-manager.enable = true;
            # Taken from: https://wiki.nixos.org/wiki/Yubikey#Locking_the_screen_when_a_Yubikey_is_unplugged
            services.udev.extraRules =
              let
                mkRule = { modelID, vendorID }: ''
                  ACTION=="remove",\
                   ENV{ID_BUS}=="usb",\
                   ENV{ID_MODEL_ID}=="${modelID}",\
                   ENV{ID_VENDOR_ID}=="${vendorID}",\
                   ENV{ID_VENDOR}=="Yubico",\
                   RUN+="${lib.getExe' pkgs.systemd "loginctl"} lock-sessions"
                '';

                rules =
                  usersWithKeys
                  |> lib.concatMap (user: user.yubikeys)
                  |> map (yubi: mkRule { inherit (yubi) modelID vendorID; })
                  |> lib.unique
                  |> lib.concatLines;
              in
              lib.optionalString host.settings.yubikey.lockOnRemoval rules;
          })
        ];
    };
  };
}
