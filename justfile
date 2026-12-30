switch:
    nh --quiet os switch . --bypass-root-check --no-rom --no-build-output

lock $host:
    ssh -- "$host" 'loginctl lock-session (loginctl show-seat seat0 -p ActiveSession --value)'

cosmic:
    cosmic-ctl backup -x config /tmp/cosmic-backup.json
    jq -S '.operations |= (map(select(.component != "dev.edfloreshz.Calculator")) | sort_by(.component, .version))' /tmp/cosmic-backup.json > cosmic/$(hostname).json

update:
    nix flake update
    just switch
    -git commit -m 'flake.lock' -- flake.lock && git push
