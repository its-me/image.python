# Stable X.Y versions plus "X.Y-rc" pre-releases. Pre-releases are tagged like
# the official image (e.g. "3.16.0a2", "3.16-rc-slim") and never get the
# floating "latest"/variant/major tags, which always track the newest stable.
[to_entries[] | select(.key | test("^[0-9]+\\.[0-9]+(-rc)?$"))] as $versions
| ($versions | map(.key | select(test("^[0-9]+\\.[0-9]+$"))) | sort_by(split(".") | map(tonumber)) | last) as $top
| {include: [
    $versions[]
    | .key as $minor
    | .value.version as $full
    | .value.variants as $variants
    # Debian variants (trixie, slim-trixie, bookworm, ...): no digits, no "windows/".
    | ($variants | map(select(test("^(slim-)?[a-z]+$")))) as $debian
    | ($debian | map(select(startswith("slim-") | not)) | first) as $default
    | (
        [ $debian[] | {
            variant: .,
            libc: "gnu",
            suffixes: (
              if . == $default then ["", "-" + .]
              elif . == "slim-" + $default then ["-slim", "-" + .]
              else ["-" + .] end)
          } ]
        # A single alpine variant built from the floating "-alpine" tag, so it
        # always follows the latest Alpine release, and never tagged with the
        # Alpine version itself.
        + (if any($variants[]; startswith("alpine")) then
            [{variant: "alpine", libc: "musl", suffixes: ["-alpine"]}]
          else [] end)
      )[]
    | . as $v
    | ([$full, $minor] + (if $minor == $top then [$minor | split(".")[0]] else [] end)) as $prefixes
    | (
        [ $prefixes[] as $p | $v.suffixes[] | $p + . ]
        + (if $minor == $top then [ $v.suffixes[] | if . == "" then "latest" else ltrimstr("-") end ] else [] end)
      ) as $tags
    | ($full + "-" + $v.variant) as $source
    # Each image also gets one date-stamped tag on its most specific name
    # (e.g. "3.14.10-slim-trixie-261205", "3.14.10-slim-trixie-uv-261205");
    # $date (YYMMDD) is passed in with --arg, once per run.
    | {
        source: $source,
        version: $full,
        libc: $v.libc,
        tags: ($tags + [$source + "-" + $date] | join(" ")),
        uv_tags: ($tags | map(if . == "latest" then "uv" else . + "-uv" end) + [$source + "-uv-" + $date] | join(" ")),
        ruff_tags: ($tags | map(if . == "latest" then "ruff" else . + "-ruff" end) + [$source + "-ruff-" + $date] | join(" "))
      }
  ]}
