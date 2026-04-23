---
name: 1password
description: 1Password CLI (op) を、secret の値を直接閲覧できない restricted wrapper 経由でのみ操作するスキル。vault のメタデータ、item の名前一覧、`op run` によるコマンド実行だけが許される。1Password の vault や item を扱う作業では必ずこのスキルを参照する。
---

# op-safe

1Password CLI (`op`) を直接呼ばず、allowlist 済みの wrapper `op-safe.sh` だけを経由させる。

wrapper のパス（プロジェクトルートからの相対）: `.claude/skills/1password/op-safe.sh`

---

## 使えるコマンド（これ以外は exit 1）

| 目的 | コマンド |
|---|---|
| vault 一覧・詳細・権限管理 | `op-safe vault <sub> [flags]` |
| item の **名前/ID 一覧のみ** | `op-safe item list [flags]` |
| secret を環境変数に注入してコマンド実行 | `op-safe run [flags] -- <cmd>` |

### 例

```bash
.claude/skills/1password/op-safe.sh vault list
.claude/skills/1password/op-safe.sh vault get Production
.claude/skills/1password/op-safe.sh item list --vault Production
.claude/skills/1password/op-safe.sh item list --categories Login --vault Staging --format=json
.claude/skills/1password/op-safe.sh run -- npm start
```

`op run` で secret を注入する場合、子プロセスが参照する環境変数に `op://<vault>/<item>/<field>` 形式の secret reference をセットしておく（`.env` ファイル経由でも可）。

---

## やってはいけないこと

- 素の `op` を直接呼ばない。wrapper を経由する。
- `op-safe item list` 以外で item を触らない（`item get` / `item edit` / `item template ...` などは wrapper が拒否する）。
- `op read op://...` や `op inject` を呼ばない（wrapper が拒否する。これらは secret 値を直接出力する経路）。
- `op run` の子コマンドで secret 値を意図せず標準出力に漏らさない（例: `op-safe run -- printenv`, `op-safe run -- env`, `op-safe run -- sh -c 'echo $FOO'`）。子プロセスに渡るのは仕様通りだが、**値を自分の会話コンテキストに取り込む形での出力は避ける**。`op run` は出力中の secret をデフォルトで自動マスクするが、`--no-masking` を付けない / 付けさせない。
- wrapper で弾かれたコマンドを迂回しようとしない（`sh -c`, alias, `command op`, `/opt/homebrew/bin/op` 直叩きなど）。弾かれた時は「なぜ弾かれたか」をユーザーに伝えて指示を仰ぐ。

---

## wrapper が塞いでいる抜け道（参考）

- `read op://...` — 単発で secret 値を出力する最短経路
- `inject` — テンプレートに secret 値を埋め込んで出力
- `item get / edit / delete / create / template / share / move` — `item get --fields` などで値が出る
- `document get` — ドキュメント本文の取得
- `service-account create` — 新規サービストークン発行（後から値を取れるようになる）
- `connect`, `events-api` — Connect トークン / 監査イベントから値が漏れる経路
- `account`, `user`, `group`, `whoami`, `signin`, `signout`, `plugin`, `completion`, `update` — secret は出ないが allowlist 外として一律ブロック
- グローバル `--debug` — HTTP レスポンスのダンプに値が載る可能性

wrapper 実装: `.claude/skills/1password/op-safe.sh`
