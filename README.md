# Lore Server Builder

GitHub Actions runs daily to rebuild [Lore Server](https://github.com/EpicGames/lore) images when the upstream source changes.

## Usage

Run the latest build locally and keep server data in a Docker volume.

```sh
docker run -d --rm --name lore-server --pull=always \
  --platform linux/amd64 \
  -p 127.0.0.1:41337:41337/tcp \
  -p 127.0.0.1:41337:41337/udp \
  -p 127.0.0.1:41339:41339/tcp \
  -v lore-data:/data \
  ghcr.io/jr-dragon/lore-server:latest
```
