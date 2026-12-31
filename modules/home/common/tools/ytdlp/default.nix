{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.ytdlp";
  description = "Configure yt-dlp to save videos and subtitles in the Videos folder.";
  settings = {
    programs.yt-dlp = {
      enable = true;
      extraConfig = ''
        --no-overwrites
        --no-playlist
        --add-metadata
        --format "bestvideo+bestaudio"
        --output '%(track_number,playlist_autonumber)d-%(track,title)s.%(ext)s'
        --no-update
        --paths "~/Videos/"
        --embed-subs
        --embed-metadata
        --embed-chapters
        --embed-thumbnail
        --embed-info-json
        --no-write-auto-subs
      '';
    };
  };
}
