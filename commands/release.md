---
description: Prepare a Fooino package release with the correct version, changelog, docs, and downstream checks.
---

Read `00-principles.md` and `10-architecture.md` first.

## Versioning

Read the current version from the topmost released heading in `CHANGELOG.md`; fall back to `composer.json` if the changelog has none.

- Semantic versioning: `MAJOR.MINOR.PATCH`.
- Breaking: removed or renamed public method, changed signature or default, changed return type, removed error code, renamed config key, changed schema, or any change to a domain contract in `fooino/base`.
- Additive changes are minor; fixes are patch.
- Changing or removing a contract is breaking for every implementer and consumer; bump `fooino/base` major.

### Pre-1.0 packages (`0.y.z`)

A `0.y.z` version means the package is unstable; its public API may change. Never promote a `0.y.z` package to `1.0.0` on your own.

- Breaking change: bump MINOR (`0.y.z` → `0.y+1.0`).
- Additive change: bump MINOR.
- Fix: bump PATCH.

Promoting to `1.0.0` is a stability decision that only the developer makes. Treat it as approved only when the developer states it in the request or records it in `CHANGELOG.md` (a `1.0.0` entry or an explicit stable-release note). Without that, keep the release in `0.y.z` and ask before promoting.

## Changelog

Update `CHANGELOG.md` for every user-visible change:

```markdown
## <version> - <YYYY-MM-DD>

- Added ...
- Changed ...
- Fixed ...
```

Group under Added, Changed, Deprecated, Removed, Fixed, Security. Describe behavior, not the commit.

## Cross-package

When `core` changes:

1. Bump and tag core.
2. Update the `fooino/base` constraint and run its suite.
3. Note the downstream requirement in the core changelog.

When a `base` contract changes:

1. Bump base major and tag it.
2. Release the implementing package against the new contract.
3. Update every consuming package and its tests.
4. Update the application bindings if the contract moved.

When a domain package changes, bump only that package. If it needs a capability from another domain, add the contract to `base` first.

## Checklist

```bash
./vendor/bin/pint --test
./vendor/bin/pest --coverage --min=90
./vendor/bin/pest --type-coverage --min=90
```

Then update the changelog, tag, push, verify Packagist, and announce breaking changes.
