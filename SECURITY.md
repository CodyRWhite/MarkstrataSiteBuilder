# Security

Please don't open an issue for a security problem.
[Report it in private](https://github.com/CodyRWhite/MarkstrataSiteBuilder/security/advisories/new) on GitHub, and say
what happens, how to repeat it, and which version or commit you used. Leave out real secrets, certificates, site
addresses and IDs.

## Supported Versions

Only the newest state of `main` gets fixes. No release has been published yet, and older tags get no fixes.

## What Matters Here

The module signs in to SharePoint and changes sites, so these count:

- **Certificate files and keys.** Unattended runs use a certificate, and its private key is also exported to a `.pfx`
  file, see [Unattended Runs](docs/unattended.md#protect-the-private-key).
- **Permissions.** The app for unattended runs is meant to reach one site only. The sign-in app holds delegated
  permissions, so it can do what the signed-in person can do.
- **What gets changed or removed.** Pages, files, menu entries and footer links beyond what a command says it touches.
- **Logs.** They hold the user name, the computer name and the site address.
