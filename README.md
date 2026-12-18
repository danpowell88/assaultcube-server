# assaultcube-server

AssaultCube **1.3.0.2** dedicated server image, built on GitHub Actions from the
[official release tarball](https://github.com/assaultcube/AC/releases/tag/v1.3.0.2)
(only the 64-bit server binary, the `config/` defaults and `packages/maps` are kept).

Image: `ghcr.io/danpowell88/assaultcube-server:latest` (rebuilt on push and weekly for Debian updates).

## Run

```sh
docker run -d --name assaultcube \
  -p 28763:28763/udp -p 28764:28764/udp \
  -v /path/to/ac:/ac \
  -e NAME="My AssaultCube" -e MOTD="Welcome" \
  ghcr.io/danpowell88/assaultcube-server:latest
```

Runs as a non-root user and works with `--read-only --cap-drop=ALL` (only `/ac` must be writable).
If you run it as another UID (e.g. `--user 99:100`), make sure `/ac` is writable by that UID.

| Variable | Default | Meaning |
|---|---|---|
| `PORT` | 28763 | game port (UDP); the info/query port is PORT+1 |
| `NAME` | AssaultCube | server description in the server list (`-n`) |
| `MOTD` | (empty) | message of the day (`-o`, `\n` for new lines) |
| `MAXCLIENTS` | 16 | max players (1-16) |
| `MASTER` | 1 | 1 = register on the public master server (`-m`), 0 = LAN only |
| `EXTRA_ARGS` | | more switches, see `docs/commandline.html` in the image |

## /ac volume

- `config/` - copied from the release on first start; edit freely. `config/maprot.cfg` is replaced by
  this repo's rotation on first start only (it suggests **CTF, TDM and TOSOK**; other modes stay voteable).
- `config/serverkey` - private server key (`-Y`), generated on first start. Keep it; the master server
  ties your server's identity to it.
- `config/serverpwd.cfg` - admin passwords (one per line).
- `logs/`, `demos/`.

Map uploads by players are disabled (`-MCRUD`: admin only).

AssaultCube is open source (zlib-style licence for the code; the content has its own free licences,
see the release). This repo only contains the build files.
