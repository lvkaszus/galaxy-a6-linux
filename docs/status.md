# Status

After going through the entire process in [Build and install](build-and-install/01-cloning-repository.md), the phone boots, logs in over SSH or through a local console (optionally also through a lightweight graphical environment, with partial GPU acceleration), connects to WiFi and Bluetooth, and works like a regular Arch Linux ARM computer. The rest of the phone's basic functions (touch, buttons, battery, charging, flashlight, vibration) also work. The biggest gaps right now are a proper display driver (and with it full graphics acceleration), built-in audio, and the cellular radio (modem), plus the group of motion and position sensors.

The table below breaks this down component by component. Of 27 items, 12 work fully, 2 partially, 3 are planned, 9 don't work and aren't currently planned, and 1 is unverified.

> 💡 This page reflects what is documented and built in this repository at the time of writing. The project is under active development, so what doesn't work today may start working in the future. See also the [Roadmap](roadmap.md) for what's planned, and [About](about.md) for broader context on the project.

## Legend

<span class="status-pill status-ok">Works</span> - the component fully works.

<span class="status-pill status-partial">Partial</span> - the component works, but with limitations.

<span class="status-pill status-planned">Planned</span> - doesn't work now, but is planned.

<span class="status-pill status-bad">Doesn't Work</span> - doesn't work and isn't currently planned.

<span class="status-pill status-unknown">Unknown</span> - hasn't been verified yet (e.g. no hardware available to test).

## Component Support Status

| Component | Status | Notes |
| --------- | ------ | ----- |
| Flashing (system installation) | <span class="status-pill status-ok">Works</span> | |
| USB networking (Ethernet) | <span class="status-pill status-ok">Works</span> | |
| Storage | <span class="status-pill status-ok">Works</span> | |
| Battery | <span class="status-pill status-ok">Works</span> | |
| Touch | <span class="status-pill status-ok">Works</span> | |
| Volume and power buttons | <span class="status-pill status-ok">Works</span> | |
| Wi-Fi | <span class="status-pill status-ok">Works</span> | |
| Bluetooth | <span class="status-pill status-ok">Works</span> | |
| Vibration motor | <span class="status-pill status-ok">Works</span> | |
| Flashlight (front and rear) | <span class="status-pill status-ok">Works</span> | |
| Charging | <span class="status-pill status-ok">Works</span> | |
| USB-OTG | <span class="status-pill status-ok">Works</span> | Works thanks to a mainline patch I co-authored with Kaustabh Chakraborty, adding support for this phone's `s2mu005` PMIC, together with a few changes to the MFD code. |
| Display | <span class="status-pill status-partial">Partial</span> | The image works, but without brightness control, resolution switching, or proper hardware-side handling. It is shown through the bootloader-provided framebuffer (simpledrm), so there is no vsync and parts of the screen may stay stale until a full refresh is forced (e.g. with `xrefresh`). |
| Graphics acceleration | <span class="status-pill status-partial">Partial</span> | The Mali-T830 works with the mainline Panfrost driver: OpenGL ES 3.1 / OpenGL 3.1 rendering on the GPU is verified (with `kmscube` and in X11 with glamor). Limitations: frames are shown through simpledrm (no vsync, copied by the CPU), GPU frequency scaling is unavailable, and the xfwm4 compositor crashes on this setup, so compositing must be disabled in XFCE (`xfconf-query -c xfwm4 -p /general/use_compositing -s false`). Next step and current, active development goal: a proper display driver (DECON/DSIM). |
| Accelerometer | <span class="status-pill status-planned">Planned</span> | Next in line after graphics acceleration. |
| Gyroscope | <span class="status-pill status-planned">Planned</span> | Next in line after graphics acceleration. |
| Built-in audio (speakers, microphones, headphone jack) | <span class="status-pill status-planned">Planned</span> | A very difficult point - the stock audio architecture in Samsung's downstream kernel code that this device's factory Android shipped with is heavily non-standard, and porting it to today's Linux kernel standards, skipping many versions forward in the process, takes a lot of time, so it's further down the line. Until then, the alternative is audio over Bluetooth or through headphones/a sound card on USB. |
| Camera (front and rear) | <span class="status-pill status-bad">Doesn't Work</span> | Together with the modem, the hardest component to get working in the whole project. |
| Fingerprint reader | <span class="status-pill status-bad">Doesn't Work</span> | |
| GPS | <span class="status-pill status-bad">Doesn't Work</span> | |
| Modem (calls, SMS, mobile data) | <span class="status-pill status-bad">Doesn't Work</span> | Together with the camera, the hardest component to get working in the whole project. Alternative: a modem, e.g. 4G LTE, on USB. |
| NFC (proximity reader) | <span class="status-pill status-bad">Doesn't Work</span> | |
| Hall sensor | <span class="status-pill status-bad">Doesn't Work</span> | |
| Light sensor | <span class="status-pill status-bad">Doesn't Work</span> | |
| Magnetometer | <span class="status-pill status-bad">Doesn't Work</span> | |
| Gravity sensor | <span class="status-pill status-bad">Doesn't Work</span> | |
| SD card | <span class="status-pill status-unknown">Unknown</span> | Not verified due to no SD card on hand. |

If you've tried something not listed above and want to share the result, report it in the [project's repository](https://github.com/lvkaszus/galaxy-a6-linux) (an issue or a pull request).
