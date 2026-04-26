# project-template

Empty starter scaffold — clone & customize for new projects. **Not a working project**, no runtime code.

## What this repo IS

- LICENSE (MIT) + README skeleton + `.gitignore` + `.env.example`（占位）
- `scripts/publish-check.sh` —— 7 项发布前检查（LICENSE / README / .gitignore / .env.example / git history secret scan / package.json 字段 / git remote）
- `scripts/setup-hooks.sh` —— 通过 `package.json` 的 `postinstall` 自动跑，把 `.githooks/` 接入 `core.hooksPath`
- `.githooks/pre-push` —— push 前调 `publish-check.sh`，fail 则阻止 push（绕过：`git push --no-verify`）

## What this repo is NOT

- **Not a runtime**：`package.json` 没有 deps，没有业务代码
- 不要在这里加产品功能 —— fork 出去再做

## Working in this repo

- 改 `scripts/publish-check.sh` 会影响**所有 fork** 的 pre-push 行为。新增 fail 项前先在至少一个下游真项目验证，不要直接收紧规则
- README 是 fill-in-the-blank 模板（`PROJECT_NAME` 占位符），保持泛用
- `.env.example` 的 `PORT` / `API_KEY` 是示意，fork 后整体替换

## Forking checklist

把这个 template 用到新项目时：

1. README 里 `PROJECT_NAME` 全替换
2. `package.json` 改 name + 加真 deps/scripts（保留 `postinstall` 那行）
3. `.env.example` 替换成项目真变量
4. **替换这个 CLAUDE.md** —— 元模板版本不适用于派生项目，要写派生项目的 invariants
5. `npm install` 跑一次 → 看到 `✓ Git hooks installed (.githooks/)` 才算成功
