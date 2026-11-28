#!/usr/bin/env nu

if (sys host).name =~ "Linux" {
  if (which dagu | is-empty) {
    print "dagu is not installed, skipping."
    return
  }
  systemctl --user daemon-reload
  systemctl --user enable --now dagu.service
}
