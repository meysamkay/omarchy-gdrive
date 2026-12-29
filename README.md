# Google Drive for the Omarchy bar

![Google Drive status icon on the Omarchy bar](preview.png)

Monitor [Google Drive Mount](https://github.com/meysamkay/gdrive-mount) from your Omarchy bar. Hover for account status, pending uploads and conflict copies. Click to open the companion dashboard. The alert icon also appears if status stops updating.

## Dependencies and setup

Requires Omarchy Quattro with Quickshell and **Google Drive Mount 0.6.1 or later**. Tested on Omarchy 4.6.3. This is a companion widget. It does not mount drives itself.

1. Install the [companion app](https://github.com/meysamkay/gdrive-mount/releases/latest) using its Linux package or the archive installer with `--app-only`. Follow its setup and verification instructions. You need a Google Desktop OAuth client for the first account.
2. Open Google Drive Mount and connect an account. Try a test account first.
3. Install the widget using the command below. If the bundled widget is already present, use `omarchy plugin enable meysam.gdrive` instead.

## Installation

```sh
omarchy plugin add https://github.com/meysamkay/omarchy-gdrive.git --enable
```

## Permissions

The widget reads local account labels and status from `~/.local/share/gdrive-mount/state.json`. It launches the companion app from `~/.local/bin/gdrive` or `/usr/bin/gdrive` on click. If missing, it uses notify-send to explain setup. It does not read OAuth credentials, contact Google, download programs or change your configuration. The companion app handles Google authorization and synchronization separately. Omarchy plugins run without a sandbox. Review the source before installing.

## Removal

```sh
omarchy plugin disable meysam.gdrive
omarchy plugin remove meysam.gdrive
```

Removing the widget leaves the companion app, mounts and data intact. Disconnect accounts in the app if needed.

## License

[MIT](LICENSE). Independent community project, unaffiliated with Google or Omarchy.
