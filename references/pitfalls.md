# Pitfalls

- `.asta` is not a reliable text format. Do not edit it as XML, JSON, or plain text.
- Public Astah API coverage differs by Astah version. Component and SoftBlock diagrams may require version-specific workarounds.
- Always compile with `-encoding UTF-8`; do not copy mojibake from older files into new code.
- Put write operations inside an Astah transaction. Save only after the transaction succeeds.
- Back up before every writer run. A broken `.asta` may still open partially and hide damage until later.
- Delete or reuse generated diagrams by stable name. Re-running generators without cleanup can stack duplicate diagrams.
- For sequence diagrams, set lifeline base classes and explicit lifeline length; otherwise messages and frames can render badly.
- Verify by object counts first, then inspect visually in Astah when layout matters.
- Treat `Inspect*`, `Try*`, and `Test*` Java files as experiments, not final automation.
- Do not commit private `.asta` project files or licensed Astah jars unless your team is allowed to share them.
