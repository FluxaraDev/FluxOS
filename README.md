# FluxDev OS — Debian respin (built 2026-12-14, boot verdict: broken theme, fixing)

Tier-1 respin: Debian 13 (trixie) underneath, FluxDev desktop/UI on top.
First ISO built via Actions 2026-12-14 and booted in qemus/qemu: KDE live desktop reached, but GRUB was stock Debian, live cursor/wallpaper/theme did not apply, panel tiled. Fixes in tree, NOT boot-tested yet. First build = VM/QEMU only,
never bare-metal first.

## Sans's spec (2026-12-13, verbatim pieces)
- Respin, custom desktop, custom UI, ISO
- Comes with Firefox, ready double-click .deb installation
  (firefox-esr from Debian + Discover/PackageKit as the .deb handler via
  mimeapps.list; current-release Firefox would need Mozilla's repo added)
- Smooth animations, purple
- Our cursor pack (Linux Xcursor theme copied in, 48px default)
- The GIF wallpaper (his sway + 260 stars; Plasma's image wallpaper plays
  animated GIF natively, pauses when a window is maximized)
- All purple, smooth, heavy lerping on windows, everything just smooth
  (KWin: wobbly windows + magic lamp + glide/scale/fade + blur/translucency,
  AnimationDurationFactor 1.4 — tune the lerp feel on real hardware)

## The things an ISO needs
1. Base system config — `auto/config` (live-build: trixie, amd64, iso-hybrid,
   main+contrib+non-free+non-free-firmware for Wi-Fi/GPU firmware)
2. Package list — `config/package-lists/fluxdev.list.chroot`
   (desktop, SDDM login, Calamares installer, Firefox, firmware, PipeWire)
3. Custom UI layer — `config/includes.chroot/` (files land at the same path
   in the live system):
   - FluxDev color scheme (#A800F8 / #402880 / #E0A8F8, accent #FF4DFF)
   - Plasma look-and-feel package + floating pill panel layout
   - Wallpaper, hostname, os-release branding
   - SDDM login theme (gradient, logo, magenta pill button, lerp-in),
     boot splash, Plasma desktop theme (purple glass panel SVG + colors),
     FluxDev clock plasmoid, GTK purple overrides, Konsole colorscheme,
     panel UI sounds — all UNTESTED until the Codespace VM boot; if the
     login theme breaks, delete /etc/sddm.conf.d/fluxdev.conf to fall back
   - **FluxDev Dissolve KWin effect**: windows turn to purple particles
     and fade out when closed (custom GLSL shader, 850 ms), assemble
     from particles with a bouncy zoom (OutBack overshoot) when opened;
     replaces stock fade/scale/glide
   - **Aurorae window decoration**: purple glass gradient frame, neon rim,
     round pill buttons that grow on hover / shrink on press
   - Bounce only on resizing/taskbar (Sans 2026-12-14): no hover bounce,
     no bouncing launch icon (klaunchrc off), no Fredoka One (Noto Sans)
4. Build host — Debian (live-build on Ubuntu is an old fork that behaves
   differently). Routes, best first:
   - GitHub Actions: `.github/workflows/build-iso.yml` (privileged
     debian:trixie container, uploads the ISO as a build artifact;
     release assets cap at 2 GB/file, artifacts don't)
   - Local Debian VM on the Yoga once it lands
   - NOT this VM: Ubuntu host, 49 GB free (under Sans's 50 GB floor),
     RAM already tight
5. Test loop — boot ISO in QEMU/VMware, check: live desktop, Calamares
   install, reboot into installed system, Wi-Fi, sound, updates

## Run it in a GitHub Codespace (KVM exposed ✅ per Sans)
**Autostart:** open the repo in a Codespace and it does everything —
postCreate installs live-build + QEMU + Docker-in-Docker and unpacks
the binary assets (cursor pack, animated WebP wallpaper, logo, sounds,
shipped as base64 chunks in `assets/`); postStart builds the ISO if
needed and boots it in **qemus/qemu** (QEMU in Docker, custom ISO as
/boot.iso) with the web viewer (Guacamole-style remote desktop) on
forwarded **port 8006**. First build takes a while; watch
`/tmp/fluxdev-autostart.log`. Fallback viewer without Docker:
`bash scripts/run-vm.sh` → noVNC on port 6080.
Manual: `bash scripts/build-iso.sh`, `bash scripts/run-qemu-docker.sh`,
`bash scripts/screenshot.sh` (PNG proof via QEMU monitor).
Test checklist in the VM: SDDM login theme renders + login works,
splash, GIF wallpaper animates, cursor pack, pill panel + FluxDev clock,
window lerp/wobble, Firefox, double-click a .deb, Calamares install.

## Build (on a Debian host / in CI)
    sudo apt install live-build
    lb config
    sudo lb build
    # -> fluxdev-debian-amd64.hybrid.iso (name may vary by live-build version)

## Desktop base — DRAFT choice, swappable
Scaffolded on KDE Plasma 6 (trixie ships 6.3.x): real glass blur, floating
panel, QML theming for login/splash/widgets, animations built in.
Alternatives if Sans picks differently:
- GNOME: cleanest stock look (his CentOS pick), custom UI = shell theme +
  extensions, extensions break on GNOME updates
- XFCE + picom: lightest RAM, glass via compositor, animations limited
- Hyprland + Quickshell: truly custom shell UI, best animations, but
  Hyprland/Quickshell are only in trixie-backports, tiling workflow,
  most code to maintain
Swapping = change the package list + the includes.chroot UI layer;
auto/config and the workflow stay the same.

## Rules
- Keep ID=debian in os-release (branding in PRETTY_NAME only) so tools
  and updates keep working.
- Every package name here is from trixie; verify before adding more —
  one bad name fails the whole build.
- Verify the ISO actually changed (hash + boot) before calling it done.
