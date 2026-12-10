# v0.1.2 — Unofficial standalone MiSTer shutdown

Extends the post-sync waiting period from seven to **ten seconds** before the safe-to-remove-power message. The stock Main binary and installer are unchanged from v0.1.1; the bundled shutdown script and its checksum have changed. The native confirmation's default-No and Yes paths were observed working on one stock-Main MiSTer with the previous seven-second script. The ten-second interval has **not yet been verified on-device**.

Download `mister-standalone-shutdown-v0.1.2.zip` for the installer and `mister-standalone-corresponding-source.tar.gz` for GPLv3 source. Verify the archives using `RELEASE_SHA256SUMS`. **This is an unofficial preview, not an upstream MiSTer Main release.** It targets only stock Main at `/media/fat/MiSTer`; an unrecognized installed binary requires explicit, informed opt-in. Back up your card and follow README.md for compatibility, rollback, and restart instructions. Installation never initiates a shutdown.
