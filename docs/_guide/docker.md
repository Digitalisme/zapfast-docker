---
title: Docker and the browser
description: Run ZapFast on a computer or server of yours and use it from the browser of any device.
nav_order: 4
---

The Docker image runs the Linux app on a server or always-on computer of
yours and shows its window in a browser. Phones, tablets and other computers
open the same ZapFast, with the same chats, without linking each of them.
[Selkies](https://github.com/selkies-project/selkies) streams the window with
its sound, microphone and clipboard.

## Start it

You need Docker with Compose, on an x86-64 or 64-bit ARM computer. Put
`compose.yaml` and `.env.example` from the source in a folder of their own, then
in that folder:

```sh
cp .env.example .env
```

Set `PASSWORD` in `.env`, then start:

```sh
docker compose up -d
```

This downloads a ready image. To compile the source yourself, run
`docker compose up -d --build` in a full checkout with about 4 GB of memory; it
takes a while.

## Open it

1. On the same computer open `https://localhost:3001`. On another device in
   your network use the computer's address, such as
   `https://192.168.1.10:3001`. It must be `https`.
2. The certificate is made by the container itself, so the browser warns the
   first time. Continue past the warning.
3. Sign in with `zapfast` (or your `WEB_USER`) and your password.
4. Link your phone as in [Getting Started](/getting-started/).

One device uses ZapFast at a time: opening it on another takes over from the
first. The panel at the edge of the page has the clipboard, sound, microphone,
on-screen keyboard and file transfer.

- **Send a file**: upload it in the panel, then attach it in ZapFast from
  `Downloads`.
- **Keep a file**: choose **Save as** in ZapFast, then download it from the
  panel's file list.

## Away from home

Do not forward port 3001 on your router: anyone who gets past the password
has your WhatsApp account. Use a private network such as Tailscale or
WireGuard and open the computer's address there.

## What is kept

The `zapfast` volume holds the linked session, the message archive, its key
and your downloads. Restarts and rebuilds keep it;
`docker compose down -v` deletes it. Nobody is there to unlock a keyring, so
the archive's key is stored in the same volume, and anyone who can read the
volume can read the archive. Encrypt the disk if that matters to you.

To update, get the newer `compose.yaml` and run `docker compose up -d` again.
ZapFast's own updater does not apply here.

## Limits

- Desktop notifications do not reach your device.
- Links open nothing, since the container has no browser. Copy them instead.
- There is no camera, so calls carry your voice but not your video.
