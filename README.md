# Raining Windows

![Raining Windows](edit-this-image-keep-2.jpg)

**Raining Windows**

A live wallpaper for KDE Plasma 6. Rain runs down a window, and you choose the window, the weather, and the view outside.

**Status**  
First version. All 50 built-in windows, your own pictures, and the replaceable view outside are ready to use.

**Installation**

You need KDE Plasma 6. The installer, `kpackagetool6`, comes with it. No administrator password is needed: the wallpaper goes into your own home folder.

There are two ways to install. Pick one:

- **Option A: the zip file.** Best for most people.
- **Option B: the source code.** For those who want to read or change it.

### Option A: install from the zip file

1. Open the [Releases page](https://github.com/HokusaiCode/Raining-Windows/releases) and download `raining-windows.zip`. It is about 200 MB, because the 50 windows are in high resolution. Do not unpack it.

2. Open a terminal (Konsole) and go to the folder with the file:

   ```sh
   cd ~/Downloads
   ```

3. Install it:

   ```sh
   kpackagetool6 -t Plasma/Wallpaper -i raining-windows.zip
   ```

4. [Turn it on](#turn-it-on). You can delete the zip file afterwards.

**To update later**, download the new zip file and use `-u` in place of `-i`:

```sh
kpackagetool6 -t Plasma/Wallpaper -u raining-windows.zip
```

### Option B: install from the source code

1. Install `git` if you do not have it, then download the project:

   ```sh
   git clone --depth 1 https://github.com/HokusaiCode/Raining-Windows.git
   ```

2. Go into the folder:

   ```sh
   cd Raining-Windows
   ```

3. Install the `package` folder. There is nothing to compile:

   ```sh
   kpackagetool6 -t Plasma/Wallpaper -i package
   ```

4. [Turn it on](#turn-it-on). The wallpaper works without the downloaded folder, but keep it if you want to update later.

**To update later**, run these in the `Raining-Windows` folder:

```sh
git pull
kpackagetool6 -t Plasma/Wallpaper -u package
```

### Turn it on

1. Right-click an empty spot on the desktop and choose **Desktop and Wallpaper**.
2. Under **Wallpaper type**, choose **Raining Windows**.
3. Choose a window, or your own picture, and press **Apply**.

With more than one screen, do this on each of them.

### If something goes wrong

- **Raining Windows is not in the list, or an update does not show:** restart the desktop. Your open programs stay open.

  ```sh
  systemctl --user restart plasma-plasmashell
  ```

- **"already exists" while installing:** it is installed already. Use `-u` in place of `-i`.

### Uninstall

Choose another wallpaper first, then run:

```sh
kpackagetool6 -t Plasma/Wallpaper -r io.github.hokusaicode.rainingwindows
```

**Settings**  
The settings page supports English, Japanese, French, German, and Traditional Chinese. It follows the system language, or you can choose one at the top of the page.

Texts are in `package/contents/ui/i18n.js`, and the names of the windows are in `windows.js`.

There are two modes:

- **Full screen** — The screen itself becomes the window. Rain falls across your entire picture.
- **Built-in window** — Shows a room with a window. Rain only falls on that glass.

Each mode keeps its own pictures. Drag the dialog wider to place the preview beside the settings; Plasma remembers the size.

The built-in windows are listed in `package/contents/ui/windows.js`. There are 50 of them: European, Taiwanese, Japanese, Chinese, and American windows, night trains, six fantasy windows, and a full pane of glass. Fantasy pictures keep their original quality, with no recompression. A picture is scaled only for display, to the exact pixels of the screen.

**View outside** lets you put your own picture behind a built-in window. Choose it on the right, pull the nodes to the window, then replace. The view only ever shows inside the glass. Pressed glass and iron bars stay in front of it.

`tools/make-pattern-layers.py` makes the layers for that, and `tools/make-lattice-masks.py` marks the bare glass behind wooden lattices (both need numpy and Pillow).

The rain pauses while other windows cover at least 90% of the screen (tiled windows included).

**Development**

To work on the wallpaper, link the folder instead of installing a copy. Changes then show after a restart of the desktop, but the folder has to stay where it is:

```sh
mkdir -p ~/.local/share/plasma/wallpapers
ln -s "$PWD/package" ~/.local/share/plasma/wallpapers/io.github.hokusaicode.rainingwindows
```

Useful scripts:

```
./build-shaders.sh          # needs qt6-shadertools
preview/preview.sh [picture] # try it, with sliders
preview/measure.sh <picture> # GPU and CPU use (i915 only)
preview/measure-desktop.sh   # the same in a real, invisible Plasma desktop
```

**Rain physics**  
Heavier rain has bigger drops, and bigger drops fall faster. The falling rain follows published formulas:

- Drop size from Marshall and Palmer (1948)
- Fall speed from Atlas et al. (1973), which fits the measurements of Gunn and Kinzer (1949)

**Planned settings**  
Window style, frosted glass, rain strength, drop density, drop size, the view outside (your own picture works too), and a cool-to-warm tone.

**License**  
The code is under the [GNU General Public License, version 3](LICENSE).

The pictures (everything in `package/contents/images`, and the cover picture above) are under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/), with the full text in [package/contents/images/LICENSE](package/contents/images/LICENSE). You may share and change them if you credit HokusaiCode, do not use them commercially, and keep the same license.
