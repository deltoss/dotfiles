#!/usr/bin/env nu

print $"(ansi green)Configuring podman...(ansi reset)"

podman machine init
podman machine start
