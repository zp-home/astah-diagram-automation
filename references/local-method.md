# Local Astah Drawing Method

## Summary

This workspace draws `.asta` diagrams by running Java programs against the Astah Java API. The programs create or update model elements and diagram presentations inside an Astah project file. This is safer than trying to edit `.asta` bytes directly because the local `.asta` files are Astah serialized or binary project data, not a stable text format.

## Environment

Observed local dependencies:

```powershell
$AstahApiJar = "E:\Program\astah-api.jar"
$AstahProJar = "E:\Program\astah-pro.jar"
$ToolsDir = ".\asta_tools"
```

Compile:

```powershell
javac -encoding UTF-8 -cp "$AstahApiJar;$AstahProJar" .\ToolName.java
```

Run from the workspace root:

```powershell
java -cp "$AstahApiJar;$AstahProJar;.\asta_tools" ToolName ".\path\project.asta"
```

Or use the bundled helper:

```powershell
.\skills\astah-diagram-automation\scripts\run-astah-tool.ps1 -Tool ToolName -Project ".\path\project.asta"
```

## Write Template

Use this structure for new writer tools:

```java
ProjectAccessor accessor = AstahAPI.getAstahAPI().getProjectAccessor();
accessor.open(args[0], false, false, true);
try {
    TransactionManager.beginTransaction();
    try {
        BasicModelEditor modelEditor = ModelEditorFactory.getBasicModelEditor();
        IModel project = accessor.getProject();

        // Create or find packages and diagrams here.

        TransactionManager.endTransaction();
    } catch (Throwable t) {
        TransactionManager.abortTransaction();
        throw t;
    }
    accessor.save();
} finally {
    accessor.close();
}
```

Use read-only open mode for dump or verify tools:

```java
accessor.open(args[0], true, false, true);
```

## Important API Patterns

Class diagram:

```java
ClassDiagramEditor editor = accessor.getDiagramEditorFactory().getClassDiagramEditor();
IClassDiagram diagram = editor.createClassDiagram(owner, "DiagramName");
editor.setDiagram(diagram);
IClass c = modelEditor.createClass(owner, "ClassName");
INodePresentation node = editor.createNodePresentation(c, new Point2D.Double(120, 80));
node.setProperty("fill.color", "#FFFFCC");
node.setProperty("auto_resize", "false");
```

Sequence diagram:

```java
SequenceDiagramEditor editor = accessor.getDiagramEditorFactory().getSequenceDiagramEditor();
ISequenceDiagram diagram = editor.createSequenceDiagram(owner, "SequenceName");
editor.setDiagram(diagram);
IClass base = modelEditor.createClass(owner, "ViewModel");
INodePresentation life = editor.createLifeline("", 200);
((ILifeline) life.getModel()).setBase(base);
life.setProperty("lifeline_length", "900");
editor.createMessage("execute()", sourceLife, life, 180);
editor.createCombinedFragment("", "loop", new Point2D.Double(80, 120), 900, 260);
```

Relationships:

```java
IDependency dependency = modelEditor.createDependency(client, supplier, "uses");
ILinkPresentation link = editor.createLinkPresentation(dependency, clientNode, supplierNode);
link.setProperty("line.color", "#000000");
```

## Local Safety Rules

- Back up the target `.asta` before any writer tool runs.
- Delete and recreate generated diagrams when idempotence matters; do not stack duplicate diagrams.
- Keep generated diagram names stable, so verifier tools can find them.
- Use `UTF-8` compilation. If older files show mojibake, do not propagate mojibake into new tools.
- Prefer `DumpAstah` and `DumpDiagram` after edits to confirm object counts before visual review.
- Treat `Inspect*`, `Try*`, and `Test*` files as experiments. Reuse only after reading and adapting them.

## Sharing With Colleagues

Minimum share set:

- `skills/astah-diagram-automation/`
- Relevant `asta_tools/*.java`
- The `.asta` project file only if it is allowed to be shared.
- Instructions for where their `astah-api.jar` and `astah-pro.jar` are installed.

Colleague install:

```powershell
Copy-Item -Recurse .\astah-diagram-automation "$env:USERPROFILE\.codex\skills\"
```

If their jars are not under `E:\Program`, pass explicit paths:

```powershell
.\scripts\run-astah-tool.ps1 -Tool DumpAstah -Project ".\sample.asta" `
  -AstahApiJar "D:\Astah\astah-api.jar" `
  -AstahProJar "D:\Astah\astah-pro.jar"
```
