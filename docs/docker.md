# Running LocalMCP with Docker

This setup runs the standalone HTTP server (`node src/server.js`) in a minimal
Node 24 container and exposes it on host loopback only.

## Files

- `Dockerfile` — installs production dependencies, keeps `LICENSE` and `NOTICE`,
  runs as the unprivileged `node` user.
- `.dockerignore` — keeps git data, env files, node_modules, desktop/android and
  runtime artifacts out of the build context.
- `compose.yaml` — single service, single bind mount (`<data dir>:/data`),
  loopback-only port publish (`127.0.0.1:30798:30798`), healthcheck.

## Data directory

Prepare a host directory (for example `F:/localmcp`) with this layout:

```
<data dir>/
  .env        # SECRET_KEY=<random hex>, never commit or print it
  home/       # HOME inside the container
  runtime/    # LOCALMCP_RUNTIME_DIR (.mcp-artifacts, .mcp-audit)
  workspace/  # LOCAL_CONTROL_ROOTS (file tools work root)
```

Only `<data dir>` is mounted, at `/data`. Nothing from the host home, SSH, or
credential directories is mounted.

`SECRET_KEY` is read from `/data/.env` via `DOTENV_CONFIG_PATH`; it is not
baked into the image or compose environment. Generate it once, for example:

```powershell
$hex = [Convert]::ToHexString([System.Security.Cryptography.RandomNumberGenerator]::GetBytes(32)).ToLower()
[System.IO.File]::WriteAllText("F:\localmcp\.env", "SECRET_KEY=$hex`n")
```

Do not paste the key into chat, logs, or pull-request text.

## Build and start

```powershell
$env:LOCALMCP_DATA_DIR = "F:/localmcp"
docker compose -f compose.yaml up -d --build
```

Client/connector URL: `http://127.0.0.1:30798/mcp` with the secret key sent as
the `x-secret-key` header (or read from `<data dir>/.env`). The bare health
endpoint `http://127.0.0.1:30798/health` needs no key.

## Security boundary

- Host publish is strictly `127.0.0.1:30798:30798`; no `0.0.0.0`, no bare port.
- `HOST=0.0.0.0` is set only inside the container so Docker can forward the
  published port. `CONNECTION_MODE=tunnel` plus the secret key protects requests
  arriving from the container network; `/health` remains public and key-free.
- `ALLOW_GUI`, `ALLOW_SCREENSHOT`, `ALLOW_OPEN`, `ALLOW_WRITES`, `ALLOW_SHELL`,
  `ALLOW_UNSAFE_SHELL`, `ALLOW_APPLESCRIPT` and `ALLOW_AGENTS` are fixed to `0`.
- `TUNNEL_MODE=local`; no Cloudflare, FRP, or Tailscale tunnel is started.
- The container drops all Linux capabilities and sets `no-new-privileges`.

## Stop and remove

```powershell
docker compose -f compose.yaml down
```

The data directory on the host is left untouched.
