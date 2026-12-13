{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  zstd,
}:

rustPlatform.buildRustPackage (_: {
  pname = "nu_plugin_compress";
  version = "0-unstable-2026-12-05";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "yybit";
    repo = "nu_plugin_compress";
    rev = "f13fc1da46e2a124bf6bbca9938a02a24736f14a";
    hash = "sha256-6ZNGVmWyZ2Ml42myizE1WOTMELEnD/9ObYI7PGcYRQs=";
  };

  cargoHash = "sha256-LbM3Ir/eQ+HKvXU3DNd/21vwQTLWNT/NkosAZmTE5lI=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ zstd ];

  meta = {
    description = "A nushell plugin for compression and decompression, supporting zstd, gzip, bzip2, and xz";
    homepage = "https://github.com/yybit/nu_plugin_compress";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ KP64 ];
    mainProgram = "nu_plugin_compress";
  };
})
