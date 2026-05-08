# Islands Dark

Dark color theme for VS Code, inspired by JetBrains' Islands Dark scheme. Tuned for accurate Go semantic highlighting.

## Features

- Distinct colors for **type declaration vs reference** (white vs teal)
- Distinct colors for **function declaration vs call** (blue vs tan)
- Bracket-pair-colorization-friendly palette (disable VS Code's built-in for the closest match)
- Full Go / TypeScript / Rust / Python / Markdown / YAML / JSON coverage

## Recommended companion settings

For the closest match to GoLand's behavior, add to your `settings.json`:

```json
{
  "workbench.colorTheme": "Islands Dark",
  "editor.bracketPairColorization.enabled": false,
  "gopls": {
    "ui.semanticTokens": true
  }
}
```

`gopls.ui.semanticTokens` is required for the function/type declaration vs reference distinction in Go.

## Disclaimer

Unofficial color port inspired by JetBrains' Islands Dark scheme. **Not affiliated with, endorsed by, or sponsored by JetBrains s.r.o.** All product names, logos, and brands are property of their respective owners.

Color values are derived from the open-source [intellij-community](https://github.com/JetBrains/intellij-community) project (Apache License 2.0). See `NOTICE` for attribution.

## License

MIT — see `LICENSE`.
