# Fork notes

Base: upstream `neozhu/astrbot-plugin-wechat-native` v0.4.25 at commit `6f4c97358bd62fa0c4922c859efa769ab2cf87f7`.

## Original local modifications in this fork

1. `adapter.py`: automatic @ mention on a segmented group reply only when the incoming message actually addressed the bot (explicit mention or quote). Normal group participation remains plain text.
2. `config.py`, `attachment_store.py`, accompanying specification/deployment docs and tests: attachment paths are confined to the plugin data directory. The legacy configurable absolute-path setting is removed; an existing binding mismatch fails closed rather than silently creating another library.
3. `own_profile.py`: adjusted signature themes, prompt and timeout.
4. `AGENTS.md`: records the attachment path invariants and the existing journal/identity constraints.
5. `tests/test_attachments.py`: tests for the stricter attachment path behavior.

The textual content of unrelated upstream files is retained from v0.4.25. Line endings may differ from a Git checkout.

## Not included

- No real user configuration, account tokens, cookies, chat data, QR codes, contact lists, memories, screenshots, or logs.
- No upstream repository history; this is a source snapshot fork, not a Git network fork.

## Upstream status

The upstream project published an urgent account-suspension warning on 2026-12-27 and currently advises users to stop the plugin and its independent `agent-wechat-native` service pending confirmation. This snapshot is retained for code review and historical context and should not be deployed until upstream clears the risk. See the upstream README and issue #50:

https://github.com/neozhu/astrbot-plugin-wechat-native/issues/50
