# codex-status

`codex exec` 実行時に、要求モデルと実際のモデルが一致したかを確認するためのCLIソース。

## Requirements

- `codex`
- `jq`
- `timeout` (GNU coreutils)
- `bash`

## Usage

```bash
./bin/codex-status
```

出力例:

```text
status=OK requested=gpt-5.3-codex actual=gpt-5.3-codex updated=2026-02-16 16:00:00
```

主なオプション:

- `--model <model>`
- `--prompt <text>`
- `--sandbox <mode>`
- `--timeout <seconds>`
- `--json`
- `--debug`
- `--no-ephemeral`

WSLで定期確認する場合:

```bash
watch -n 60 ./bin/codex-status
```

## Test

```bash
./tests/run.sh
```
