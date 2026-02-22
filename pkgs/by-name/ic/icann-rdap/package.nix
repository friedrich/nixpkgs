{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "icann-rdap";
  version = "0.0.27";

  src = fetchFromGitHub {
    owner = "icann";
    repo = "icann-rdap";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+q+gKAiFXuzJhTaWJbVvCQI1/9sx9DVl4Le09bqFJPo=";
  };

  cargoHash = "sha256-/5tiuASF7DPHbvpe1N3wKMeOn8Rg+taz8yk9YwZeg8o=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ openssl ];

  env.OPENSSL_NO_VENDOR = true;

  patches = lib.optionals stdenv.hostPlatform.isDarwin [
    # On macOS, the `directories` crate ignores XDG variables and relies on
    # HOME.  The integration tests clear the child process environment, so
    # HOME must be forwarded explicitly.
    # https://github.com/icann/icann-rdap/issues/138
    ./fix-integration-tests-home.patch
  ];

  nativeCheckInputs = lib.optionals stdenv.hostPlatform.isDarwin [ writableTmpDirAsHomeHook ];
  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Official ICANN RDAP tools, containing cli client and server";
    mainProgram = "rdap";
    homepage = "https://github.com/icann/icann-rdap";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ paumr ];
  };
})
