# v0.1.0 — Unofficial standalone MiSTer shutdown

Adds **Shutdown** to the official stock MiSTer Main **System Settings** menu. Confirmation defaults to **No**. On Yes, the supplied script syncs twice, waits seven seconds with a single animated Please wait indicator, publishes the final DATA SYNCED / Safe to remove power message, then requests Linux poweroff. No external menu or service is required. The DE10-Nano does not disconnect its own power.

Download `mister-standalone-shutdown-v0.1.0.zip` for the installer and `mister-standalone-corresponding-source.tar.gz` for GPLv3 source. Verify them using `RELEASE_SHA256SUMS`. **This is not an official MiSTer Main release.** It targets only stock Main at `/media/fat/MiSTer`; an unrecognized installed binary requires explicit, informed opt-in. Back up your card and follow README.md for compatibility, rollback, and restart instructions. Installation never initiates a shutdown.
