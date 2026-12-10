# v0.1.1 — Unofficial standalone MiSTer shutdown

Fixes the installer check to inspect the boot `main=` setting only in `[MiSTer]`, so legitimate per-core `main=` overrides do not prevent installation. The v0.1.0 installer was too strict; use this release instead. The ARM binary and shutdown script are unchanged.

**Preview: built and tested in isolated installer fixtures, not yet tested on live stock-Main hardware.** Adds **Shutdown** to the official stock MiSTer Main **System Settings** menu. Confirmation defaults to **No**. On Yes, the supplied script syncs twice, waits seven seconds with a single animated Please wait indicator, publishes the final DATA SYNCED / Safe to remove power message, then requests Linux poweroff. No external menu or service is required. The DE10-Nano does not disconnect its own power.

Download `mister-standalone-shutdown-v0.1.0.zip` for the installer and `mister-standalone-corresponding-source.tar.gz` for GPLv3 source. Verify them using `RELEASE_SHA256SUMS`. **This is not an official MiSTer Main release.** It targets only stock Main at `/media/fat/MiSTer`; an unrecognized installed binary requires explicit, informed opt-in. Back up your card and follow README.md for compatibility, rollback, and restart instructions. Installation never initiates a shutdown.
