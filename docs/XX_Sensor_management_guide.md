<!-- CLAUDE-FIXME: The goal of this doc is to explain to a human, programming with GBDK2020, probabably trying to modify this code https://github.com/untoxa/gb-photo, how to drive the sensor to closely mimick the game boy camera. BUT, it has also to serve as humanly readable document to understand the sensor so it must have a good level of writing and not too much cryptic machine things -->

# The Game Boy Camera and the sensor: exhaustive guide

The Game Boy Camera uses a M64282FP CMOS Mistublishi sensor. It's numerous intrinsic artifacts and management strategies has been covered by many different projects like the [DashBoy Camera](https://github.com/Raphael-Boichot/Mitsubishi-M64282FP-dashcam). Driving the sensor per se is not a problem, even though the datasheet is a piece of crap. Reverse-engineering what the camera does is, as the most intersting features are played in background and necessitate [datalogging the sensor](https://github.com/Raphael-Boichot/Play-with-the-Game-Boy-Camera-Mitsubishi-M64282FP-sensor). Even with datalogs and knowing that the camera stored [calibration vectors](https://github.com/Raphael-Boichot/Inject-pictures-in-your-Game-Boy-Camera-saves) in it's SRAM, the exact story cound not be written. So this article

## What the camera does in a nutshell

Let's try to summary with a list of facts, whihk will be a section each:
- at the factory, the camera is calibrated in the dark by entering a special menu (press all inputs, which requires a modified hardware, or by starting the camera with SRAM address range XXXX-XXXXX filled with 0xAA). This calibration procedure probes a tiny rectangle at the top of the image (out of the usefull range) and searches the number of white pixels by injecting flat dithering matrices and modifying the C, O and V registers. The procedure ends with a vector of values (bytes) used as flat dithering matrices to get a certain balch threshold. This vector is stored twice at address XXXXX and XXXXXX and cchecksumed. This vector contains more flat values (corresponding to set of registers) than used by the camera in real (8 possible versus 5 in real).

Unclear to me: are these threshold flat values then used for auto-exposure ? Why is the camera modifying register O knowing that it will redo this at boot anyway ? How does the camera land on a couple of flat threshold values and O register ? What is the rule ? What about the unused set of registers, how could they be triggered ? Defective sebsor ? 

- still at the factory, a second secret menu is triggered by pressing all inputs but B, which basically recheck the flat values but only for a limited number of sensor registers, but on another rectangle. It then performs a comparison with particular values (tolerances) and accepts or rejects the check. The only use of this menu is to sanity check the sensor. The tolerences are written in the SRAM before the sanity check for the Japanese and international rom, written into the code for the Hello Kitty camera. This procedure write nothing into the RAM.

- at boot, customer side, the flat values for dithering matrices (black threshold) found during calibration are reused this time with the lowest exposure possible (because customer is not supposed to boot the camera in the dark) and the camera performs another calibration: the fine tuning of O register to get the same black threshold as during the calibration in the dark. These O registers will then be assiociated with the 5 sets of registers used by the camera in real for the autoexposure (and stored in WRAM only). The function of this mandatory re-calibration is unclear to me. Do the engineers fear a shift with time / temperature ? Also this re-calibration behaves quite badly if camera is booted with very strong light. 

- The auto-exposure then uses 5 sets of registers and probes a limited number of pixels sent by the MAC-GBD. The procedure calculates a brightness by summing with a lookup table, then averaging the value and compare to a fix value (0xXX, mid gray). The farther from the setpoint, the bigger the correction. Jump between sets of registers is performed smoothly by not changing the set of registers immediately if the exposure range landed in another set of register. After that I have no idea how it works.

Unclear to me: is the exposure setpoint constant ? Are the exposure range used to choose the set of registers always the same ? Is the set of flat threshold value found during calibration still used during exposure or it is just a matter of changing register O ? The anti-jittering function is unclear to me.

## The factory calibration procedure

To be written with clear table, schematics, example of GBDK 2020 pseudo code commented, and no machine gibberish. Explain differences between the roms

## The sanity check

To be written with clear table, schematics, example of GBDK 2020 pseudo code commented, and no machine gibberish. Explain differences between the roms. Precuse that is step is completely pointless with current sensors that passes the factory check

## The boot recalibration

To be written with clear table, schematics, example of GBDK 2020 pseudo code commented, and no machine gibberish. Explain differences between the roms. Precuse that is step is completely pointless with current sensors that passes the factory check

## The auto-exposure algorithm 

To be written with clear table, schematics, example of GBDK 2020 pseudo code commented, and no machine gibberish. Explain differences between the roms. Precuse that is step is completely pointless with current sensors that passes the factory check

<!-- CLAUDE-FIXME: At the end of the document, a human having a basic knowledge in GBDK2020 must be able to mimick all the steps explained here -->
<!-- CLAUDE-FIXME: you can probably merge / reuse content of 06_calibration.md, 07_dithering.md, 08_boot_factory_calibration_and_sanity_check.md, 09_masked_pixel_lines.md, 10_auto_exposure.md, but NO MACHINE GIBBERISH, BE CLEAR ! -->
