#!/usr/bin/env nu

if (sys host).name =~ "Linux" {
  if (which n8n | is-empty) {
    print "n8n is not installed, skipping."
    return
  }
  systemctl --user daemon-reload
  systemctl --user enable --now n8n.service
}
