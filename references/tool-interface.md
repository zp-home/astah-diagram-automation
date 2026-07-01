# Tool Interface

Project-side Java tools usually live in `asta_tools/`. The bundled fallback tools live in `assets/asta_tools/`. Each tool should be runnable as a Java class with the `.asta` project path as the first argument.

## Standard command

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\run-astah-tool.ps1 -Tool <ToolName> -Project ".\project.asta"
```

If project tools are elsewhere:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\run-astah-tool.ps1 -Tool <ToolName> -Project ".\project.asta" -ToolsDir ".\path\to\asta_tools"
```

## Expected tool roles

- `DumpAstah`: read-only inventory of packages, diagrams, classes, and presentation counts. A minimal version is bundled.
- `DumpDiagram`: read-only layout and presentation inspection for one diagram or project.
- `Create*`: creates generated diagrams or package trees.
- `Update*`: updates existing generated diagrams; should back up before saving.
- `Verify*`: validates generated diagram structure, boundaries, names, and object counts.
- `Inspect*`, `Try*`, `Test*`: exploratory probes; read before reuse and do not treat as production entry points.

## Writer contract

Any tool that changes `.asta` should:

- Open with `accessor.open(projectPath, false, false, true)`.
- Start `TransactionManager.beginTransaction()`.
- End or abort the transaction explicitly.
- Save only after a successful transaction.
- Close the accessor in `finally`.
- Create a timestamped backup before writing.
- Use stable generated diagram names so verifiers can find them.

## Reader contract

Read-only tools should:

- Open with `accessor.open(projectPath, true, false, true)`.
- Avoid transactions.
- Close the accessor in `finally`.
- Print stable identifiers for follow-up edits: package path, diagram name, model type, presentation count.
