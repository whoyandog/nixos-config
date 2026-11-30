{
  config,
  pkgs,
  ...
}: let
  fake = "${pkgs.zapret}/share/zapret/files/fake";
    discordList = pkgs.writeText "zapret-discord-list" ''
    discord.com
    discordapp.com
    discordapp.net
    discord.gg
    discord.media
    discord.co
    discordstatus.com
    gateway.discord.gg
    cdn.discordapp.com
    media.discordapp.net
    images-ext-1.discordapp.net
    images-ext-2.discordapp.net
    stable.dl2.discordapp.net
    dis.gd
    discordcdn.com
  '';
  googleList = pkgs.writeText "zapret-google-list" ''
    yt3.ggpht.com
    yt4.ggpht.com
    yt3.googleusercontent.com
    googlevideo.com
    jnn-pa.googleapis.com
    wide-youtube.l.google.com
    youtube-nocookie.com
    youtube-ui.l.google.com
    youtube.com
    youtubeembeddedplayer.googleapis.com
    youtubekids.com
    youtubei.googleapis.com
    youtube.googleapis.com
    youtu.be
    yt-video-upload.l.google.com
    ytimg.com
    ytimg.l.google.com
    play.google.com
  '';
  tls13List = pkgs.writeText "zapret-tls13-list" ''
    cache.nixos.org
    channels.nixos.org
    releases.nixos.org
  '';
in {
  imports = [
    ../../../modules/system/network-bypass/zapret.nix
  ];

  local.networking.zapret = {
    enable = true;
    # Стратегии подобраны через blockcheck (без жёсткого TTL, т.к. до ТСПУ 3-4 хопа):
    # - Discord TCP (TLS 1.2 + 1.3): fake,multisplit + fooling=md5sig + split-pos=1,midsld
    # - YouTube TCP (TLS 1.2 + 1.3, web + googlevideo): fake,fakedsplit + fooling=ts,md5sig + split-pos=midsld
    args = [
      # 1. QUIC YouTube и Discord (UDP 443)
      "--filter-udp=443"
      "--hostlist=${googleList}"
      "--hostlist=${discordList}"
      "--dpi-desync=fake"
      "--dpi-desync-repeats=6"
      "--dpi-desync-fake-quic=${fake}/quic_initial_www_google_com.bin"
      "--new"
      # 2. Discord UDP (голос/видео/screen share)
      "--filter-udp=19294-19344,50000-50100"
      "--filter-l7=discord,stun"
      "--dpi-desync=fake"
      "--dpi-desync-repeats=6"
      "--dpi-desync-fake-discord=${../../../modules/files/fake/quic_initial_dbankcloud_ru.bin}"
      "--dpi-desync-fake-stun=${../../../modules/files/fake/quic_initial_dbankcloud_ru.bin}"
      "--new"
      # 3. Discord TCP (Старая рабочая стратегия fake,fakedsplit + ts)
      "--filter-tcp=80,443,2053,2083,2087,2096,8443"
      "--hostlist=${discordList}"
      "--dpi-desync=fake,fakedsplit"
      "--dpi-desync-repeats=6"
      "--dpi-desync-fooling=ts"
      "--dpi-desync-fakedsplit-pattern=0x00"
      "--dpi-desync-fake-tls=${fake}/tls_clienthello_www_google_com.bin"
      "--new"
      # 4. YouTube и Google Video TCP 443 (работает и на локальных GGC, и на внешних серверах)
      "--filter-tcp=443"
      "--hostlist=${googleList}"
      "--dpi-desync=fake,fakedsplit"
      "--dpi-desync-split-pos=midsld"
      "--dpi-desync-fooling=ts"
      "--dpi-desync-fake-tls-mod=rnd,dupsid,rndsni,padencap"
      "--new"
      # 5. NixOS cache и другие TLS 1.3 сервисы
      "--filter-tcp=443"
      "--hostlist=${tls13List}"
      "--dpi-desync=fake"
      "--dpi-desync-fooling=ts"
      "--dpi-desync-fake-tls-mod=rnd,dupsid,rndsni,padencap"
    ];
  };
}
