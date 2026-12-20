larp-amd (release build), for the game's Xbox Series files.

launcher.cmd    the easy way. Its first start has three steps: pick the folder that holds the game's
                files (nothing in it is changed), take the settings recommended for this PC, and
                build the shaders (about 20 minutes, once per version, with its progress shown; or
                leave that to the first start of the game). Then press Play.
                The pages at the left: Benchmark (routes, runs and their results), Graphics, Display,
                Upscaling and frames, Controls, All graphics options (the settings of F10 in the game)
                and Maintenance (fixes for problems, the shader cache, logs as a zip, settings to
                export and import). The search finds an option on any page. The line at the bottom
                says what is not saved yet; Play saves too.
configure.cmd   without the launcher: asks for the game's folder once; run it again to change it.
series-x.cmd    starts the game without the launcher; it sees an Xbox Series X.
series-s.cmd    the same, as an Xbox Series S.
                Either keeps the intro video with -Intro: series-x.cmd -Intro

options.ini     the switches outside the game's menu (the frame-rate cap, the budget for streamed
                textures, fixes for single cards); the launcher writes it, the file explains each
                line, and it is read at each start.

Gamepads: Xbox pads, and DualShock 4 and DualSense pads over USB or Bluetooth. Mouse and keyboard:
the Controls page of the launcher (kept in controls.ini).

In the game: F9 switches the performance display (the panel, one small line, off); F10 opens the
settings menu: the upscaler (DLSS or FSR) with its mode and sharpening, frame generation, Reflex and
AMD Anti-Lag 2, the benchmark; kept for the next start.
Intel XeSS frame generation: where it is picked as the frame generator, the next start downloads
Intel's XeSS SDK once (77 MB) into bin\xess.

Benchmark: one route comes with the package (58 seconds). The launcher's Benchmark page starts it,
closes the game after the last run and shows the frame rate with its 1 % and 0.1 % lows. Your own
routes are recorded in the game (F10, Benchmark, Record a new route; F11 ends it).

What runs write stays here: cache\ (the built shaders), data\ (the game's saves and settings), logs\
(play.log is the last run's). To hand on a problem: Maintenance, "Save logs as a zip" (your Windows
user name is taken out). bin\ is the program; BUILD.txt says which build it is.

To update: "Check for updates" in the launcher fetches a newer release and keeps settings, saves,
shader cache and logs. By hand: unpack the new package into a new folder and move data\ and
game-dir.txt over; options.ini comes with the package, so set your values again.

Needs Windows 10/11 x64 and an NVIDIA or AMD card with a current driver. DLSS needs an NVIDIA card;
on an AMD card the upscaler is FSR. The first start of a version builds every shader again (about 20
minutes on an RX 7800 XT, once).

This build (github.com/iceboerg00/larp-amd)
- From 4.7 on the program has a new graphics layer and shader translator, merged with this project's
  work for AMD cards. What changed: the release's notes.
- Use the whole package: bin\larp.exe goes with the bin\shader-replace of the same package.
