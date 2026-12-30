# Agent Guidelines

- Do not edit `README.md` without explicit approval from the user. Explain why and ask first. Keep it short and focused on getting started. Include only high-value information that readers cannot infer from the code.
- Prefer the tool’s built-in declarative configuration. Write scripts only for behavior the configuration cannot express.
- Put tool-specific ignores in the nearest `.chezmoiignore`. Keep shared paths like `AppData/` in `home/.chezmoiignore`.

## Package changes

When asked to add a package, app, or CLI to these dotfiles, follow the [add-package skill](.agents/skills/add-package/SKILL.md).

## Runtime checks

Assume dependencies are installed. Let tools validate their own inputs. Add a runtime check only to prevent a real problem. Don't regex-check secrets.
