---
name: astah-diagram-automation
description: Create, update, inspect, and verify Astah `.asta` UML diagrams using local Java programs and the Astah Java API. Use when Codex needs to automate Astah/Asta diagram drawing, generate class diagrams, component or SoftBlock diagrams, sequence diagrams, robustness diagrams, PlantUML-to-Astah style conversions, or safely modify `.asta` project files instead of editing Astah binary or EntityStore data directly.
---

# Astah Diagram Automation

## Core Method

Use Java programs with Astah's Java API to open a `.asta` project, start a transaction, create or delete model elements and diagram presentations, save the project, and run verifier programs. Do not edit `.asta` files as XML, JSON, or text; local files are Astah binary or serialized project data.

Local pattern found in this workspace:

- Java sources live in `asta_tools/`.
- Astah API jars are expected at `E:\Program\astah-api.jar` and `E:\Program\astah-pro.jar`.
- Compile with `javac -encoding UTF-8 -cp "E:\Program\astah-api.jar;E:\Program\astah-pro.jar" ToolName.java`.
- Run with `java -cp "E:\Program\astah-api.jar;E:\Program\astah-pro.jar;asta_tools" ToolName project.asta`.

Use `references/local-method.md` when implementing or explaining the local method in detail.

## Workflow

1. Locate target files:
   - Find `.asta` files with `Get-ChildItem -Recurse -Filter *.asta -File`.
   - Find reusable tools with `rg -n "Usage:|createClassDiagram|createSequenceDiagram|accessor.open|accessor.save" asta_tools -g "*.java"`.

2. Inspect before modifying:
   - Use `DumpAstah <project.asta>` to print packages, diagrams, classes, and presentation counts.
   - Use verifier tools such as `VerifyUpdatedSequences` or `VerifySequenceBoundaries` after sequence changes.

3. Back up before write operations:
   - Prefer tools that already call a `backup(Path file)` method.
   - If adding a new writer, copy the `.asta` beside itself with a timestamp before writable open.

4. Write diagrams inside a transaction:
   - Open writable with `accessor.open(projectPath, false, false, true)`.
   - Call `TransactionManager.beginTransaction()`.
   - Create packages, classes, components, lifelines, messages, and presentations.
   - On success call `TransactionManager.endTransaction()` then `accessor.save()`.
   - On failure call `TransactionManager.abortTransaction()` and rethrow.
   - Always call `accessor.close()` in `finally`.

5. Verify:
   - Re-run `DumpAstah`.
   - Run any domain-specific verifier.
   - Open the `.asta` in Astah if visual inspection is required.

## Common Operations

Use the helper script when available:

```powershell
.\skills\astah-diagram-automation\scripts\run-astah-tool.ps1 `
  -Tool DumpAstah `
  -Project ".\project.asta"
```

Create or update a class diagram:

- Use `ClassDiagramEditor.createClassDiagram(owner, name)`.
- Create model classes with `BasicModelEditor.createClass(owner, name)`.
- Place nodes with `ClassDiagramEditor.createNodePresentation(model, point)` or the parent overload.
- Create relationships with `BasicModelEditor.createDependency(...)`, then `createLinkPresentation(...)`.

Create or update a sequence diagram:

- Use `SequenceDiagramEditor.createSequenceDiagram(owner, name)`.
- Create base classes for lifelines, then `createLifeline("", x)` and set `((ILifeline)p.getModel()).setBase(baseClass)`.
- Set lifeline length with `p.setProperty("lifeline_length", "900")`.
- Create messages with `createMessage(label, source, target, y)`.
- Create native loop or opt frames with `createCombinedFragment("", "loop" or "opt", point, width, height)`.

Create component or SoftBlock diagrams:

- Prefer public Astah API where it works.
- In this local workspace, `CreateNavigationMdDiagrams.java` uses Astah internal command reflection to create true component diagrams because public API coverage is limited for that Astah version. Read that file before modifying component diagram behavior.

## Existing Local Tool Roles

- `DumpAstah.java`: read-only package, diagram, and class inventory.
- `DumpDiagram.java`: inspect diagram presentations and layout.
- `CreateDishAnalysisDiagram.java`: creates a class diagram for analysis classes.
- `CreateDishSequenceAndRobustness.java`: creates sequence and robustness diagrams.
- `CreateNavigationMdDiagrams.java`: creates navigation MD package tree, SoftBlock or component-like diagrams, sequences, and comments.
- `UpdateClassDiagramsOnly.java`: safely backs up then updates class diagrams only.
- `UpdateSequenceDiagramsOnly.java`: safely backs up then updates sequence diagrams only.
- `VerifyUpdatedSequences.java`: validates generated sequence diagrams.
- `Inspect*.java` and `Test*.java`: exploratory API probes; use as references, not production tools.

## Sharing

To share this skill with a colleague:

1. Send the whole `skills/astah-diagram-automation` folder or its ZIP file.
2. Ask them to place it under their Codex skills directory, usually `%USERPROFILE%\.codex\skills\astah-diagram-automation`.
3. Also share or recreate the project-side `asta_tools/` Java sources they need.
4. Confirm their Astah jars exist, then update script arguments if their jar paths differ.

For a portable ZIP, package only the skill folder. Do not include private `.asta` project files unless they are meant to be shared.
