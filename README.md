# Astah Diagram Automation Skill

用于让 Codex 通过 Java + Astah API 自动创建、更新、检查 `.asta` UML 图。

## 能做什么

- 自动生成/更新 Astah 类图、顺序图、SoftBlock/组件图、健壮性图
- 用 `DumpAstah`、验证脚本检查 `.asta` 项目结构
- 避免直接编辑 `.asta` 二进制/序列化文件导致工程损坏

## 安装

把本目录复制到 Codex skills 目录：

```powershell
Copy-Item -Recurse .\astah-diagram-automation "$env:USERPROFILE\.codex\skills\"
```

## 使用前提

- 已安装 Java/JDK
- 已安装 Astah，并能找到：
  - `astah-api.jar`
  - `astah-pro.jar`
- 项目侧有实际绘图工具源码，例如 `asta_tools/*.java`

默认 jar 路径：

```text
E:\Program\astah-api.jar
E:\Program\astah-pro.jar
```

## 示例

```powershell
.\scripts\run-astah-tool.ps1 -Tool DumpAstah -Project ".\project.asta"
```

如果 jar 路径不同：

```powershell
.\scripts\run-astah-tool.ps1 -Tool DumpAstah -Project ".\project.asta" `
  -AstahApiJar "D:\Astah\astah-api.jar" `
  -AstahProJar "D:\Astah\astah-pro.jar"
```

## 文件

- `SKILL.md`：Codex skill 主说明
- `references/local-method.md`：本地 Astah 绘图方法
- `scripts/run-astah-tool.ps1`：编译并运行 Java 工具的包装脚本
