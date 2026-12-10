# jsonl-sh-tools

Small shell wrappers for counting and slicing JSONL streams. Built for webhook payload dumps where a full JSON parser is overkill.

## Quick start

```sh
git clone https://github.com/zv57beb/jsonl-sh-tools.git
cd jsonl-sh-tools
chmod +x bin/jsonl-count bin/jsonl-head
printf '%s\n' '{"id":"evt_1","type":"invoice.paid"}' | bin/jsonl-count
```

## Commands

| Command | Purpose |
| --- | --- |
| `bin/jsonl-count [options] [file|-]` | Count records, physical lines, or key hits. |
| `bin/jsonl-head [options] [file|-]` | Emit the first records after an optional skip. |

Both commands read one file or stdin. Use `-` for stdin explicitly.

## jsonl-count flags

| Flag | Default | Meaning |
| --- | --- | --- |
| `-t` | off | Count physical lines, including blank lines. |
| `-k KEY` | off | Count lines containing `"KEY":`. |
| `-h` | off | Print usage. |

## jsonl-head flags

| Flag | Default | Meaning |
| --- | --- | --- |
| `-n N` | 5 | Records to print. |
| `-s N` | 0 | Records to skip before printing. |
| `-h` | off | Print usage. |

Records are non-empty lines. Blank lines are ignored by default.

## Sample input

```jsonl
{"id":"evt_101","type":"invoice.paid","amount":4200}
{"id":"evt_102","type":"invoice.failed","amount":0}
{"id":"evt_103","type":"charge.succeeded","amount":1800}
```

## Sample output

```console
$ bin/jsonl-count -k type webhooks.jsonl
3
$ bin/jsonl-head -s 1 -n 1 webhooks.jsonl
{"id":"evt_102","type":"invoice.failed","amount":0}
```

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Success. |
| `2` | Usage error, invalid number, or missing file. |

## Tests

```sh
./tests/run-tests.sh
```

No dependencies beyond bash and coreutils. The scripts do not parse full JSON; they operate on line records and key patterns.
