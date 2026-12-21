#!/usr/bin/env nu

# Set default apps via xdg-mime, so xdg-open (and anything else that respects
# XDG mime defaults, e.g. Yazi's builtin "play" opener) resolves consistently
# instead of falling back to mimeinfo.cache's alphabetical registration order.
#
# Mimetypes come from the system mime database rather than the app's declared
# MimeType= list, which lags behind the canonical names files actually resolve
# to (e.g. mpv.desktop misses audio/x-opus+ogg, vlc.desktop misses
# video/matroska).
#
# Idempotent: re-running just re-asserts the same defaults.

def main [] {
  if (which xdg-mime | is-empty) {
    print $"(ansi yellow)xdg-mime not found, skipping default app setup(ansi reset)"
    return
  }

  print $"(ansi green_bold)Setting default applications...(ansi reset)"
  set-default "mpv.desktop" "audio"
  set-default "vlc.desktop" "video"
  video-aliases | each { |mime| set-default "vlc.desktop" $mime }
  set-default "yazi.desktop" "inode/directory"
  set-default "app.zen_browser.zen.desktop" "application/pdf"
  set-default "aerc-mailto.desktop" "x-scheme-handler/mailto"
  set-default "zellij-code-editor.desktop" "text"
  set-default "zellij-code-editor.desktop" "application/sql"
  set-default "zellij-code-editor.desktop" "application/x-ruby"
  set-default "zellij-code-editor.desktop" "application/x-perl"
  set-default "zellij-code-editor.desktop" "application/x-php"
  set-default "zellij-code-editor.desktop" "application/x-shellscript"
  set-default "zellij-code-editor.desktop" "application/x-sh"
  set-default "zellij-code-editor.desktop" "application/toml"
  set-default "zellij-code-editor.desktop" "application/typescript"
  set-default "zellij-code-editor.desktop" "application/javascript"
  set-default "zellij-code-editor.desktop" "application/xml"
  set-default "zellij-code-editor.desktop" "application/x-yaml"
  set-default "zellij-code-editor.desktop" "application/json"
}

# Includes video aliases, which xdg-mime does not resolve to their canonical type.
def video-aliases [] {
  glob "/usr/share/mime/{video,application}/*.xml"
  | each { |path|
      open --raw $path
      | parse -r '<alias type="(?<mime>video/[^"]+)"'
      | get mime
    }
  | flatten
  | uniq
}

# Sets `desktop` as the xdg-mime default for either one exact mimetype or every
# mimetype in a top-level category from the system mime database.
def set-default [desktop: string, category_or_mimetype: string] {
  let data_home = ($env.XDG_DATA_HOME? | default ("~/.local/share" | path expand))
  let data_dirs = ($env.XDG_DATA_DIRS? | default "/usr/local/share:/usr/share" | split row ":" | prepend $data_home)
  if not ($data_dirs | any { |dir| $dir | path join "applications" $desktop | path exists }) {
    print $"  (ansi yellow)($desktop) not found, skipping(ansi reset)"
    return
  }

  let mimetypes = if ($category_or_mimetype | str contains "/") {
    [$category_or_mimetype]
  } else {
    glob $"/usr/share/mime/($category_or_mimetype)/*.xml"
    | path parse
    | get stem
    | each { |type| $"($category_or_mimetype)/($type)" }
  }

  print $"  ($desktop) -> ($mimetypes | length) MIME entries"
  ^xdg-mime default $desktop ...$mimetypes
}