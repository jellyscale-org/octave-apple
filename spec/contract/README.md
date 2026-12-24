# The pinned server contract

`contract.json` is the document jellyscale serves for `v1`: OpenAPI 3.1 with its operations, example answers, refusal reasons and next actions. It is byte-for-byte the server's joined document at the commit in `source.json`, not a hand-written copy.

jellyscale keeps the fragments named in `source.json` under `internal/contract/v1/` and joins them at start.

To pin a new commit, run `mise exec node -- node scripts/update-contract.mjs <commit>`; mise installs the Node 24.22.3 pin in `mise.toml`. It fetches the fragments, joins them as jellyscale does, and rewrites `contract.json` and `source.json`. Then bring the contract models in `Packages/Contract` up to date with it, and decode every example answer in their tests.

The sets of reasons, actions, operations and fields are open. Models keep their wire names as strings; treat a value you do not know as the contract says, never as an error.
