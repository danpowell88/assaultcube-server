#!/bin/sh
# Prepare /ac (config copied once, persistent server key) and run the AssaultCube server.
set -eu
cd /ac
[ -d config ] || cp -r /opt/ac/config config
[ -e config/maprot.cfg.pyrolan ] || { cp /opt/ac/defaults/maprot.cfg config/maprot.cfg; cp /opt/ac/defaults/maprot.cfg config/maprot.cfg.pyrolan; }
mkdir -p logs demos
ln -sfn /opt/ac/packages packages
ln -sfn /opt/ac/bin_unix bin_unix
# Private server key (-Y): generated once, never the insecure default from the example file.
[ -s config/serverkey ] || { od -An -tx1 -N32 /dev/urandom | tr -d ' \n' > config/serverkey; chmod 600 config/serverkey; }
set -- -f"$PORT" -c"$MAXCLIENTS" -n"$NAME" -Y"$(cat config/serverkey)" -rconfig/maprot.cfg -MCRUD -Hlogs/
[ -n "$MOTD" ] && set -- "$@" -o"$MOTD"
[ "$MASTER" = "1" ] && set -- "$@" -m
# EXTRA_ARGS: additional switches, see docs/commandline.html (word-split on purpose)
# stdbuf: the server uses buffered stdio; line-buffer it so docker logs (and log watchers) see lines immediately
exec stdbuf -oL -eL /opt/ac/bin_unix/linux_64_server "$@" $EXTRA_ARGS
