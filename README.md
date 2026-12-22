# localsend-multi

Run the normal [LocalSend CLI](https://github.com/localsend/localsend) receive UI
and send incoming files to the folder you choose — no GUI or copy step needed.

```sh
localsend receive ~/Desktop/company
localsend receive ~/Desktop/personal
localsend receive .
```

The terminal UI, discovery, prompts, and progress display are the ones built into
`localsend-cli`. The wrapper only chooses the destination folder and device name.

## Requirements

- `localsend-cli` (tested with **1.19.1**; run `localsend-cli --version`)
- macOS or Linux with **zsh**
- or Windows with **PowerShell 5.1+** or **PowerShell 7+**

## Install

### macOS / Linux

```sh
brew update
brew install localsend-cli
git clone https://github.com/jaydave1412/localsend-multi.git
```

Add this project folder to `PATH` in `~/.zshrc`, using its absolute path:

```sh
export PATH="/absolute/path/to/localsend-multi:$PATH"
```

Open a new terminal, or run `source ~/.zshrc`.

### Windows

Install the CLI with winget (it is also available as a direct download from the
[LocalSend releases page](https://github.com/localsend/localsend/releases)):

```powershell
winget install --id LocalSend.LocalSend.CLI -e
git clone https://github.com/jaydave1412/localsend-multi.git
```

Add this project folder to your PowerShell `PATH`. For the current session:

```powershell
$env:Path += ";C:\absolute\path\to\localsend-multi"
```

To keep it for new sessions, add the same folder to your user `Path` environment
variable. Then use PowerShell to run `localsend` as shown below.

If Windows blocks the downloaded script, unblock it once:

```powershell
Unblock-File .\localsend.ps1
```

If your execution policy still prevents local scripts from running, set it for
your own user account:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

## Usage

```sh
localsend receive <folder>
localsend receive <folder> --alias "Work Mac"
localsend receive --alias "Work Mac" <folder>
localsend receive --alias="Work Mac" <folder>
```

PowerShell examples:

```powershell
localsend receive D:\Incoming
localsend receive ~/Desktop/personal
localsend receive . --alias "Work PC"
```

- `<folder>` must already exist and be writable. The script resolves it to an
  absolute path, so `.` means the folder where you ran the command.
- `--alias` can come before or after the folder. An explicit `--alias` wins over
  `LOCALSEND_ALIAS`, which wins over the default **Jay's MacBook**:

  ```sh
  LOCALSEND_ALIAS="Work Mac" localsend receive ~/Desktop/company
  ```

  ```powershell
  $env:LOCALSEND_ALIAS = "Work PC"
  localsend receive D:\Incoming
  ```
- Use `--` before a folder name that starts with `-`. `-h` / `--help` prints
  usage.

The wrapper sets `LOCALSEND_DESTINATION` to the resolved folder and
`LOCALSEND_ALIAS` to the selected name, then starts `localsend-cli` with no
subcommand. Port, identity, pairing, and everything else stay with the CLI's
normal configuration.

## Receiving

- **Y** accepts the transfer once.
- **N** declines it.
- **P** accepts it and pairs the sender, so that verified device is accepted
  automatically next time.
- **Ctrl+C** cancels the current transfer or request, or quits when idle.

The CLI listens on LocalSend's default port **53317**. Quit the LocalSend desktop
app if it is already using that port. You can also set `LOCALSEND_PORT` to a free
port before starting the wrapper; LocalSend discovery announces the actual port.

## Limitations

- Run one receiver at a time. All runs share the CLI's normal identity and
  configuration (`~/.config/localsend-cli`, or `%USERPROFILE%\.config\localsend-cli`
  on Windows). Two simultaneous receivers would share a network fingerprint and
  would not be separate selectable devices.
- This wrapper only starts the interactive **receive** UI. It does not add a
  `send` command.
- Sending directories follows `localsend-cli`'s existing filename and collision
  behavior.

## Files

- `localsend` — zsh wrapper for macOS and Linux
- `localsend.ps1` — PowerShell wrapper for Windows

Both accept the same `receive` command and options.
