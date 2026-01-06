{ stdenv
, lib
, fetchFromGitHub
, cmake
, pkg-config
, git
, openssl
, gtk4
, networkmanager
, libsysprof-capture
, pcre2
, util-linux
, libselinux
, libsepol
, libnl
, SDL2
, SDL2_ttf
, SDL2_image
, ffmpeg
, libxml2
, cacert
, libwebp
, polkit
}:
let
  hostap = fetchFromGitHub {
    owner = "rolandoislas";
    repo = "drc-hostap";
    rev = "418e5e206786de2482864a0ec3a59742a33b6623";
    hash = "sha256-kAv/PetD6Ia5NzmYMWWyWQll1P+N2bL/zaV9ATiGVV0=";
    leaveDotGit = true;
  };
in
stdenv.mkDerivation {
  version = "0.0.0";
  name = "vanilla";
  src = ./.;

  passthru = { inherit hostap; };

  nativeBuildInputs = [
    cmake
    pkg-config
    git

    cacert
  ];
  buildInputs = [
    openssl
    gtk4
    networkmanager
    libsysprof-capture
    pcre2
    util-linux
    libselinux
    libsepol
    libnl
    SDL2
    SDL2_ttf
    SDL2_image
    ffmpeg
    libxml2
    libwebp
    polkit
  ];

  configurePhase = ''
    mkdir build
    cd build
    cmake ..
  '';

  buildPhase = ''
    cmake --build .
  '';

  postPatch = ''
    substituteInPlace pipe/linux/CMakeLists.txt \
        --replace-fail "https://github.com/rolandoislas/drc-hostap.git" "${hostap}" \
        --replace-fail "--branch master" "--branch fetchgit"

    substituteInPlace cmake/FindLibNL.cmake \
    --replace-fail /usr/include/libnl3 ${lib.getDev libnl}/include/libnl3
    substituteInPlace gui/CMakeLists.txt \
    --replace-fail "SDL2::SDL2main" ""
  '';

  installPhase = ''
    mkdir -p $out
    cp -r ./bin $out
    cp -r ./lib $out
    cp -r ./share $out
    mkdir -p $out/include
    cp $src/lib/vanilla.h $out/include/vanilla.h
  '';

  meta = with lib; {
    description = "A software clone of the Wii U gamepad for Linux";
    homepage = "https://github.com/vanilla-wiiu/vanilla";
    license = licenses.gpl2;
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    mainProgram = "vanilla-pi";
  };
}
