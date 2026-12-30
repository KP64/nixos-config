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

      yubikeys =
        let
          vendorID = "1050";
          modelID = "0407";
          name = "YubiKey OTP+FIDO+CCID";
          interfaces = [
            "03:01:01"
            "03:00:00"
            "0b:00:00"
          ];
        in
        [
          {
            name = "alibaba";
            inherit vendorID modelID interfaces;
            mapping = ":RZgKw7D6wIsCJxDZi0Nzhq06+lq+/WxbtxSziVpwsUHlePCvvoivUqXMB2QHGVmxvPFzUSxOinNakd5Bxa/I2w==,y5bw+xpm49Fb012rbCO6k9hlzcsLvzA0FKjqX68dxizYIHFw/gJavZnT9SPA5jauuyPsOEE2iMYeZ9KiQe6L4g==,es256,+presence";
            age = {
              handle = "AGE-PLUGIN-YUBIKEY-12HU2SQV9QTMNDFTLMMRL67V8JWDYQG4HDFAVP28JDJZZ766PTUKQU4L2Q9AYC476ZNSQQW7E4S";
              recipient = "age1tagpq1wh6tvpcn8mfs5r6xpf5xuzdwcy9vze9jn45rc8r5lz0auyql6h6v8pv5dm8c57qj7dreuvss3pfcv87tsp9rdgex55009s5tpgf6ytg99xmxzu4mnf8ywdv7klshsasc364prx5e6ysv24yqn2t4rydke5w4rsjy2stjhxn0n5mpp93evxd5293yny5nskxpuvqej3tm5mudxaqxdvkpqsfqclgh53cszxuy0f28ldzm5g5ddmyc0nvrrxqaq8lay23vtqng797vxf2ftjgl23g9jhpladuzj8qnx6m4phedj9yzkkvvf6959rpy0edzphk9xlte6eehrjntlsr52uq6ecfyz9g4nglprxzqjay68qm9rrp53gx6nw7un3nc3558hh92dted58s0j25glcjdtzn8w5xzyut4vzfljks5j0xw8z22zcnfh7rgeykhpy206kcu2tae7azshfm2p94wgcnc76rls4tnqygcz8hh39kqqslypznmdnr99lpr36mwz9cpkff7xc6x0x6k5mxmzyvet0vm2kkfvycnkupswp7mfewq23qgusar2q575pqvrk6h2c6xsurh56qd62x0gy4zq0kyxgruv66pkqfqhw39muqx0tgnfzqed37ewknq4sf79ys68unk3p6xqqfw83c6rpt0zlrkhjyrpsjwx890s6xy84ypfdzy84e88s2c27d5r0zrd89wztkr6qduvpnu3sjwtv806u9csgz6ydmggh8wf3kx673l5ednf8sh2aepv8l4kz0y7azpnktp6dags76u9arah3y8pzld259jn0kqfqnj5ttazj4kgqg7dkvd93nh6s3nrn8ljnk8pz4xp3c78aujjf7e3ecurpzmuyg8mqes54uckjct8sdvhrpmjvywzf70ge26xgkvcum4qxtmzphngxt6e3sfx6uzqac42mrlmg5jgfuwdyuyet22fp92cty9gxs0d0y7mfpkhj6gz79arwrgqw896549gzvzark4v4huwrzz62cwn7q04efpek4jjech8v8vd28kfc3xljxf4lc9n9tnx7uktp8m72emnrwfmdnxn4m8xn4jazmrmujsdlc2t9hsc0x0vpp400xwpq5040qj6ljtxjzlhv4u6s0w97wyj5wpnw9yg7wytd9zvva6muvx84ev8st8v2dnsqdvzgu8lsdmgss8ukw2qllptgx6s8pgecndgccp27ucc2ymwdanlqxggjpvpnf5ncq5tk3ek3h32v499er72q7gcc2m8w2zy5cahsrrzc7p9u9u77mkyqsdpjxw6qyxm9yqwjr8dsyzjzx2gyjllp3fglx0f3g5ukvx0almzvv3qg3qy2kf2e6jkdgtkmdxvpgfy44gdvmz5a53r0erxnehcgqfwefttue0twdzjndypsg3dnp07qrz7tpw66dcq09r32v0j2ce0jufjtxzsau8c2arw3szjg6nl2y0jyuxhguf9gve53luzdgy6s66fvccxn9pzf5gzh74vk80s5lsxy7wjw3kpqepvlhwvp8ekapyc0zzycnc6vvvjju4sa7aukc7w2nx6vs2gpvmz96zs92x92pdkewxlkyp9rxgpnjhwzjp0zmv594placq57880ywddvgtyxzmdmrkrn7f3r329a0vd34qgxpvw0q82qyrv6k3eez9ctecgy7ad7c2v6gnpxgh3j7qj7r3vc0h74zwd26hagtq5l4ecmetgstj76g0emny0fuggquywx9s926ewzc7pc3qm3r6z903yv2663hd9du84wz8gja8jtv42mkkkxela52ugt2y7syvxr3z2a7ykjmw4xy7ntu9tushzmhsk582k8eq36rtk0jnfqw8klvgz775etchengyfgv2x7n2sldsvghhqfugs5zpxhw97lgtts8njrvphak3w0kglx6hmry7ed5juu4j4el0v2z4pqa2r2pv4ua4wr5lvzj7eemgcrqqm8qpxfdpq";
            };
            usbguard = {
              inherit name;
              hash = "2msOvGX5iCToX2LqCqPIO9H6KxlnnkuQgfKCOZkGzNg=";
            };
          }
          {
            name = "morgiana";
            usbguard = {
              inherit name;
              hash = "Q+A8QQReKclmBSaDIYja0w4Bx6ld2IU6wF7HFKdtJ3Q=";
            };
            inherit vendorID modelID interfaces;
            mapping = ":yVHdK9qjRwBI0ljQpJNdsDSlAKatmvMFiB5H5RaWjgebzGEiTEp5dDtOk2EqnxWB48uL0F1sQAXwd/mHO9Syyw==,6FxqcIXEjnh/KA6Bjy5BhrFl8jMnsLpJ+Ph0s1XhuyQ0FJXewL3l0b0EXQ7DudMsAy7Vy0pRatsG3+AdGmMnjw==,es256,+presence";
            age = {
              handle = "AGE-PLUGIN-YUBIKEY-1UZUXKQVZQ27S6N503MQ6DRZ5ZM4FYUE3SDVRZLXNCYDGV7F0HT2Z7EE36Z4MR800YGES0SDUAV";
              recipient = "age1tagpq1dh2capeynp5x2859adumvadqht6s9qs89vzckn8kdvk9kfmuxn5c4gc6k078whjfp3avlwrduud3dfnrcejzqjpqdfha6unqsmqecp5qtjv0dd7q9s0dq2yfd83f2xtvgfldgqkvky4gs7mjtu9g0ecsvxkc3gwavpjl7hq444qt9xeqf2y8tph5rjggla903mkp6mr3r6nz9tdvhvhgj0r7hjfrjusuhnsmcm7gy64d5jn0kzzkrgav5rz7t2cpva5fgz7qarp4s64zsk5gc0ecvy2vmwss2grzzzq3wh2htdggfyyaygjwqxfvk6q60y30z4j5ppq90psdpsj40uruk2s8gnh06pls6g3sy4dsljfgk65fttpfwcn8zxs732gcdz5jgvfcsp4fjz32f4s2gkr3yvf8fw0s02c3hq6gtummva4qat7svnleg4j0628fyk6rl9aqrpuyzt485ly3wvgtnfcx2g2elq9mgk2rjcazh38pa99cxpes270uhxppysy6s49hj8qazpttm3g2nyywqg0g3ymsq0gyv8vc7ns6p9vcqsez75myy3e2sf5csv2jzd9ujaj7h32jw73mheautejnp7cuqct5v2e86vqrtyyfqrd8c7mvjlsxwcu6pfchdysreuyc3tuw4ytr2wktgk2n9tfu4rh32cg4zdx4p2efwzdmunez7krmzhq9vkga2w96auj6wp5fhyukw9674wr8zj39vu7r4d58pet5x0tgw30nej93pwal58tkhv4hnfkz540pjz3vg4mryqp5r83n9trc0pvhgea846j4xpgynxtrrf2qpqajnzxxxxmfsdx8kl7nga2ptq62x23xzzy4t2g658ug4s24ttryhf7rv2geya4pfvn9zyy4kxh6mf8lsvv098et5f5urjpansu93pgyh3pcgzc9fljtnugrk35jc9e905sdj7zg6n4u9dtj3ta62g79vygze8ssjues58z04wndjy9lj9x94fmnx9mm2xup0n6jevnmgde33ps8m02vf7gs99au6wegjwgk44p5maqckh9nvgjspzzuwdyghlt6rg6rjqygzurrzg8w99negvyyenhun5dmv0s6x8pytyjut2qtdh74ndjazwwuy4vtxqqxqs42zl4qszrqy05c9qa6t6v454p5k3d8gxhzsuh2hzxz5xyk9fdfap622hm9gzc9g62rwe33dl3q8jlkxzzpvd8khf8l8324xeqhpmyyhpt9ymurz3vqmunf4dv63qkmzjr2fxyk6eaqf3du055e06jc5n6j89x332untd4csmrghzlchcsgz82uw26heszurgegm6j5ft6823wf6r88w9dx0h2s7ua6hjqeerfjykpzgp5vnxe660h2k8jdjuknckfe9xjh5ytnjj7hsdp90fqnvvdr6t9s0nupz2l85wmvshv28den4ggyyp3sx2ur9z0lfypmt8q3pa79wf9209cpr053e0s4xs68z57qwpchmm5pt4g7scvr42jr7wgspwz3nwsgtfnq8gtjvskx2zq3ukvge3as45w7ycwfvfdrvs2l4d2t7079jy83fgxzffn4jl9fhe3yku52xvnqd8a5dv32p7jnvu24frmttapckdscu2uv0stcvwumph5tstnxffzyhqwjtkcre4u3lgx4v3qw2pnpxzqtm9umstkqyvkztkfsj4s9h9v70gv7xlxz6dvycz6xyxru4wve37vt9a5kpc3tyta9y38j5c7yxuyfl62c0rth8u9py90luwakkka7xg28g9f3nwz7x02m3yjc5jy272v4cmge9vnses9x7glsejzt9hukku9rwxqgsuvth49m8lktwx093pn8d78jwg3x68w9pxsyccjgz4qhp4kdq9pm3a7s6jkhevyccktdf80k2ujhkakz9sk6pvklxwwh96sjdwcv3h7hnk6rthve9fwrwppas4prrg95mmpdutjq80slnesu7";
            };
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
          format = "binary";
          sopsFile = ./secrets/passwd.bin;
        };
      };

      homeManager = { pkgs, ... }: {
        home = {
          shellAliases.c = "clear";
          keyboard = {
            layout = "de";
            options = [ "caps:escape" ];
          };
          packages = [
            pkgs.systemctl-tui
          ]
          ++ (lib.optionals (!host.isServer) (
            with pkgs;
            [
              igrep
              bluetui
              caligula
              kubernix
            ]
          ))
          ++ (lib.optionals (!host.isServer && host.isGraphical) (
            with pkgs;
            [
              kicad
              yubioath-flutter
            ]
          ));
        };

        sops.defaultSopsFile = ./secrets/user.yaml;

        programs = lib.optionalAttrs (!host.isServer) {
          bat.enable = true;
          cava.enable = true;
          fastfetch.enable = true;
          ripgrep.enable = true;
          skim.enable = true;
        };
      };
    };
  };
}
