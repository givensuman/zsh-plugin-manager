# zsh-plugin-manager

## Installation

```zsh
git clone https://github.com/givensuman/zsh-plugin-manager ${ZPLUGINDIR:-${ZDOTDIR:-$HOME/.config/zsh}/plugins}/zsh-plugin-manager
```

Add this to your `~/.zshrc`:

```zsh
source "${ZPLUGINDIR:-${ZDOTDIR:-$HOME/.config/zsh}/plugins}/zsh-plugin-manager/zsh-plugin-manager.zsh"
plugin source
```

## Usage

| Command | Description |
| --- | --- |
| `plugin install <name>...` | Install plugins with Git. A name is a GitHub `user/repo`, an HTTPS URL, or a `git@` URL |
| `plugin remove <name>...` | Remove plugins. A name is the plugin name, the `user/repo` it was installed from, or `repo/subpath` |
| `plugin update [name...]` | Update the named plugins, or all of them |
| `plugin list [regex]` | List installed plugins |
| `plugin source [name...]` | Source the named plugins, or all of them |
| `plugin help` | Show help |

`install` takes these options, for one plugin at a time:

| Option | Description |
| --- | --- |
| `-p`, `--path <dir>` | Check out only this directory of the repository |
| `-b`, `--branch <name>` | Install from this branch |

```zsh
plugin install givensuman/zsh-allclear
plugin install --path plugins/git ohmyzsh/ohmyzsh
plugin remove ohmyzsh/plugins/git
```

## Configuration

| Variable | Description | Default |
| --- | --- | --- |
| `ZPLUGINDIR` | Where plugins are installed | `${ZDOTDIR:-$HOME/.config/zsh}/plugins` |

## Development

To run the tests: `zsh tests/run_tests.zsh`.

## Requirements

Requires Zsh and Git. `--path` needs a Git version with `git sparse-checkout set --cone`.

## Acknowledgement

The commands are modeled on [fisher](https://github.com/jorgebucaran/fisher).

## License

[MIT](./LICENSE)
