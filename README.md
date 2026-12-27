# LLM-automator

Select text in any app that supports macOS Services, press a shortcut, and a language model fixes or rewrites it. Works with Claude, OpenAI, Hugging Face and Ollama.

Pick an action from the menu:

https://github.com/user-attachments/assets/67cf87fc-266f-4a45-8d60-9181b87cf20c

Or fix the text right away with the quick fix, here in Slack (recorded with an earlier version):

https://github.com/user-attachments/assets/a346bbac-8b48-422f-8015-8deb0feae4d4

## Install

You need [uv](https://docs.astral.sh/uv/getting-started/installation/) (`brew install uv`).

```bash
git clone https://github.com/radames/LLM-automator.git
cd LLM-automator
./install.sh claude    # or: openai, huggingface, ollama
```

The installer asks for that provider's API key and saves it in the macOS Keychain (Ollama needs no key). It adds two services:

- `llm-automator` fixes and polishes the text, and puts the result below the original
- `llm-automator-menu` lets you pick an action, or type your own instruction

Set their shortcuts in System Settings -> Keyboard -> Keyboard Shortcuts -> Services -> Text. You can also right-click selected text and look under Services.

<img src="assets/shortcuts.png" width="600" alt="Keyboard Shortcuts settings, Services section, with shortcuts set for llm-automator and llm-automator-menu" />

To update, run `git pull` and `./install.sh` again. Your provider and settings are kept.

## What the menu does

<img src="assets/menu.png" width="600" alt="Action menu open over selected text in an email" />

- Fix and polish, keeping the original above
- Fix spelling and grammar only
- Make it shorter, friendlier or more formal
- Turn into bullet points
- Translate to English
- Summarize, or explain your mistakes, in a dialog that leaves your text alone
- Custom instruction: type what you want

If something goes wrong, your text stays as it was and a message tells you why.

## Providers

| Provider | What you need |
|---|---|
| `claude` | [API key](https://platform.claude.com/settings/keys) |
| `openai` | [API key](https://platform.openai.com/api-keys) |
| `huggingface` | [Token with the Inference Providers permission](https://huggingface.co/settings/tokens/new?ownUserPermissions=inference.serverless.write&tokenType=fineGrained) |
| `ollama` | [Ollama](https://ollama.com) running, and `ollama pull gemma3`. No key, the text stays on your Mac |

To switch provider or change a key later:

```bash
~/.config/llm-automator/run.sh setup openai    # switch to a provider
~/.config/llm-automator/run.sh setup           # pick from a list, or change a key
```

Models are set in `~/.config/llm-automator/settings.toml`. You can add any other service with an OpenAI-style API there, for example LM Studio:

```toml
[providers.lmstudio]
base_url = "http://localhost:1234/v1"
model = "your-model-name"
```

Hugging Face [Inference Providers](https://huggingface.co/docs/inference-providers) gives access to many open models with one token. Add `:fastest`, `:cheapest` or a provider name to the model to control where it runs.

With Ollama, text longer than the model's context can be cut off. For long selections, [raise the context length](https://docs.ollama.com/context-length).

## Customize

Edit `~/.config/llm-automator/actions.toml` to change the prompts or add an action:

```toml
[[action]]
id = "slack"
name = "Slack message"
output = "replace"     # or "append" / "show"
prompt = "Fix errors, make it shorter and friendly, suitable for Slack."
# provider = "ollama"  # optional: use another provider for this action only
```

## Translate

All the text in the dialogs is in two files. Edit them in `~/.config/llm-automator/`, no code changes needed:

- `strings.toml`: dialogs and error messages
- `actions.toml`: action names and prompts

## Troubleshooting

```bash
~/.config/llm-automator/run.sh doctor    # show the setup and send one tiny test request
~/.config/llm-automator/run.sh upgrade   # update the SDKs now (automatic once a week)
```

To uninstall, delete `llm-automator.workflow` and `llm-automator-menu.workflow` from `~/Library/Services`, and the `~/.config/llm-automator` folder. Saved keys can be removed in the Keychain Access app.

----

For a multi-platform solution, consider the [plock project](https://github.com/jasonjmcghee/plock).
