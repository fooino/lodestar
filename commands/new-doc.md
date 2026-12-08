---
description: Ask what to document, let the developer choose the docs/markdown target, then write the reference page.
---

Run from the package root — the directory that contains `composer.json`. This command writes documentation only. Do not change source, tests, rules, `AGENTS.md`, tool adapters, `file-tree.md`, or `CHANGELOG.md`.

The documentation path is always:

```text
<package root>/docs/markdown/
```

It is flat. Never create a subdirectory under it. Create `docs/markdown/` when the package does not have it yet.

## Ask what to document

Ask exactly one question, then wait:

**"What functionality or class should I document?"**

Do not read code before the answer. The answer may name a helper, facade, trait, interface, enum, task, action, job, command, middleware, model, exception, configuration value, or a feature that spans several classes.

If the answer is ambiguous — several matching helpers, a class name that exists in more than one package, or a feature with no obvious owner — ask a short clarification and wait. Do not guess which one the developer means.

If the named thing does not exist, say so and stop.

## Understand it

Only after the answer, read the code and its tests:

```bash
grep -RInE "function <name>|class <Name>|trait <Name>|interface <Name>|enum <Name>" src tests 2>/dev/null
grep -RInE "<Name>|<name>\(" src tests config database docs/markdown README.md 2>/dev/null
```

Read the declaration, every public method, and the test file. If there is no test file, say so and document the behavior from the code; do not invent an expected output. Record:

- the purpose — what problem it solves, in one or two sentences;
- the public API — method signatures, parameters, return types;
- behavior — defaults, side effects, lifecycle, caching, database or queue access;
- failures — the exception class, code, and condition;
- configuration — keys, constants, defaults, and their effect;
- related pages — existing docs that already describe the same area.

Do not document private methods unless they explain a public behavior. Do not invent behavior: if the code and tests disagree or the tests do not settle an edge case, ask a targeted question about that behavior and wait.

## Guess where it belongs

Use the reference docs in `docs/markdown/` as the convention. Match their type:

| What you are documenting | Default target |
|---|---|
| Global helper in `src/helpers.php` | `HELPERS.md` — append a `## <helperName>` section |
| Helper that only delegates to a facade | `<DOMAIN>_FACADE.md` — document it beside the facade |
| Facade | `<DOMAIN>_FACADE.md` — `JSON_FACADE.md`, `DATE_FACADE.md`, `MATH_FACADE.md` |
| Trait | `<TRAIT_NAME>.md` — `NORMALIZES_INPUTS.md`, `MODELABLE.md`, `LOGGABLE.md`, `API_RESOURCEABLE.md` |
| Support class | `<CLASS_NAME>.md` — `TOKEN_GENERATOR.md`, `SANITIZER.md`, `SINGLETONABLE_TASK.md` |
| Task, action, job, command, middleware, model, cast, enum, provider, contract, interface | `<CLASS_NAME>.md`, unless it belongs to a documented subsystem |
| Exception class | `EXCEPTIONS.md` — append to the code-range reference; use `FOOINO_EXCEPTION.md` for the base fluent behavior |
| Configuration keys or constants | `CONFIGURATION.md` |
| A feature that spans several classes | a new file named after the feature, for example `REQUEST_TRACKING.md` |
| Already documented | update the existing section; do not create a duplicate |

Turn a class or feature name into a file name by splitting PascalCase into words, uppercasing them, and joining with `_`:

```text
TokenGenerator      → TOKEN_GENERATOR.md
RequestTracking     → REQUEST_TRACKING.md
FooinoException     → FOOINO_EXCEPTION.md
```

If a file already exists whose name matches case-insensitively, use the existing file and its exact casing. Never create a second page for the same topic.

The helper default follows the existing `HELPERS.md` convention: a standalone helper goes there. If the helper is a thin wrapper around a facade method, offer the facade page as the alternative, because the existing docs document facade-backed helpers beside their facade.

## Ask where to put it

Present at most five options, recommended first, each with a one-line reason. Use the question/choice UI when the agent has one; otherwise send a numbered list and wait. The paths are relative to `<package root>/docs/markdown/`. Always include a custom filename option. The example below is illustrative; replace its files with the real candidates for the answer:

```text
Where should I document it? Every path is under <package root>/docs/markdown/.

1. HELPERS.md — append a `## <name>` section next to the related helpers. (Recommended)
2. MATH_FACADE.md — document it beside the Math facade because it delegates to it.
3. REQUEST_TRACKING.md — create a new page for this feature.
4. Something else — reply with the filename only, for example HELPERS.md.
```

The developer may reply with:

- an option number;
- an existing filename, which means append to it;
- a new filename, which means create it.

Accept all three. Do not ask a third placement question. After the answer, state the chosen target in one line and write the documentation.

If the reply is a path such as `docs/markdown/HELPERS.md`, keep the basename. If it points outside `docs/markdown/` or into a subdirectory, refuse, explain that the path is flat, and ask again for the filename.

Normalize a chosen filename to `SCREAMING_SNAKE.md`, adding `.md` when it is omitted:

```text
helpers.md        → HELPERS.md
request-tracking  → REQUEST_TRACKING.md
MathFacade        → MATH_FACADE.md
```

## Write

### Existing file

Read the whole target file first. Match its heading level, separators, code-block style, and section order. Insert the new section next to the most related content; if nothing is related, append it at the end. Do not rewrite unrelated sections.

- `HELPERS.md` uses `## <helperName>`, a one-line description, then one or more `php` examples. Add the helper to the intro list only when the file groups helpers there.
- Facade pages use `##` sections and `###` methods, and include the Architecture chain when the page is facade documentation.
- Trait and class pages use `## Usage`, `## Methods` or `## API`, and `## Behavior` when the lifecycle matters.
- `EXCEPTIONS.md` uses the code-range tables; match the existing columns and add the usage note under the class it belongs to.
- `CONFIGURATION.md` uses tables for requirements, keys, and constants.
- `MODELABLE.md`, `LOGGABLE.md`, and the other trait pages are the style reference for short class pages.

### New file

Use the same shape as the existing pages:

```markdown
# <Title>

<One or two sentences: what it does and why.>

## Requirements

...

## Usage

...

## Architecture

...

## Methods

...

## Behavior

...

## Exception Reference

...

## Configuration

...
```

Include only the sections that apply. The title is the class name without its namespace for a class, and the feature name for a feature.

### Content rules

- Document the public surface, not the implementation.
- Give every public method its signature and one runnable example; show the expected output in a comment.
- Use named arguments in examples, matching the rules.
- For a facade, show the interface → handler → manager → facade chain.
- For an exception page, list the code, method, message key, level, HTTP status, and condition, and link to `EXCEPTIONS.md`; when you are appending to `EXCEPTIONS.md` itself, follow its existing table instead of linking to it.
- For configuration, list the key, the default, who sets it, and what it changes.
- Use tables for options, formats, behaviors, and error codes.
- Link related pages with relative links such as `[Math](./MATH_FACADE.md)` or `[Helpers](./HELPERS.md)`.
- Link instead of repeating content that another page already owns.
- Match the existing terminology and casing: `Fooino`, `fooino/core`, `Mathable`, `run()`, `handle()`.
- Keep examples free of secrets, tokens, passwords, and real personal data.
- Do not leave `TODO`, placeholders, or "coming soon".

### Link it from the README

A new page must be discoverable. Open the package `README.md` and read `## 📝 Documentation`.

- If the file is not listed, add the next numbered entry in the existing style:

```markdown
N. [<Title>](./docs/markdown/<FILE>.md)
```

- Keep the README's blank-line and numbering style. Do not renumber existing entries.
- If the README already links the file, leave the link as it is. If the link casing does not match the real filename, fix the link to the exact name.
- If the README has no Documentation section, add one before the change-log section with the same heading style as the other sections.
- An append to an existing file needs no README change.

## Verify

Read the page back and check:

- it is at `<package root>/docs/markdown/<FILE>.md`, with no subdirectory;
- every code fence is closed and every example uses named arguments;
- every class, method, helper, config key, and exception code mentioned exists in `src/`, `config/`, `database/`, or `tests/`;
- every relative markdown link resolves;
- the README link exists for a new page;
- `git diff --stat` shows only the documentation file and, for a new page, `README.md`;
- `git diff --check` passes.

Test the links:

```bash
grep -oE '\]\(\./[A-Z0-9_]+\.md\)' docs/markdown/<FILE>.md \
  | sed 's/](\.\///; s/)$//' \
  | while read -r linked; do test -f "docs/markdown/$linked" || echo "broken: $linked"; done
```

No source code changed, so the test suite is not required. Run it only if you changed code.

## Report

Return:

```text
Documented <symbol> in docs/markdown/<FILE>.md (<new page> | <section>).
README: <linked | already linked | not needed>.
Checked: <source methods, tests, links>.
Kept out: <private methods or behavior that could not be confirmed, with the reason>.
```

## Guardrails

- Never create or edit a documentation page outside `<package root>/docs/markdown/`; the only exception is the numbered Documentation link in the package `README.md`.
- Never create a subdirectory under `docs/markdown/`.
- Never use a filename that is not `SCREAMING_SNAKE.md`.
- If two files in `docs/markdown/` differ only by case, stop and report the collision; do not choose one silently.
- Never create a duplicate page for a topic that already has one; update the existing page.
- Never edit source code to make the documentation simpler.
- Never document a private method as public API.
- Never invent an exception code, config default, return type, or behavior. If it is not in the code or tests, ask.
- Never hand-edit generated files: `AGENTS.md`, tool adapters, and `file-tree.md`.
- Leave `CHANGELOG.md` alone unless the developer asks for a release entry.
