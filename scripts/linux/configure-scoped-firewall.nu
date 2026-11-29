# UFW uses the first matching rule. Keep scoped allows above the deny.
export def main [port: string, protocol: string, sources: list<string>] {
  let endpoint = if $protocol == "any" { $port } else { $"($port)/($protocol)" }
  let protocol_args = if $protocol == "any" { [] } else { ["proto" $protocol] }

  let deny = ["deny" $endpoint]
  let allows = ($sources | each {|source|
    ["allow" "from" $source "to" "any" "port" $port] ++ $protocol_args
  })
  let existing = (^sudo env LC_ALL=C ufw show added | lines | each { str trim })

  # Reinsert existing rules in the correct order.
  for rule in ([$deny] ++ $allows) {
    if $"ufw ($rule | str join ' ')" in $existing {
      ^sudo ufw --force delete ...$rule
    }
  }

  ^sudo ufw prepend ...$deny
  for rule in $allows {
    ^sudo ufw prepend ...$rule
  }

  # Remove an older unrestricted allow for this port.
  if $"ufw allow ($endpoint)" in $existing {
    ^sudo ufw --force delete allow $endpoint
  }
}
