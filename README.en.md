# ARONA OS (Shittim OS)

[한국어](README.md) | **English** | [日本語](README.ja.md)

A personal desktop built on Arch Linux + Hyprland + Quickshell. This repository is the source of the install ISO (an archiso profile).

> An unofficial fan project made by an individual. The characters, art, music and voices of Blue Archive belong to their respective rights holders (NEXON Games, Yostar, etc.). This project is not affiliated with them and has no official approval. Please use it for personal purposes only.

## Getting the install ISO

The ISO is over 3 GB, so it is attached to [Releases](../../releases) in 2 parts. Download both, put them in one folder and join them.

The exact join command (with the file names) is in each release's description. On Windows: `copy /b part1 + part2 arona-os.iso`. On Linux / macOS: `cat part1 part2 > arona-os.iso`.

To check the joined file, compare it with the SHA-256 written in the release (Windows: `certutil -hashfile arona-os.iso SHA256`, Linux: `sha256sum arona-os.iso`).

## Installing

1. Write it to a USB stick (8 GB or more). On Windows use [Rufus](https://rufus.ie) in **DD image mode**; on Linux run `sudo bash tools/burn-usb.sh`.
2. Boot from the USB stick (UEFI, Secure Boot off).
3. In the terminal run `sudo shittim-install` and choose the partition to install to.

**Everything on the partition you choose is erased. Back it up first.** Other partitions and the other boot entries in the EFI partition are left alone.

## Updating (a computer that is already installed)

You do not reinstall. Paste the line below into the terminal (Super+Enter). It asks for your password once and you restart when it finishes.

```
curl -fsSL https://raw.githubusercontent.com/ringyee1126/arona-os/master/tools/update.sh | bash
```

After the first time, just press **Arona Search → "ARONA OS Update"**.
**If you installed from the 2026-11-22 ISO, run it at least once** (the security problem described below is in that ISO).

- Your settings, API key, voices you made, music and programs you installed are kept. The previous version of every changed file is kept in `~/.cache/arona-os-update/`.
- A snapshot is taken before it starts. If something goes wrong, press Esc while booting → GRUB menu → snapshot "ARONA OS update before".

### What changed on 2026-12-21

- A "Credits" tab at the bottom of Settings: the warnings (possible account ban, game freezes, etc.) and the commands you will use (with copy buttons).
- Screen languages 日本語 and English added (voices are Korean and Japanese only).
- Security: SSH on the install USB (live system) is now off by default (before, anyone on the same network could get in with the password `arona`, all the way to root).
- Security: the update script no longer runs, as root, files from a folder the user can edit (`~/.local/share/arona-os`). It runs them from the root-owned `/var/lib/arona-os-update`.
- Security: the folder holding `arona.json` (the API key) is now mode 700 and the file 600.
- Installer: it looks for the EFI partition on the target disk first, checks that it really is an EFI partition before wiping it, and asks for confirmation before using one on a different disk ([issue #2](../../issues/2)). It refuses a mounted partition and the install USB itself.

### What changed on 2026-11-22

- **Security: new login method.** Before, it logged in automatically without a password and only covered the screen with a lock screen. Now the login manager (greetd) shows a login screen with the same look, and the session starts only when the password is right. If the login screen cannot start, it falls back to a text login.
- **Security: remote access (SSH) turned off.** The install USB's settings (password login and root login allowed) had stayed on in installed computers. If you used it, turn it back on with `sudo systemctl enable --now sshd` (check `/etc/ssh/sshd_config` yourself first).
- Cleaned up unused services (cloud-init, systemd-networkd) and about 20 packages (rescue and cloning tools, etc.) that came along from the install USB.
- Removed the "Runtime error in lua" notification at the top right (errors are logged to `~/.cache/shittim-lua.log`).
- Clicking the pink header of MomoTalk on the desktop opens a window with all your notifications.
- Settings → Sound: voice volume (separate from the system volume) and voice language (Korean / Japanese).
- The login screen speaks too (wrong password, etc.). Right after login you hear a "welcome" greeting.

### Korean voice

The voices are not in the repository, the ISO or the updates (they are trained on game audio, so we do not hand them out).
**You must make them yourself on your own computer with a command. Until you do, Arona only speaks in speech bubbles, without sound.**

1. Run the "Updating" step above once (the voice-making tools are downloaded then).
2. Install Blue Archive from Steam (the Korean voices in it are used for training).
3. Plug in the power and run `shittim-voice-setup` in the terminal (Super+Enter). Do not add sudo.
   It needs internet, 20 GB of disk, 14 GB or more of RAM and 4–5 hours on the CPU. It uses a lot of RAM, so close heavy programs such as games while it runs.
4. When "끝." (done) appears, check that Settings → Sound → "Arona's voice" is on. If it is, greetings and chat answers are spoken right away.

It makes both the Arona and the Plana voices. Use the voices you make for yourself only.
We have only checked this command step by step and have never run it from start to finish in one go. If it stops halfway, report the error shown on the screen as it is.

### Japanese voice

**The Japanese voice must also be made separately, the same way.** You do not have to make the Korean voice first (if you skip it, the preparation takes about 30 minutes longer).

1. Install Blue Archive from Steam (the Japanese voices in it are used for training).
2. In the terminal run `shittim-voice-setup ja` (needs internet, 14 GB or more of RAM, about 3 hours on the CPU. The Korean voice is `shittim-voice-setup`).
3. Settings → Sound → Voice language → Japanese.

If you choose Japanese before making it, Arona speaks with the Korean voice (if you have it). The fixed lines are spoken in Japanese; for chat answers, the Japanese voice reads the Korean text.

## Warnings · known problems (the same text is in Settings → "Credits" at the very bottom)

- **Your Blue Archive account could be suspended** ([issue #1](../../issues/1)). To make the Arona and Plana voices, the audio has to be extracted from the game files (`shittim-voice-setup`).
  There are reports that modifying, disassembling or extracting from the game client can violate the operating policy and get an account permanently banned. Check the operating policy yourself, and if you are worried, do not make the voices.
  Without the voices, Arona speaks in speech bubbles only. "Start work" just launches Steam's official client as it is. The creator takes no responsibility for suspensions or data loss.
- **The game may freeze or crash.** Blue Archive on Linux (Steam Proton) is not officially supported. The screen may freeze, the game may crash, graphics may glitch, and it may not run in a virtual machine.
- **Text and files you send to Gemini go to Google's servers.** Do not send passwords, ID documents or company documents. The API key is stored in `~/.config/shittim/arona.json`, readable only by you.
- **Installing erases the partition you choose.** The EFI (boot) partition on the target disk is used first, and using one on a different disk needs one more confirmation ([issue #2](../../issues/2)).
- **On the install USB (live system) the password of `sensei` is `arona` and sudo needs no password.** Remote access (SSH) is off. Do not use it on shared computers or public networks, and after installing, use your own password.
- **The update command runs a script from GitHub with administrator rights.** Only run it if you trust this repository, and read `tools/update.sh` first if you can.
- KakaoTalk (Wine) and Discord are unofficial setups, so they may freeze or Korean input may not work (`shittim-ime-heal`). Use the voices you make for yourself only.

## Screen language

In Settings → Display → "Display language" choose 한국어 / 日本語 / English. Menus, Settings, Arona's speech bubbles and chat answers (Gemini) appear in that language.
**Voices exist only in Korean and Japanese** (Settings → Sound → Voice language). On the English screen only the fixed lines are spoken; chat answers are shown as text only.
To add new text: wrap the Korean original in `Tr.t("…")` (placeholders work, e.g. `Tr.f("{n}분", {n: 3})`) and add the translation to `TrEn.qml` and `TrJa.qml` using the same Korean original as the key. If a translation is missing, the Korean text is shown as it is. `python tools/i18n-check.py` lists the missing ones.

## Building it yourself

On Arch Linux run `sudo bash build.sh` (20–40 minutes, about 20 GB of disk, internet needed). Only committed files go into the ISO.

## Notes

- Chatting with Arona needs a Gemini API key (enter it in the Settings window). The key is not in the repository.
- The voice models are not included. See "Korean voice" and "Japanese voice" above for how to make them, and `CLAUDE.md` and `tools/voice-setup.sh` for details.
- The art and music of Blue Archive belong to their respective rights holders. Use them for personal purposes only.
