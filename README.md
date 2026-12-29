# Lore Server Builder

每天台灣時間 04:17 檢查 [EpicGames/lore](https://github.com/EpicGames/lore)，從原始碼建置 `linux/amd64` 的 Lore Server，發佈至 GitHub Container Registry。

| Image | 原始碼 |
| --- | --- |
| `ghcr.io/jr-dragon/lore-server:latest` | 上游 `main`，可能包含未發行的變更 |
| `ghcr.io/jr-dragon/lore-server:v0.16.1` | 上游同名 Git tag，其他版本依此類推 |

## 自動更新

[Publish Lore Server](../../actions/workflows/publish.yml) 也可從 Actions 手動執行。請在預設分支執行。

- 上游 `main` 有新 commit 時，機器人會將 `lore` submodule 的新指標提交到預設分支。分支規則須允許 GitHub Actions 推送這項更新。
- 即使 `main` 沒變，每次仍會檢查所有版本標籤（例如 `v1.2.3`、`1.2.3-rc.1`）。映像標籤保留原名，僅將 Docker 不接受的 `+` 換成 `_`。
- 首次執行會補建歷史版本。後續比對 GHCR 的 `org.opencontainers.image.revision`，只建置缺少或來源 commit 已改變的映像。失敗的版本會在下次執行時重試。
- 每個映像使用該 commit 的 `lore-server/Dockerfile`，通過 `loreserver --help` 測試後才推送。發佈使用內建的 `GITHUB_TOKEN`，不需要額外設定 secret。

## 本機使用

```sh
docker pull --platform linux/amd64 ghcr.io/jr-dragon/lore-server:latest
```

若套件為 private，請先用有 `read:packages` 權限的 GitHub 帳號登入 `ghcr.io`。從原始碼自行建置可執行以下指令。

```sh
git clone --recurse-submodules https://github.com/jr-dragon/lore-server-builder.git
cd lore-server-builder
docker buildx build --load --platform linux/amd64 -f lore/lore-server/Dockerfile -t lore-server:local lore
```

伺服器設定與資料儲存方式請參考[上游 Docker 說明](https://github.com/EpicGames/lore/blob/main/lore-server/DOCKER.md)。
