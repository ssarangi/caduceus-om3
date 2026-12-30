---
date: 2026-12-30
status: emulator
areas: [buttons-dials, menus]
branch: feature/metering-button
---

## Metering on a button: a Button Function choice that opens the camera's Metering choices (emulator only)
- **What it does:** a photo button set to "Metering" (code 3993) opens the camera's own Metering choices (ESP,
  Ctr-Weighted, Spot, Spot Hi, Spot Sh) over the live view in one press. The dials or the arrows choose, a half-press or
  OK goes back to shooting. Stock has about 80 button functions and none for metering.
- **How the control panel opens them:** its OK handler 0x612556dc, on the Metering cell, writes the setting's id (1) to the
  u16 0x6037dfbc (at 0x6125571e), asks whether the setting can be chosen now (at 0x612558d5) and answers GUI state 0x0407
  (`ID_ST_MENU_FUNC_DIRECT`). That state draws the choices of whatever setting the u16 names.
- **Ours:** the press and release are Picture Mode's ([#137](2026-12-12-picture-mode-on-a-button.md)): they run OK's two
  handlers, so the camera asks for the control panel (event 0x9715 / 0). `pm_post` leaves that request as it is and sets
  `mt_req`. The shooting screen's handler then answers state 0x0401, the panel being prepared, and `mt_gx`
  (`metbtn.s`, called first in `gx_map`) does the three steps above and answers 0x0407 instead.
- **If the camera says no:** the state stays 0x0401 and the control panel opens. `mt_req` ends at the next state change.
- **The question, as the panel asks it:** 0x6129bb22 (`call ..,[d2,d3,a2,a3],236`, d0 a setting's id, returns the id to
  ask with), then 0x60b37d80 (`call ..,[],4`, returns an object in a0), then the first routine of the object's table (a0 the
  object, d0 the id): 1 = it can be chosen. What the two routines clobber was not read: `mt_gx` keeps d3
  across both and d2 across the second.
- **Registers:** `gx_map` uses d3 around the call. The stock code sets d2 and d3 again from d0 right after our hook
  (0x610f6016 to 0x610f6019).
- **The menu:** before Night Mode in every photo Button Function list. The name is the camera's string 169, the picture
  its ESP picture 392. Only the help line is ours. Not offered on video buttons, and one stored there reads Off (`mv_val`).
- **No new hook.** The debug log has `metering-button: presses=N opened=M refused=K`.
- **The list is one longer:** test walks that count steps to a later choice shift. `PM_LVKEY` and `PM_PADLV` did.
- **Emulator:** build main sha256 211cc933b6a69839…. The first frame is the same, pixel for pixel, as the one opened from
  the panel on `main`. Spot chosen this way shows on the shooting screen and is still set after a power-off. Pressed from
  Delete and |o|. The 35 button tests (6 of them new, `metering-button-*`) and the 16 `static:*` tests pass.
- **Not checked:** a real camera. The refusal was only run by giving `mt_gx` the answer 0, not with a mode in which the
  camera refuses. om-emu does not wire Fn, L-Fn and the front buttons. The arrows, AF-ON and the viewfinder were not run.
