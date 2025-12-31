# 3D Printed CW Bug (prototype)

A 3D-printable semi-automatic keyer (CW bug) with a compliant mechanism design.

## YouTube Demo

[![Watch the 3D printed bug in action](http://img.youtube.com/vi/0ebGyvmV2f0/0.jpg)](http://www.youtube.com/watch?v=0ebGyvmV2f0 "Watch the 3D printed bug in action")

> ⚠️ **Note:** This repo is a **working snapshot** of a prototype. I am
> sharing it early for visibility and broad experimentation, so please
> manage your expectations accordingly!

## How It Works

This design relies on
[flexures](https://en.wikipedia.org/wiki/Flexure) for movement, and
does not contain bearings or metal springs.

![Core mechanism](./mechanism.png)

* **Pivot & Spring:** Compliant flexures printed as part of the
  structure.

* **Dit/Dah generation:** The pendulum carries a magnet which
  activates a *single* reed switch to handle both automatic dits
  and manual dahs.


## Current Status

The core mechanism functions, but this is very much a work in progress:

* **Adjustments:** There are currently **no built-in provisions** to
  adjust the physical stops or the location of the reed switch.

* **Modding:** There is a lot of space in the design to design your
  own adjustment screws or sliding mounts for the switch.

## Quick Start

* [Base STL](./base.stl)
* [Mechanism STL](./mechanism.stl)
* [OpenSCAD source](./bug.scad). (Use [OpenSCAD](https://openscad.org/) to run/edit.)

### Printing

This is a two-part print: the mechanism prints upside-down, and the
base prints right-side up.

My prints were on the Sovol Zero using OrcaSlicer:

* PLA, 0.4mm nozzle.
* 4 perimeters (instead of the standard 2.)
* Move any seams away from the junctions of the flexure springs.

### Assembly

The posts are designed for an interference fit. Crush ribs inside the
base hold them securely. Note that It may be quite hard to remove the
posts once inserted.

I superglued small rubber pads to the end stops and damper post, a
neodymium magnet to the side of the pendulum end, and taped the reed
switch in the position that produced the most continuous dits.
