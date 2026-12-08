---
description: Audit comments, identifiers, and PSR-4 namespaces for spelling, grammar, naming, and Linux case-sensitivity errors. Read-only.
---

Run this from the project root. This is a reading audit: do not edit source, tests, `composer.json`, or rules. Report findings only; if the developer asks for fixes, do them in a separate change.

Read `00-principles.md` and `10-architecture.md` first. They own the naming rules; this command applies them and adds the spelling, grammar, and PSR-4 checks.

## Ask first

Ask: **"Check every file, or only the files changed in the current branch?"** Wait for the answer. Do not read code before it.

- **Changed** — the branch diff against the base branch, plus staged, unstaged, and untracked files.
- **Every file** — all tracked PHP files under `src/`, `app/`, and `tests/`, plus `composer.json`.

If the answer is ambiguous, ask again; do not choose for the developer.

Use the same base-branch resolution, file selection, and skip list as `check-standards.md`. Keep `.php` and `composer.json`; ignore `.md`. If the selection is empty, say so and stop.

## Read the standards and the reference code

Locate the rules directory in this order:

1. `vendor/fooino/lodestar/rules/`
2. `../lodestar/rules/`
3. `rules/` in the project root when this is the standards repository
4. `.kilo/rules/`

Read `00-principles.md` and `10-architecture.md`. Do not audit from memory.

Then read the reference implementations, when present:

- `vendor/fooino/core/src/` and `vendor/fooino/base/src/`
- otherwise `../core/src/` and `../base/src/`
- otherwise skip them and say so in the report

Core and base are the naming reference, not a second rule set. Their accepted exceptions are **not findings in core/base**: exception-code methods such as `_1001`, private helpers with a leading underscore such as `_trimTrailingZeros`, acronym prefixes such as `UTCToJalali`, and short loop or math internals such as `$i`, `$j`, `$k`, `$v`, `$e`, `$x`, `$y`. In a new package, prefer the descriptive name instead of copying a short internal name.

## Build the PSR-4 map

Read `composer.json` and take every `autoload.psr-4` and `autoload-dev.psr-4` entry. A path may be a string or an array of strings.

For each mapping:

- `"Fooino\\Core\\": "src/"` maps `src/Tasks/GetFooTask.php` to namespace `Fooino\Core\Tasks` and class `GetFooTask`.
- The longest matching prefix wins when two mappings overlap.
- A prefix must end with `\`; a path must exist exactly as written.
- Files listed in `autoload.files` or `autoload-dev.files` are exempt from PSR-4 namespace checks, but their identifiers and comments are still checked.
- Skip `vendor/`, `node_modules/`, `.git/`, `coverage/`, `.phpunit.cache/`, and generated files.

Collect every PHP file under each mapped directory. For each file record the expected namespace, expected class, and the declared `namespace` and class-like symbols. Read the file header and the declaration; use a search only to locate files, not as proof.

## Check

Work in this order so a namespace error does not cascade into name findings.

### 1. PSR-4 namespace and class

For every mapped PHP file:

- The declared `namespace` must equal the expected namespace exactly. A missing namespace, an extra segment, or a different prefix is a finding.
- The class, interface, trait, or enum name must equal the file name without `.php` exactly.
- One file has one class-like declaration. A second class-like declaration in the same file is a finding.
- A classless file under a PSR-4 directory is a finding unless it is an `autoload.files` helper or a framework bootstrap such as `tests/Pest.php`. When it is not clearly either, put it under **Needs review**.
- A class must not be declared in a file that is outside its namespace directory.

### 2. Linux case sensitivity

Linux is case-sensitive; a name that only works on macOS or Windows is a finding.

- The mapping path case must match the real directory: `src/` is not `Src/`.
- Every directory segment under the PSR-4 root must match the namespace segment case: `Tasks/` is not `tasks/`.
- The file name must match the class name case: `GetFooTask.php` is not `getFooTask.php`.
- The extension is lowercase `.php`.
- Two paths that differ only by case are a finding even when both files exist, because autoloading is ambiguous. Check with:

```bash
git ls-files | sort -f | uniq -di
```

Report a case error as a case error, not as a generic namespace or class-name mismatch. Say what the exact name must be.

### 3. Class, interface, trait, and enum names

Apply `00-principles.md` and the package-directory table in `10-architecture.md`.

- PascalCase, no underscores, no leading digit.
- The suffix follows the directory:
  - `src/Tasks/` → `*Task`
  - `src/Actions/` → `*Action`
  - `src/Commands/` → `*Command`
  - `src/Jobs/` → `*Job`
  - `src/Exceptions/` → `*Exception`
  - `src/Providers/` → `*ServiceProvider`
  - `src/Http/Middleware/` → `*Middleware`
  - `src/Http/Requests/` → `*Request`
  - `src/Casts/` → `*Cast`
  - `src/Events/` → `*Event`
  - `src/Interfaces/` → `*able`
  - `src/Concretes/` → `*Handler` or `*Manager`
  - `src/Support/` → a noun, with no role suffix
  - `src/Models/` → a singular noun
- A trait in `src/Concerns/` is a trait name, not a `*Trait` suffix.
- A facade in `src/Facades/`, a contract in `src/Contracts/`, and an enum in `src/Enums/` are domain nouns.
- Enum cases are PascalCase, as in `Tool::All`; class constants are `SCREAMING_SNAKE_CASE`.

Read each name as English words: split camelCase, PascalCase, and snake_case. A misspelled word in a name is a finding, even when the convention is correct. Examples: `getUserNmae` → `getUserName`, `AdressChanged` → `AddressChanged`. Do not flag acronyms (`URL`, `HTTP`, `JSON`, `UUID`, `ULID`, `UTC`, `ID`, `PSR`) or project and domain terms (`Fooino`, `Lodestar`, `Derak`, `Jalali`, `Hijri`, `bcmath`).

### 4. Method, function, and variable names

- Methods and functions are camelCase. A leading underscore is allowed only for the private-helper style already used in core. Exception-code methods (`_1001`) are allowed.
- Methods are verb phrases: `saveInvoice()`, `deletePage()`, `run()`, `handle()`.
- Getters and setters are `getPrecision()` and `setPrecision()`.
- A boolean reads as a question: `isJson()`, `hasTarget()`, `canRun()`, `shouldTrack()`. A validator that returns `bool` may keep its verb, as `validateTimezone()` does in core.
- Variables and properties are camelCase nouns: `$invoice`, `$remainingAttempts`. Do not accept `$user_name`, `$UserName`, or `$USER_NAME`.
- A single-letter variable is a finding outside the accepted `$i`, `$j`, `$k` loop counters and the existing core/base internals listed above.
- Reject type prefixes and Hungarian notation: `strName`, `arrItems`, `intCount`, `boolIsValid`, `objUser`.
- Reject noise words and abbreviations: `$data` when it means nothing, `$info`, `$tmp`, `$val`, `$usr`, `$msg`, `$cfg`, `$req`, `$res`, `$idx`, `$cnt`, `$ptr`, `doSomething()`, `handleData()`. The established core/base uses such as `$data`, `$args`, `$config`, `$req`, and `$value` are not findings when they are the clearest name for the value.
- Two names for one concept, or one name for two concepts, is a finding: use one word per concept.

### 5. Comment spelling and grammar

Check the docblock summary and description, and prose `//` or `/* */` comments. Skip `@param`, `@return`, `@throws`, `@var`, `{@link ...}`, code fences, inline code, URLs, file paths, and commented-out code.

- Spelling: report a likely typo with the correction: `recieve` → `receive`, `seperate` → `separate`, `occured` → `occurred`, `grammer` → `grammar`.
- Grammar: report articles (`a apple` → `an apple`, `an user` → `a user`), repeated words, double spaces between words, a space before punctuation, and common phrase errors (`should of` → `should have`, `alot` → `a lot`, `case and point` → `case in point`).
- Do not rewrite style, tone, or sentence structure. Report only a real typo or grammar error.
- Do not flag proper nouns, project names, technical terms, or an established spelling used consistently across the project. If you are not confident, put it under **Needs review**, not **Violations**.

The phpDoc rule also applies: every method has a one-line description explaining why or what, and it uses the multi-line block form. A missing or empty description is a finding; an inaccurate one is **Needs review**.

## Report

Return the findings grouped by check, in this shape:

```markdown
# Naming audit — <project>

- **Scope:** changed since `<base>` (N files) | every file (N files)
- **Date:** <YYYY-MM-DD>
- **Verdict:** PASS | N violations, M to review

## Violations

| # | File:line | Kind | Problem | Minimal fix |
|---|---|---|---|---|

## Needs review

| # | File:line | Item | Why uncertain |
|---|---|---|---|
```

`Kind` is one of `PSR-4`, `Case`, `Class`, `Interface`, `Trait`, `Enum`, `Method`, `Function`, `Variable`, `Property`, `Constant`, `Comment`, `Grammar`, `phpDoc`.

Then give the verdict:

- `PASS` — no violations.
- `N violations, M to review` — with the counts.

Put every uncertain item under **Needs review** with the reason it is uncertain. Do not edit files. Do not propose a rename of public API as a silent fix: say that it is a breaking change and needs a release decision. Do not flag vendor code, generated `AGENTS.md`, tool adapters, `file-tree.md`, migrations with their timestamp prefix, config keys, database columns, array keys, or test dataset labels.

If the project uses a term that is not in a dictionary but is a real domain word, accept it and note it once; do not repeat it on every occurrence.
